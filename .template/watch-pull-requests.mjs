// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Watches pull requests, or the Actions runs of a commit, while a run waits on them, as the template's ADR-0947
// decision 5 says: it reads GitHub after 60 seconds, then twice as long each time nothing moves, up to 300, back to 60
// when anything moves, and exits once something needs the run or the wait limit passes.
// Usage: node .template/watch-pull-requests.mjs --until <time> <pull>@<since> [<pull>@<since> ...]
//        node .template/watch-pull-requests.mjs --until <time> --commit <commit>
// <pull> is a number or <owner>/<repo>#<number>; times are UTC, yyyy-MM-ddTHH:mm:ssZ. The events are merged, closed,
// conflict, behind and, at or after <since>, a review, a comment written or edited, or a check run on the head that
// completed and failed, or that completed and left none pending (ADR-0968); a review or comment whose body starts with
// Autopilot: or / is the run's own. It prints state=events, state=limit or state=failed, a pull=<pull><TAB><events>
// line per pull request, <events> being none, failed or a comma-separated list, and an error=<call><TAB><message> line
// per failed read, and exits 0, 20 or 21. A failed read answers nothing: it ends the watch as failed. A bad argument
// exits 2, with the usage on standard error.
// With --commit it runs the check of check-default-branch.mjs, beside this script, on that commit of 40 hexadecimal
// digits until two checks in a row give state=runs, since a release starts its publication only once its own run ends,
// one gives state=stopped, or <time> passes. It prints state=runs, state=stopped or state=limit, then the last check's
// other lines, and exits 0, 21 or 20. It checks once also when <time> has passed.
import { spawnSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';
import { checkDefaultBranch, formatReport as formatCheck } from './check-default-branch.mjs';

export const USAGE = `Usage: node .template/watch-pull-requests.mjs --until <time> <pull>@<since> [<pull>@<since> ...]
       node .template/watch-pull-requests.mjs --until <time> --commit <commit>`;
export const EXIT_CODES = Object.freeze({ events: 0, runs: 0, limit: 20, failed: 21, stopped: 21 });
export const FIRST_WAIT = 60;
export const LONGEST_WAIT = 300;
export const PAGE_SIZE = 100;
// How long one gh call may run before it is stopped and fails, since a stalled connection would never return.
export const CALL_TIMEOUT_MS = 2 * 60 * 1000;
// The most one gh call may print, 256 MiB: a call that prints more fails rather than answer in part.
export const MAX_OUTPUT_BYTES = 1 << 28;
export const EVENTS = ['review', 'comment', 'check', 'conflict', 'behind', 'merged', 'closed'];
const TIME = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/;
const COMMIT = /^[0-9a-f]{40}$/;
const PULL = /^(?:([A-Za-z0-9][A-Za-z0-9-]*)\/(?!\.\.?#)([A-Za-z0-9._][A-Za-z0-9._-]*)#)?([1-9][0-9]{0,9})$/;

// A call that failed: the command line its error= line names, and the first line of its error.
export class CallError extends Error {
  constructor(call, message) {
    super(message);
    this.call = call;
  }
}

// Runs gh with no shell and returns what it prints; it throws a CallError when gh can't start, runs past timeoutMs or
// exits with a code other than 0.
export function call(args, timeoutMs = CALL_TIMEOUT_MS) {
  const text = ['gh', ...args].join(' ');
  const result = spawnSync('gh', args, { encoding: 'utf8', maxBuffer: MAX_OUTPUT_BYTES, stdio: ['ignore', 'pipe', 'pipe'], timeout: timeoutMs });
  if (result.error?.code === 'ETIMEDOUT') throw new CallError(text, `timed out after ${timeoutMs / 1000} s`);
  if (result.error) throw new CallError(text, result.error.message);
  if (result.status !== 0) {
    const first = String(result.stderr ?? '').split('\n').map((line) => line.trim()).find(Boolean);
    throw new CallError(text, first ?? `exited ${result.status ?? result.signal}`);
  }
  return result.stdout;
}

// The arguments as { until, pulls: [{ name, repo, number, since }] } or { until, commit }, times in milliseconds, or
// null when they don't fit the usage or a time of the right shape names no date, such as month 13, which would never
// let the limit pass.
export function parseArgs(argv) {
  if (argv.length < 3 || argv[0] !== '--until' || !TIME.test(argv[1])) return null;
  const until = Date.parse(argv[1]);
  if (Number.isNaN(until)) return null;
  if (argv[2] === '--commit') {
    const commit = argv[3]?.toLowerCase() ?? '';
    return argv.length === 4 && COMMIT.test(commit) ? { until, commit } : null;
  }
  const pulls = [];
  for (const arg of argv.slice(2)) {
    const at = arg.lastIndexOf('@');
    const match = PULL.exec(arg.slice(0, Math.max(at, 0)));
    if (at < 0 || !match || !TIME.test(arg.slice(at + 1))) return null;
    const since = Date.parse(arg.slice(at + 1));
    if (Number.isNaN(since)) return null;
    const repo = match[1] === undefined ? '{owner}/{repo}' : `${match[1]}/${match[2]}`;
    pulls.push({ name: arg.slice(0, at), repo, number: Number(match[3]), since });
  }
  return { until, pulls };
}

// The next wait, in seconds: back to the first once anything moved, else twice the last, up to the longest.
export const nextWait = (wait, moved) => (moved ? FIRST_WAIT : Math.min(wait * 2, LONGEST_WAIT));

const isObject = (value) => value !== null && typeof value === 'object';
const isText = (value) => value === null || typeof value === 'string';
const isPull = (pull) => isObject(pull) && typeof pull.state === 'string' && typeof pull.merged === 'boolean'
  && isText(pull.mergeable_state) && typeof pull.updated_at === 'string' && isObject(pull.head)
  && typeof pull.head.sha === 'string' && /^[0-9a-f]{40}$/.test(pull.head.sha);
const isReview = (review) => isObject(review) && isText(review.submitted_at) && isText(review.body);
const isComment = (comment) => isObject(comment) && typeof comment.updated_at === 'string' && isText(comment.body);
const isRun = (run) => isObject(run) && typeof run.status === 'string' && isText(run.completed_at) && isText(run.conclusion);
const FAILED = new Set(['failure', 'timed_out', 'startup_failure', 'action_required']);
const isOwn = (body) => /^\s*(Autopilot:|\/)/.test(body ?? '');

// What gh api answers at path, parsed; an answer that isn't JSON, named with the parse error, or that isOk refuses is
// a failed call.
function readJson(gh, path, isOk, what) {
  const args = ['api', path];
  const text = gh(args);
  let answer;
  try {
    answer = JSON.parse(text);
  } catch (error) {
    throw new CallError(['gh', ...args].join(' '), `unexpected answer: not JSON (${error.message})`);
  }
  if (!isOk(answer)) throw new CallError(['gh', ...args].join(' '), `unexpected answer: no ${what}`);
  return answer;
}

// Every item of a list gh api reads at path, a page of 100 at a time until a page holds fewer; pick takes the list
// out of a page's answer.
function readPages(gh, path, pick, isItem, what) {
  const items = [];
  for (let page = 1; ; page += 1) {
    const paged = `${path}${path.includes('?') ? '&' : '?'}per_page=${PAGE_SIZE}&page=${page}`;
    const list = pick(readJson(gh, paged, (answer) => isObject(answer) && Array.isArray(pick(answer)) && pick(answer).every(isItem), what));
    items.push(...list);
    if (list.length < PAGE_SIZE) return items;
  }
}

// Reads one pull request: its events in EVENTS order, whether a check run on its head is pending, and a key that
// changes with its head, updated_at or mergeable_state.
export function readPull({ repo, number, since }, gh = call) {
  const base = `repos/${repo}`;
  const pull = readJson(gh, `${base}/pulls/${number}`, isPull, 'pull request');
  const key = `${pull.head.sha} ${pull.updated_at} ${pull.mergeable_state}`;
  if (pull.merged) return { events: ['merged'], pending: false, key };
  if (pull.state === 'closed') return { events: ['closed'], pending: false, key };
  const found = new Set();
  if (pull.mergeable_state === 'dirty') found.add('conflict');
  if (pull.mergeable_state === 'behind') found.add('behind');
  const after = (time) => time !== null && Date.parse(time) >= since;
  const reviews = readPages(gh, `${base}/pulls/${number}/reviews`, (answer) => answer, isReview, 'list of reviews');
  if (reviews.some((review) => after(review.submitted_at) && !isOwn(review.body))) found.add('review');
  const from = new Date(since).toISOString().replace('.000Z', 'Z');
  const comments = [`${base}/issues/${number}/comments?since=${from}`, `${base}/pulls/${number}/comments?since=${from}`]
    .flatMap((path) => readPages(gh, path, (answer) => answer, isComment, 'list of comments'));
  if (comments.some((comment) => after(comment.updated_at) && !isOwn(comment.body))) found.add('comment');
  const runs = readPages(gh, `${base}/commits/${pull.head.sha}/check-runs`, (answer) => answer.check_runs, isRun, 'check_runs list of check runs');
  const pending = runs.some((run) => run.status !== 'completed');
  // A check run that passes while another is pending needs nothing: the last one to complete raises the event.
  const completed = runs.filter((run) => run.status === 'completed' && after(run.completed_at));
  if (completed.some((run) => !pending || FAILED.has(run.conclusion))) found.add('check');
  return { events: EVENTS.filter((event) => found.has(event)), pending, key };
}

const sleepSeconds = (seconds) => new Promise((resolve) => { setTimeout(resolve, seconds * 1000); });

// Watches until a pull request has an event, a read fails or until passes; returns the state, a [name, events] line
// per pull request and a [call, message] error per failed read.
export async function watch({ until, pulls }, { read = readPull, sleep = sleepSeconds, now = Date.now } = {}) {
  const keys = new Map();
  let wait = FIRST_WAIT;
  for (;;) {
    const left = until - now();
    if (left <= 0) return { state: 'limit', lines: pulls.map((pull) => [pull.name, []]), errors: [] };
    await sleep(Math.min(wait, Math.ceil(left / 1000)));
    const lines = [];
    const errors = [];
    let moved = false;
    for (const pull of pulls) {
      try {
        const result = read(pull);
        lines.push([pull.name, result.events]);
        if (result.pending || (keys.has(pull.name) && keys.get(pull.name) !== result.key)) moved = true;
        keys.set(pull.name, result.key);
      } catch (error) {
        if (!(error instanceof CallError)) throw error;
        lines.push([pull.name, ['failed']]);
        errors.push([error.call, error.message]);
      }
    }
    if (errors.length) return { state: 'failed', lines, errors };
    if (lines.some(([, events]) => events.length)) return { state: 'events', lines, errors };
    wait = nextWait(wait, moved);
  }
}

// Watches a commit's Actions runs until two checks in a row give runs, one gives stopped or until passes; returns the
// state and the last check's result. A check with a run that hasn't completed, or whose lines differ from the ones of
// the check before, counts as something moving. The second of two checks that give runs may come after until.
export async function watchCommit({ until, commit }, { check = checkDefaultBranch, sleep = sleepSeconds, now = Date.now } = {}) {
  let last;
  let wait = FIRST_WAIT;
  for (;;) {
    const left = until - now();
    const confirming = last?.state === 'runs';
    if (last && left <= 0 && !confirming) return { state: 'limit', check: last };
    if (confirming) await sleep(FIRST_WAIT);
    else if (left > 0) await sleep(Math.min(wait, Math.ceil(left / 1000)));
    const result = check({ commit });
    if (result.state === 'stopped' || (confirming && result.state === 'runs')) return { state: result.state, check: result };
    wait = nextWait(wait, (result.running ?? []).length > 0 || (last !== undefined && formatCheck(last) !== formatCheck(result)));
    last = result;
  }
}

// The state line, then the last check's lines after its own state line, which says what that one check gave.
export const formatCommitReport = ({ state, check }) => `state=${state}\n${formatCheck(check).replace(/^state=.*\n/, '')}`;

// A field as a line prints it: a JSON string when it holds a tab, a carriage return or a line feed, or starts with ".
export const field = (value) => (/[\t\r\n]/.test(value) || value.startsWith('"') ? JSON.stringify(value) : value);

// The state line, one pull= line per pull request, then each error= line, each ending in a line feed.
export function formatReport({ state, lines, errors }) {
  const out = [`state=${state}`, ...lines.map(([name, events]) => `pull=${name}\t${events.length ? events.join(',') : 'none'}`)];
  out.push(...errors.map(([text, message]) => `error=${field(text)}\t${field(message)}`));
  return `${out.join('\n')}\n`;
}

export async function main(argv, io = {}) {
  const args = parseArgs(argv);
  if (!args) {
    process.stderr.write(`${USAGE}\n`);
    return 2;
  }
  const result = args.commit ? await watchCommit(args, io) : await watch(args, io);
  process.stdout.write(args.commit ? formatCommitReport(result) : formatReport(result));
  return EXIT_CODES[result.state];
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = await main(process.argv.slice(2));
