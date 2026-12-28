// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Checks a commit on the default branch for Stop the Line, as the template's ADR-0918 says: it reads the Actions runs
// on the commit and classifies them as ADR-0067, ADR-0069 and ADR-0955 say, and lists each workflow that watches the
// commit and has no run on it, as ADR-0080 says. Its judgePush says whether a workflow's push trigger takes a push,
// reading the trigger and its filters as ADR-0917 says.
// Usage: node .template/check-default-branch.mjs [<commit>]
// Run in a clone, it runs git fetch origin and checks the newest commit of the default branch on origin, or the commit
// of 40 hexadecimal digits it is given. It prints state=runs, state=waits or state=stopped, then commit=<id>, then one
// <key>=<value> line per finding, and exits 0, 20 or 21 for the state. A call that fails answers nothing: the state is
// stopped, with an error=<call><TAB><message> line and none of the lines that call would have given. Any other argument
// exits 2, with the usage on standard error and no state= line.
import { spawnSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';

export const USAGE = 'Usage: node .template/check-default-branch.mjs [<commit>]';
export const EXIT_CODES = Object.freeze({ runs: 0, waits: 20, stopped: 21 });
// How long after its committer date a commit with no run that counts waits for one, as ADR-0918 decision 3 says.
export const WAIT_MS = 2 * 60 * 60 * 1000;
export const PAGE_SIZE = 100;
// How long one git or gh call may run before it is stopped and fails, since a call stuck on a prompt or a stalled
// connection would never return.
export const CALL_TIMEOUT_MS = 2 * 60 * 1000;
// The keys of the finding lines, in the order ADR-0918 and ADR-0955 print them; a key with no finding prints no line.
export const KEYS = ['failed', 'superseded', 'running', 'waiting', 'missing', 'unreadable', 'dependabot', 'error'];
const PASSED = new Set(['success', 'skipped', 'neutral']);
// GitHub files a run of these events under the default branch's newest commit, whatever started it, so it tests
// nothing of the commit and Stop the Line leaves it out.
const LEFT_OUT_EVENTS = new Set([
  'issue_comment', 'issues', 'pull_request_target', 'pull_request_review', 'pull_request_review_comment', 'discussion',
  'discussion_comment',
]);
const COMMIT = /^[0-9a-f]{40}$/;
const DATE = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:Z|[+-]\d{2}:\d{2})$/;

// A call that failed: the command line its error= line names, and the first line of its error.
export class CallError extends Error {
  constructor(call, message) {
    super(message);
    this.call = call;
  }
}

// Runs git or gh with no shell and returns what it prints. It throws a CallError when the command can't start, runs
// past timeoutMs or exits with a code other than 0. Past the timeout, Node stops it with SIGTERM, which lets git
// remove its lock files, and closes its pipes, so a process it started that holds them can't keep the call waiting.
export function call(tool, args, cwd, timeoutMs = CALL_TIMEOUT_MS) {
  const text = [tool, ...args].join(' ');
  const result = spawnSync(tool, args, { cwd, encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'pipe'], timeout: timeoutMs });
  if (result.error?.code === 'ETIMEDOUT') throw new CallError(text, `timed out after ${timeoutMs / 1000} s`);
  if (result.error) throw new CallError(text, result.error.message);
  if (result.status !== 0) {
    const first = String(result.stderr ?? '').split('\n').map((line) => line.trim()).find(Boolean);
    throw new CallError(text, first ?? `exited ${result.status ?? result.signal}`);
  }
  return result.stdout;
}

// The one line a git command prints, without its LF or CRLF; a line the pattern doesn't match is a failed call.
function readLine(tool, args, cwd, pattern) {
  const text = call(tool, args, cwd).trim();
  if (!pattern.test(text)) throw new CallError([tool, ...args].join(' '), `unexpected output: ${JSON.stringify(text.slice(0, 200))}`);
  return text;
}

const isRun = (run) => run !== null && typeof run === 'object' && typeof run.html_url === 'string'
  && typeof run.path === 'string' && typeof run.event === 'string' && typeof run.status === 'string'
  && (run.conclusion === null || typeof run.conclusion === 'string')
  && Number.isInteger(run.run_number) && Number.isInteger(run.run_attempt);

// Every item of a list gh api reads at path, a page of 100 at a time until a page holds fewer. pick takes the list out
// of a page's answer. A page that fails, or whose list isn't one of items that isItem passes, is a failed call whose
// message says the answer holds no <what>, and the pages before it are dropped with it.
function readPages(path, pick, isItem, what, cwd) {
  const items = [];
  for (let page = 1; ; page += 1) {
    const args = ['api', `${path}${path.includes('?') ? '&' : '?'}per_page=${PAGE_SIZE}&page=${page}`];
    const text = call('gh', args, cwd);
    let list;
    try { list = pick(JSON.parse(text)); } catch { list = undefined; }
    if (!Array.isArray(list) || !list.every(isItem)) throw new CallError(['gh', ...args].join(' '), `unexpected answer: no ${what}`);
    items.push(...list);
    if (list.length < PAGE_SIZE) return items;
  }
}

// Every run on the commit, as readPages reads them.
export function readRuns(commit, cwd) {
  return readPages(`repos/{owner}/{repo}/actions/runs?head_sha=${commit}`, (answer) => answer.workflow_runs, isRun, 'workflow_runs list of runs', cwd);
}

const hasFailed = (run) => run.status === 'completed' && !PASSED.has(run.conclusion);

// Classifies the runs as Stop the Line item 1 does. A Dependabot update job is left out of every list, and each failed
// one is named once on its own. A run of a left-out event is dropped. A failed run is superseded when a run of the same
// path with a higher run_number completed with success. Each finding is a list of its line's fields, and ran lists the
// path of each run that counts, once, whatever its event.
export function classifyRuns(runs) {
  const dependabot = new Set();
  const counted = [];
  for (const run of runs) {
    if (run.path.startsWith('dynamic/dependabot/')) {
      if (hasFailed(run)) dependabot.add(run.html_url);
    } else if (!LEFT_OUT_EVENTS.has(run.event)) {
      counted.push(run);
    }
  }
  const superseded = (run) => counted.some((later) => later.path === run.path && later.run_number > run.run_number
    && later.status === 'completed' && later.conclusion === 'success');
  return {
    counted: counted.length,
    failed: counted.filter((run) => hasFailed(run) && !superseded(run)).map((run) => [run.html_url, run.path, String(run.run_attempt)]),
    running: counted.filter((run) => run.status !== 'completed').map((run) => [run.html_url, run.path, run.status]),
    dependabot: [...dependabot].map((url) => [url]),
    ran: [...new Set(counted.map((run) => run.path))].sort(),
  };
}

// Whether `now` is still within the two hours after the commit's committer date, as ADR-0918 decision 3 says.
export const withinWait = (committed, now) => now < committed + WAIT_MS;

// The state ADR-0918 decision 3 gives: stopped on a failed call or run, a missing workflow, or an unreadable one once
// two hours have passed since the commit's committer date; else waits while a run hasn't completed, a workflow is
// waiting, an unreadable one is within those two hours, or, with no run that counts, until they pass; else runs.
export function decideState({
  error = [], failed = [], running = [], waiting = [], missing = [], unreadable = [], counted = 0, committed = 0, now = Date.now(),
}) {
  const within = withinWait(committed, now);
  if (error.length || failed.length || missing.length || (unreadable.length && !within)) return 'stopped';
  if (running.length || waiting.length || unreadable.length || (counted === 0 && within)) return 'waits';
  return 'runs';
}

// A field as a line prints it: a JSON string when it holds a tab, a carriage return or a line feed, or starts with ".
export function field(value) {
  return /[\t\r\n]/.test(value) || value.startsWith('"') ? JSON.stringify(value) : value;
}

// The state line, the commit line, then each key's lines, sorted by their first field, each ending in a line feed.
export function formatReport(result) {
  const byFirst = (a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0);
  const lines = [`state=${result.state}`, `commit=${result.commit ?? '-'}`];
  for (const key of KEYS) {
    for (const fields of [...(result[key] ?? [])].sort(byFirst)) lines.push(`${key}=${fields.map(field).join('\t')}`);
  }
  return lines.map((line) => `${line}\n`).join('');
}

// A workflow trigger the reader can't judge, as ADR-0917 decision 3 says: its message is the reason an unreadable=
// line gives.
export class UnreadableError extends Error {}

const CLASS = /^(?:[a-z](?:-[a-z])?|[A-Z](?:-[A-Z])?|[0-9](?:-[0-9])?)+$/;
const literal = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

// Compiles one filter pattern as GitHub's filter pattern cheat sheet reads it (ADR-0917 decision 4): * is any
// characters but /, ** any characters, and **/ also no folder at all, ? zero or one and + one or more of the character
// or class right before it, [...] one character of the a-z, A-Z and 0-9 it lists, \ makes the next character literal,
// and a leading ! negates the pattern. Returns { negated, regex }; throws an UnreadableError for a pattern it can't
// read.
export function compilePattern(pattern) {
  const negated = pattern.startsWith('!');
  const body = negated ? pattern.slice(1) : pattern;
  const fail = (why) => { throw new UnreadableError(`${why}: ${JSON.stringify(pattern)}`); };
  if (body === '') fail('an empty pattern');
  let source = '';
  let repeatable = false;
  for (let i = 0; i < body.length; i += 1) {
    const c = body[i];
    if (c === '*') {
      let end = i;
      while (body[end + 1] === '*') end += 1;
      if (end === i) source += '[^/]*';
      else if (body[end + 1] === '/') { source += '(?:.*/)?'; end += 1; }
      else source += '.*';
      i = end;
      repeatable = false;
    } else if (c === '?' || c === '+') {
      if (!repeatable) fail(`a ${c} with no character or class right before it`);
      source += c;
      repeatable = false;
    } else if (c === '[') {
      const close = body.indexOf(']', i + 1);
      const inside = close < 0 ? '' : body.slice(i + 1, close);
      if (!CLASS.test(inside) || [...inside.matchAll(/(.)-(.)/g)].some(([, from, to]) => from > to)) {
        fail('a bracket that is not closed or lists a character other than a-z, A-Z and 0-9');
      }
      source += `[${inside}]`;
      i = close;
      repeatable = true;
    } else if (c === '\\') {
      if (i + 1 === body.length) fail('a \\ at the end');
      i += 1;
      source += literal(body[i]);
      repeatable = true;
    } else {
      source += literal(c);
      repeatable = true;
    }
  }
  return { negated, regex: new RegExp(`^(?:${source})$`, 's') };
}

// Whether a filter's patterns take a name: the last pattern that matches decides, so a ! pattern after a match leaves
// the name out and a pattern after that takes it again, and a name no pattern matches is left out.
export function filterIncludes(patterns, name) {
  let included = false;
  for (const pattern of patterns) {
    const { negated, regex } = compilePattern(pattern);
    if (regex.test(name)) included = !negated;
  }
  return included;
}

// Checks a filter's list of patterns: each one the matcher reads, no ! pattern in a -ignore filter, and not only !
// patterns in another. Throws an UnreadableError for a list it can't judge.
export function checkFilter(key, patterns) {
  const compiled = patterns.map(compilePattern);
  if (key.endsWith('-ignore') && compiled.some((pattern) => pattern.negated)) {
    throw new UnreadableError(`a ! pattern in ${key}`);
  }
  if (!key.endsWith('-ignore') && compiled.every((pattern) => pattern.negated)) {
    throw new UnreadableError(`only ! patterns in ${key}`);
  }
}

// The filters a push trigger takes, as ADR-0917 decision 2 lists them.
export const FILTERS = ['branches', 'branches-ignore', 'tags', 'tags-ignore', 'paths', 'paths-ignore'];
const ON_KEY = /^(?:on|"on"|'on') *:(?= |$)/;
const PLAIN_START = { '&': 'an anchor', '*': 'an alias', '!': 'a tag', '|': 'a block scalar', '>': 'a block scalar', '{': 'a flow map' };
const isBlank = (line) => /^\s*(?:#.*)?$/.test(line);
const indentOf = (line) => line.length - line.trimStart().length;
const isItem = (line) => /^ *-(?: |$)/.test(line);
const unreadable = (line, why) => { throw new UnreadableError(line ? `line ${line}: ${why}` : why); };
// What follows a value on its line: nothing, or a comment after a space or a tab.
const checkRest = (rest, line) => { if (!/^(?:[ \t]+#.*|[ \t]*)$/.test(rest)) unreadable(line, `text after a value: ${JSON.stringify(rest.trim())}`); };

// Reads one scalar at s[i]: a single-quoted one, which writes a quote as '', a double-quoted one that holds no
// backslash, or a plain one, which ends at the end of the line or before " #", and in a flow list also before , or ].
// Returns its value and the index after it.
function readScalar(s, i, flow, line) {
  if (s[i] === "'") {
    let value = '';
    for (let j = i + 1; j < s.length; j += 1) {
      if (s[j] !== "'") value += s[j];
      else if (s[j + 1] === "'") { value += "'"; j += 1; } else return { value, end: j + 1 };
    }
    unreadable(line, 'a quoted scalar that spans lines');
  }
  if (s[i] === '"') {
    const close = s.indexOf('"', i + 1);
    if (close < 0) unreadable(line, 'a quoted scalar that spans lines');
    if (s.slice(i + 1, close).includes('\\')) unreadable(line, 'a double-quoted scalar that holds a backslash');
    return { value: s.slice(i + 1, close), end: close + 1 };
  }
  const stop = (flow ? /,|]| #|$/ : / #|$/).exec(s.slice(i));
  const value = s.slice(i, i + stop.index).trimEnd();
  if (value.includes('\t')) unreadable(line, 'a tab');
  if (value === '') unreadable(line, 'a missing value');
  if (PLAIN_START[value[0]]) unreadable(line, PLAIN_START[value[0]]);
  if (/^(?:[-?:](?: |$)|[[\]},%@`#'"])/.test(value) || (flow && /[[\]{}]/.test(value))) {
    unreadable(line, `a value the reader does not read: ${JSON.stringify(value)}`);
  }
  if (/:(?: |$)/.test(value)) unreadable(line, 'a map where a scalar belongs');
  return { value, end: i + stop.index };
}

// Reads a flow list that opens at s[i] and closes on the same line, such as [main, 'releases/**'].
function readFlowList(s, i, line) {
  const values = [];
  let j = i + 1;
  const skip = () => { while (s[j] === ' ') j += 1; };
  skip();
  if (s[j] === ']') j += 1;
  else {
    for (;;) {
      skip();
      if (j >= s.length) unreadable(line, 'a flow list that spans lines');
      if (s[j] === ',' || s[j] === ']') unreadable(line, 'an empty item in a flow list');
      const { value, end } = readScalar(s, j, true, line);
      values.push(value);
      j = end;
      skip();
      if (s[j] === ']') { j += 1; break; }
      if (s[j] !== ',') unreadable(line, 'a flow list that spans lines');
      j += 1;
    }
  }
  checkRest(s.slice(j), line);
  return values;
}

// Reads a block list item, - <scalar>.
function readItem(s, line) {
  let j = s.indexOf('-') + 1;
  while (s[j] === ' ') j += 1;
  if (j >= s.length) unreadable(line, 'an empty list item');
  const { value, end } = readScalar(s, j, false, line);
  checkRest(s.slice(end), line);
  return value;
}

// Reads a key line at s[i], <key>: <value>: the key, a plain or quoted scalar, and where its value starts on the line,
// or -1 when the line holds no value but a comment.
function readKey(s, i, line) {
  let key;
  let end;
  if (s[i] === "'" || s[i] === '"') ({ value: key, end } = readScalar(s, i, false, line));
  else {
    const match = /^[^\s#][^:]*?(?= *:(?: |$))/.exec(s.slice(i));
    if (!match) unreadable(line, 'a line that is no key');
    key = match[0];
    end = i + key.length;
    if (key.includes('\t')) unreadable(line, 'a tab');
    if (PLAIN_START[key[0]]) unreadable(line, PLAIN_START[key[0]]);
    if (/^(?:[-?:](?: |$)|[[\]},%@`])/.test(key)) unreadable(line, `a key the reader does not read: ${JSON.stringify(key)}`);
  }
  const colon = /^ *: */.exec(s.slice(end));
  if (!colon) unreadable(line, 'a line that is no key');
  const at = end + colon[0].length;
  return { key, valueAt: /^(?:#.*)?$/.test(s.slice(at)) ? -1 : at };
}

// Reads push's value: nothing, {} or null, or a block map of its filters, each a flow list on the filter's line or a
// block list below it whose items sit at the filter's indentation or deeper. Each filter's patterns must be ones
// checkFilter passes, and a filter and its -ignore form never come together.
function readPush(lines, n, valueAt, children) {
  const s = lines[n];
  if (valueAt >= 0) {
    const empty = /^(?:\{\}|null)(?= |$)/.exec(s.slice(valueAt));
    if (!empty) unreadable(n + 1, s[valueAt] === '{' ? 'a flow map other than {}' : 'a push value other than {}, null or a map of filters');
    checkRest(s.slice(valueAt + empty[0].length), n + 1);
    if (children.length) unreadable(children[0] + 1, "a line under a push value on the key's line");
    return {};
  }
  const filters = {};
  const indent = children.length ? indentOf(lines[children[0]]) : 0;
  for (let k = 0; k < children.length; k += 1) {
    const m = children[k];
    if (indentOf(lines[m]) !== indent) unreadable(m + 1, 'a line out of place under push');
    const { key, valueAt: at } = readKey(lines[m], indent, m + 1);
    if (!FILTERS.includes(key)) unreadable(m + 1, `a key push does not take: ${key}`);
    if (key in filters) unreadable(m + 1, `a second ${key} key`);
    let patterns;
    if (at >= 0) {
      if (lines[m][at] !== '[') unreadable(m + 1, `a ${key} filter that is not a list`);
      patterns = readFlowList(lines[m], at, m + 1);
    } else {
      const items = [];
      const below = (next) => indentOf(lines[next]) > indent || (indentOf(lines[next]) === indent && isItem(lines[next]));
      while (k + 1 < children.length && below(children[k + 1])) { k += 1; items.push(children[k]); }
      patterns = items.map((item) => {
        if (indentOf(lines[item]) !== indentOf(lines[items[0]]) || !isItem(lines[item])) {
          unreadable(item + 1, `a line out of place in the ${key} filter`);
        }
        return readItem(lines[item], item + 1);
      });
    }
    if (!patterns.length) unreadable(m + 1, `an empty ${key} filter`);
    try {
      checkFilter(key, patterns);
    } catch (error) {
      if (error instanceof UnreadableError) unreadable(m + 1, error.message);
      throw error;
    }
    filters[key] = patterns;
  }
  for (const [include, ignore] of [['branches', 'branches-ignore'], ['tags', 'tags-ignore'], ['paths', 'paths-ignore']]) {
    if (include in filters && ignore in filters) unreadable(n + 1, `both ${include} and ${ignore}`);
  }
  return filters;
}

// Reads a block map of events, each a key at one indentation: the value of each event other than push is skipped,
// whatever it holds, up to the next key at that indentation or less, so a block list at the event's own indentation,
// such as the cron items under schedule, belongs to it. A merge key, <<, is unreadable: its alias could bring in push.
function readEventMap(lines, body) {
  const indent = indentOf(lines[body[0]]);
  let push = null;
  let last = '';
  for (let k = 0; k < body.length; k += 1) {
    const n = body[k];
    const depth = indentOf(lines[n]);
    if (depth < indent) unreadable(n + 1, 'a line indented less than the events above it');
    if (depth > indent) continue;
    if (isItem(lines[n])) {
      if (last === 'push') unreadable(n + 1, 'a list under push at the indentation of the events');
      continue;
    }
    const { key, valueAt } = readKey(lines[n], depth, n + 1);
    if (key === '<<') unreadable(n + 1, 'a merge key');
    last = key;
    if (key !== 'push') continue;
    if (push) unreadable(n + 1, 'a second push key');
    const children = [];
    while (k + 1 < body.length && indentOf(lines[body[k + 1]]) > indent) { k += 1; children.push(body[k]); }
    push = readPush(lines, n, valueAt, children);
  }
  return push;
}

// Reads a workflow file's top-level on key in the subset of YAML ADR-0917 decision 2 gives. Returns null when its
// value holds no push event, or else push's filters, each a list of patterns, {} for a push with none. Throws an
// UnreadableError, whose message names the line and the reason, for anything outside that subset.
export function readPushTrigger(text) {
  const lines = text.replace(/^\uFEFF/, '').split('\n').map((line) => line.replace(/\r$/, ''));
  const keys = lines.flatMap((line, n) => (ON_KEY.test(line) ? [n] : []));
  if (keys.length === 0) unreadable(0, 'no top-level on key');
  if (keys.length > 1) unreadable(keys[1] + 1, 'a second top-level on key');
  const at = keys[0];
  const body = [];
  for (let n = at + 1; n < lines.length && !/^(?!-(?: |$))[^\s#]/.test(lines[n]); n += 1) {
    if (isBlank(lines[n])) continue;
    if (/^ *\t/.test(lines[n])) unreadable(n + 1, 'a tab in the indentation');
    body.push(n);
  }
  const head = lines[at];
  const keyMatch = ON_KEY.exec(head);
  const i = keyMatch[0].length + /^ */.exec(head.slice(keyMatch[0].length))[0].length;
  let events;
  if (!/^(?:#.*)?$/.test(head.slice(i))) {
    if (head[i] === '[') events = readFlowList(head, i, at + 1).map((value) => [value, at + 1]);
    else {
      const { value, end } = readScalar(head, i, false, at + 1);
      checkRest(head.slice(end), at + 1);
      events = [[value, at + 1]];
    }
    if (body.length) unreadable(body[0] + 1, "a line under an on value on the key's line");
  } else if (!body.length) unreadable(at + 1, 'an on key with no value');
  else if (!isItem(lines[body[0]])) return readEventMap(lines, body);
  else {
    events = body.map((n) => {
      if (indentOf(lines[n]) !== indentOf(lines[body[0]]) || !isItem(lines[n])) unreadable(n + 1, 'a line out of place in the list of events');
      return [readItem(lines[n], n + 1), n + 1];
    });
  }
  if (!events.length) unreadable(at + 1, 'an on value with no event');
  const pushes = events.filter(([value]) => value === 'push');
  if (pushes.length > 1) unreadable(pushes[1][1], 'a second push event');
  return pushes.length ? {} : null;
}

// A push of more commits than this passes every path filter, since GitHub then always runs the workflow, and a path
// filter is unreadable for a push that changed more files than this, since GitHub then reads only that many, in an
// order the check can't see (ADR-0917 decision 5).
export const MAX_COMMITS = 1000;
export const MAX_FILES = 3000;

// Whether a workflow's push trigger takes a push to a branch, as ADR-0917 decision 5 says. text is the workflow file's
// text at the commit, branch the pushed branch's name, paths the files that git diff --no-renames --name-only <base>
// <commit> lists, and commits the number of commits the push brought, git rev-list --count <base>..<commit>. Answers
// { answer: 'takes' }, { answer: 'skips' }, or { answer: 'unreadable', reason } for a trigger it can't judge, never
// skips for one. Throws a TypeError for an argument of the wrong shape, which is the caller's error.
export function judgePush(text, { branch, paths, commits } = {}) {
  if (typeof text !== 'string') throw new TypeError('judgePush: text must be a string');
  if (typeof branch !== 'string' || branch === '') throw new TypeError('judgePush: branch must be a branch name');
  if (!Array.isArray(paths) || !paths.every((path) => typeof path === 'string' && path !== '')) {
    throw new TypeError('judgePush: paths must be a list of paths');
  }
  if (!Number.isInteger(commits) || commits < 0) throw new TypeError('judgePush: commits must be a count of commits');
  let push;
  try {
    push = readPushTrigger(text);
  } catch (error) {
    if (error instanceof UnreadableError) return { answer: 'unreadable', reason: error.message };
    throw error;
  }
  if (push === null) return { answer: 'skips' };
  const has = (key) => key in push;
  if ((has('tags') || has('tags-ignore')) && !has('branches') && !has('branches-ignore')) return { answer: 'skips' };
  if (has('branches') && !filterIncludes(push.branches, branch)) return { answer: 'skips' };
  if (has('branches-ignore') && filterIncludes(push['branches-ignore'], branch)) return { answer: 'skips' };
  if ((!has('paths') && !has('paths-ignore')) || commits > MAX_COMMITS) return { answer: 'takes' };
  if (paths.length > MAX_FILES) {
    return { answer: 'unreadable', reason: `a path filter, and the push changed ${paths.length} files, more than the ${MAX_FILES} GitHub reads` };
  }
  const passes = has('paths')
    ? paths.some((path) => filterIncludes(push.paths, path))
    : paths.some((path) => !filterIncludes(push['paths-ignore'], path));
  return { answer: passes ? 'takes' : 'skips' };
}

const isWorkflow = (workflow) => workflow !== null && typeof workflow === 'object' && typeof workflow.path === 'string'
  && typeof workflow.state === 'string';

// Every workflow GitHub lists for the repository, with its path and its state, as readPages reads them.
export function readWorkflows(cwd) {
  return readPages('repos/{owner}/{repo}/actions/workflows', (answer) => answer.workflows, isWorkflow, 'workflows list of workflows', cwd);
}

const isPull = (pull) => pull !== null && typeof pull === 'object' && Number.isInteger(pull.number)
  && (pull.merge_commit_sha === null || typeof pull.merge_commit_sha === 'string');

// The pull requests GitHub associates with a commit, as readPages reads them.
export function readPulls(commit, cwd) {
  return readPages(`repos/{owner}/{repo}/commits/${commit}/pulls`, (answer) => answer, isPull, 'list of pull requests', cwd);
}

// The commit the push that brought commit started from, as Stop the Line item 1 says: <commit>~<k> after a rebase
// merge that added a pull request's k commits, else <commit>^1, as after a merge commit or a squash merge. It was a
// rebase merge when commit has one parent, the pull request whose merge_commit_sha is commit has a commits count k of
// more than 1, and the commit k - 1 first parents back belongs to that pull request too; a history too short to hold
// that commit rules it out. A root commit, which has no parent, gives null: the push brought every file in it.
export function findBase(commit, cwd) {
  const ids = readLine('git', ['rev-list', '--parents', '-n', '1', commit], cwd, /^[0-9a-f]{40}(?: [0-9a-f]{40})*$/).split(' ');
  if (ids.length === 1) return null;
  if (ids.length > 2) return `${commit}^1`;
  const pull = readPulls(commit, cwd).find((item) => item.merge_commit_sha === commit);
  if (!pull) return `${commit}^1`;
  const args = ['api', `repos/{owner}/{repo}/pulls/${pull.number}`];
  const text = call('gh', args, cwd);
  let k;
  try { k = JSON.parse(text).commits; } catch { k = undefined; }
  if (!Number.isInteger(k) || k < 1) throw new CallError(['gh', ...args].join(' '), 'unexpected answer: no commits count');
  if (k === 1) return `${commit}^1`;
  const first = readLine('git', ['rev-list', '--first-parent', `--skip=${k - 1}`, '-n', '1', commit], cwd, /^(?:[0-9a-f]{40})?$/);
  return first && readPulls(first, cwd).some((item) => item.number === pull.number) ? `${commit}~${k}` : `${commit}^1`;
}

// The workflows that watch commit and have no run on it, as Stop the Line item 1 says: each file in .github/workflows/
// at commit that ends in .yml or .yaml, that ran doesn't list, that GitHub lists as active, and whose push trigger
// takes a push of commit to branch, as judgePush says over the files the push changed and the commits it brought.
// Returns watching, a [path] for each, and unreadable, a [path, reason] for each such workflow whose trigger judgePush
// can't read. It reads no list of workflows when no file lacks a run, and no diff when no active workflow lacks one.
export function findWatching({ commit, branch, ran, cwd }) {
  const found = { watching: [], unreadable: [] };
  const files = call('git', ['ls-tree', '-z', '--name-only', commit, '.github/workflows/'], cwd).split('\0')
    .filter((path) => /\.ya?ml$/.test(path) && !ran.includes(path));
  if (!files.length) return found;
  const active = new Set(readWorkflows(cwd).filter((workflow) => workflow.state === 'active').map((workflow) => workflow.path));
  const unseen = files.filter((path) => active.has(path));
  if (!unseen.length) return found;
  const base = findBase(commit, cwd);
  const changed = base === null ? ['ls-tree', '-r', '-z', '--name-only', commit] : ['diff', '--no-renames', '--name-only', '-z', base, commit];
  const paths = call('git', changed, cwd).split('\0').filter(Boolean);
  const commits = base === null ? 1 : Number(readLine('git', ['rev-list', '--count', `${base}..${commit}`], cwd, /^\d+$/));
  for (const path of unseen) {
    const judged = judgePush(call('git', ['show', `${commit}:${path}`], cwd), { branch, paths, commits });
    if (judged.answer === 'takes') found.watching.push([path]);
    else if (judged.answer === 'unreadable') found.unreadable.push([path, judged.reason]);
  }
  return found;
}

// The default branch's name: the one refs/remotes/origin/HEAD names, or, in a clone without that ref, as a cloud
// session's checkout can be, the one the remote names. git ls-remote --symref origin HEAD prints it on its own line.
export function readDefaultBranch(cwd) {
  let head;
  try {
    head = call('git', ['symbolic-ref', '--short', 'refs/remotes/origin/HEAD'], cwd).trim();
  } catch (error) {
    if (!(error instanceof CallError)) throw error;
    const args = ['ls-remote', '--symref', 'origin', 'HEAD'];
    const text = call('git', args, cwd).trim();
    const named = /^ref: refs\/heads\/(\S+)\tHEAD\r?$/m.exec(text);
    if (!named) throw new CallError(['git', ...args].join(' '), `unexpected output: ${JSON.stringify(text.slice(0, 200))}`);
    return named[1];
  }
  if (!/^origin\/\S+$/.test(head)) throw new CallError('git symbolic-ref --short refs/remotes/origin/HEAD', `unexpected output: ${JSON.stringify(head.slice(0, 200))}`);
  return head.slice('origin/'.length);
}

// The URL of the run that took the place of a run on commit cancelled before it started, as ADR-0955 decision 1 says,
// or null when none did. The run is a push run with the conclusion cancelled and no job in any attempt; a page of one
// job answers that, since only whether there is one counts. The run in its place has the same workflow, a higher
// run_number, isn't cancelled itself and is on a later commit of the default branch, which are read from the oldest.
export function findReplacement({ run, commit, branch, cwd }) {
  const id = /\/actions\/runs\/(\d+)$/.exec(run.html_url)?.[1];
  if (run.event !== 'push' || run.conclusion !== 'cancelled' || !id) return null;
  const args = ['api', `repos/{owner}/{repo}/actions/runs/${id}/jobs?filter=all&per_page=1`];
  const text = call('gh', args, cwd);
  let jobs;
  try { jobs = JSON.parse(text).jobs; } catch { jobs = undefined; }
  if (!Array.isArray(jobs)) throw new CallError(['gh', ...args].join(' '), 'unexpected answer: no jobs list');
  if (jobs.length) return null;
  const range = ['rev-list', '--reverse', '--first-parent', `${commit}..origin/${branch}`];
  const later = call('git', range, cwd).split('\n').map((line) => line.trim()).filter(Boolean);
  if (!later.every((line) => COMMIT.test(line))) throw new CallError(['git', ...range].join(' '), 'unexpected output: not a list of commits');
  for (const next of later) {
    const found = readRuns(next, cwd).find((item) => item.path === run.path && item.run_number > run.run_number
      && item.conclusion !== 'cancelled' && !LEFT_OUT_EVENTS.has(item.event));
    if (found) return found.html_url;
  }
  return null;
}

// Fetches origin, reads the default branch's name and its newest commit, unless a commit is given, the commit's
// committer date, its runs, the workflows that watch it and what replaced each run that was cancelled, in that order.
// The first call that fails ends the check: the state is stopped, and the report holds an error= line that names the
// call and the lines the calls before it gave, none of its own. So when a read of what replaced a cancelled run fails,
// that run has no superseded= line and its failed= line stays. A workflow that watches the commit and has no run on it
// is waiting until two hours after the commit's committer date, and missing from then on.
export function checkDefaultBranch({ commit, cwd = process.cwd(), now = Date.now() } = {}) {
  const result = { state: 'stopped', commit: commit ?? null };
  try {
    call('git', ['fetch', 'origin'], cwd);
    result.branch = readDefaultBranch(cwd);
    result.commit ??= readLine('git', ['rev-parse', `origin/${result.branch}`], cwd, COMMIT);
    const date = readLine('git', ['log', '-1', '--format=%cI', result.commit], cwd, DATE);
    const committed = Date.parse(date);
    if (Number.isNaN(committed)) throw new CallError(`git log -1 --format=%cI ${result.commit}`, `unexpected output: ${JSON.stringify(date)}`);
    const listed = readRuns(result.commit, cwd);
    const runs = classifyRuns(listed);
    Object.assign(result, runs);
    const { watching, unreadable } = findWatching({ commit: result.commit, branch: result.branch, ran: runs.ran, cwd });
    result[withinWait(committed, now) ? 'waiting' : 'missing'] = watching;
    result.unreadable = unreadable;
    result.superseded = [];
    for (const [url, path] of runs.failed) {
      const run = listed.find((item) => item.html_url === url);
      const later = findReplacement({ run, commit: result.commit, branch: result.branch, cwd });
      if (!later) continue;
      result.failed = result.failed.filter(([failed]) => failed !== url);
      result.superseded.push([url, path, later]);
    }
    result.state = decideState({ ...result, committed, now });
  } catch (error) {
    if (!(error instanceof CallError)) throw error;
    result.error = [[error.call, error.message]];
  }
  return result;
}

export function main(argv, cwd = process.cwd()) {
  if (argv.length > 1 || (argv.length === 1 && !COMMIT.test(argv[0].toLowerCase()))) {
    process.stderr.write(`${USAGE}\n`);
    return 2;
  }
  const result = checkDefaultBranch({ commit: argv[0]?.toLowerCase(), cwd });
  process.stdout.write(formatReport(result));
  return EXIT_CODES[result.state];
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
