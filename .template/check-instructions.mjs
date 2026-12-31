// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Checks what the project's instruction files put into an agent's context (the template's ADR-0976). Every session
// loads AGENTS.md, CLAUDE.md and each instruction file whose scope is every file; touching a file also loads each
// instruction file whose scope names it. A problem is:
// - an instruction file over FILE_LIMIT characters, which no agent reads whole in one call
// - more than ALWAYS_LIMIT characters that every session loads, or more than SCOPED_LIMIT that one touched file adds
// - a file in .github/instructions/ with no applyTo, which Copilot CLI loads in every session
// - an @ import of a file Copilot CLI loads on its own, which it then loads twice (the template's ADR-0970)
// - in a project with .claude/, a scoped file in .github/instructions/ that no .claude/rules/ file names with the same
//   paths, which Claude Code, which ignores applyTo, never reads
// A project raises a limit in .github/instructions/budgets.json, which holds "always", "scoped" and "files", the limit
// of one file by its path, each only while it needs more than the limit here.
// check-markdown.mjs runs it when it is given no file, so CI's "Markdown checks" job does.
// Usage: node .template/check-instructions.mjs [--write]
// --write writes budgets.json with the present size of whatever is over a limit, and deletes it when nothing is.

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { posix } from 'node:path';
import { pathToFileURL } from 'node:url';

export const FILE_LIMIT = 65000;
export const ALWAYS_LIMIT = 160000;
export const SCOPED_LIMIT = 160000;
const BUDGETS = '.github/instructions/budgets.json';
const ENTRIES = ['AGENTS.md', 'CLAUDE.md', '.claude/CLAUDE.md', 'GEMINI.md', '.github/copilot-instructions.md'];
const SHARED = /^\.github\/instructions\/.+\.instructions\.md$/;
const RULE = /^\.claude\/rules\/.+\.md$/;

// A fence opens and closes at any indentation, so a fenced block indented under a list item, as CommonMark reads one
// there, is skipped too.
const FENCE = /^\s*(`{3,}|~{3,})(.*)$/;

// Returns a function that takes a text's lines in order and returns true for each line that opens, is inside or closes
// a fenced code block. A block closes only on a bare run of its opening character at least as long, and an unclosed
// block runs to the end.
export function fenceTracker() {
  let open = '';
  return (line) => {
    const match = FENCE.exec(line);
    if (open === '') {
      if (match) open = match[1];
      return match !== null;
    }
    if (match && match[1][0] === open[0] && match[1].length >= open.length && match[2].trim() === '') open = '';
    return true;
  };
}

/** Splits a list of globs at its commas, but for the commas inside braces, and expands each brace. */
export function globsOf(list) {
  const parts = [];
  let depth = 0;
  let part = '';
  for (const char of list) {
    if (char === '{') depth += 1;
    if (char === '}') depth -= 1;
    if (char === ',' && depth === 0) {
      parts.push(part);
      part = '';
    } else part += char;
  }
  const expand = (glob) => {
    const brace = /\{([^{}]*)\}/.exec(glob);
    if (!brace) return [glob];
    const [before, after] = [glob.slice(0, brace.index), glob.slice(brace.index + brace[0].length)];
    return brace[1].split(',').flatMap((option) => expand(before + option + after));
  };
  return [...parts, part].map((glob) => glob.trim()).filter((glob) => glob !== '').flatMap(expand);
}

/** The regular expression a glob means: ** is any number of folders, * and ? stay inside one. */
export function globPattern(glob) {
  const source = glob.replace(/\*\*\/|\*\*|[*?]|[.+^$()|[\]\\{}]/g, (token) => {
    if (token === '**/') return '(?:.*/)?';
    if (token === '**') return '.*';
    if (token === '*') return '[^/]*';
    if (token === '?') return '[^/]';
    return `\\${token}`;
  });
  return new RegExp(`^${source}$`);
}

/** The globs a front matter's key holds, as a string or a list, or null when it has no such key or it names none. */
export function scopeOf(text, key) {
  const front = /^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)/.exec(text);
  if (!front) return null;
  const lines = front[1].split(/\r?\n/);
  const at = lines.findIndex((line) => line.startsWith(`${key}:`));
  if (at < 0) return null;
  const unquote = (value) => value.trim().replace(/^(["'])(.*)\1$/, '$2');
  const inline = unquote(lines[at].slice(key.length + 1));
  if (inline !== '') return globsOf(inline.replace(/^\[(.*)\]$/, '$1').replace(/["']/g, ''));
  const items = [];
  for (const line of lines.slice(at + 1)) {
    const item = /^\s*-\s+(.*)$/.exec(line);
    if (!item) break;
    items.push(...globsOf(unquote(item[1])));
  }
  return items.length > 0 ? items : null;
}

/** The paths a file imports with @, outside code, resolved from its folder. */
export function importsOf(path, text) {
  const inFence = fenceTracker();
  const lines = text.split(/\r?\n/).filter((line) => !inFence(line));
  const prose = lines.join('\n').replace(/(`+)[^`][\s\S]*?\1/g, '');
  return [...prose.matchAll(/(?:^|\s)@([\w./~-]+)/g)].map(([, target]) => {
    const file = target.replace(/\.+$/, '');
    return posix.normalize(posix.join(posix.dirname(path), file));
  });
}

const everyFile = (globs) => globs.some((glob) => ['**', '**/*', '*'].includes(glob));

/** Reads the instruction files among the paths and returns { always, scoped, problems }. */
export function survey(paths, read) {
  const always = [];
  const scoped = [];
  const problems = [];
  const files = new Set(paths);
  const rules = [];
  for (const path of paths) {
    const entry = ENTRIES.includes(path);
    if (!entry && !SHARED.test(path) && !RULE.test(path)) continue;
    const text = read(path);
    const size = text.length;
    if (entry) {
      always.push({ path, size });
      for (const target of importsOf(path, text)) {
        if (!files.has(target)) continue;
        if (ENTRIES.includes(target) || SHARED.test(target)) {
          problems.push(`${path}: imports ${target}, which Copilot CLI loads on its own, so it loads twice; name it without the @`);
        } else if (!always.some((file) => file.path === target)) always.push({ path: target, size: read(target).length });
      }
      continue;
    }
    const shared = SHARED.test(path);
    const globs = scopeOf(text, shared ? 'applyTo' : 'paths');
    if (!shared) rules.push({ text, globs });
    if (globs === null && shared) {
      problems.push(`${path}: has no applyTo that names a file, so Copilot CLI loads it in every session; name the files it governs`);
    }
    if (globs === null || everyFile(globs)) always.push({ path, size });
    else scoped.push({ path, size, globs, patterns: globs.map(globPattern) });
  }
  if (paths.some((path) => path.startsWith('.claude/'))) {
    for (const { path, globs } of scoped.filter((file) => SHARED.test(file.path))) {
      if (globs.every((glob) => glob.startsWith('.github/instructions/'))) continue;
      const naming = rules.filter(({ text }) => text.includes(posix.basename(path)));
      const covered = new Set(naming.flatMap((rule) => rule.globs ?? globs));
      const missing = globs.filter((glob) => !covered.has(glob));
      if (missing.length > 0) {
        problems.push(`${path}: no .claude/rules/ file names it for ${missing.join(', ')}, so Claude Code doesn't read it there`);
      }
    }
  }
  return { always, scoped, problems };
}

/** The touched file whose scoped instruction files are the most characters, with those files. */
export function heaviest(paths, scoped) {
  let worst = { path: null, size: 0, files: [] };
  for (const path of paths) {
    const files = scoped.filter(({ patterns }) => patterns.some((pattern) => pattern.test(path)));
    const size = files.reduce((sum, file) => sum + file.size, 0);
    if (size > worst.size) worst = { path, size, files };
  }
  return worst;
}

const count = (number) => number.toLocaleString('en-US');
const list = (files) =>
  [...files].sort((a, b) => b.size - a.size).slice(0, 6).map(({ path, size }) => `  ${count(size)}  ${path}`);

function readBudgets() {
  if (!existsSync(BUDGETS)) return {};
  const budgets = JSON.parse(readFileSync(BUDGETS, 'utf8'));
  const values = [budgets.always ?? 1, budgets.scoped ?? 1, ...Object.values(budgets.files ?? {})];
  if (!values.every((value) => Number.isInteger(value) && value > 0)) throw new Error('a budget is not a whole number');
  return budgets;
}

function trackedFiles() {
  const output = execFileSync('git', ['ls-files', '-z', '--cached', '--others', '--exclude-standard'], {
    encoding: 'utf8',
    maxBuffer: 1 << 28,
  });
  return [...new Set(output.split('\0'))].filter((path) => path !== '' && existsSync(path)).sort();
}

/** Checks the working folder's project and returns the exit code: 0, 1 for a problem, 2 when a read fails. */
export function main(argv = [], log = console.log) {
  let paths;
  let budgets;
  try {
    paths = trackedFiles();
    budgets = readBudgets();
  } catch (error) {
    log(`check-instructions: couldn't read the project's files or ${BUDGETS}: ${error.message}`);
    return 2;
  }
  const { always, scoped, problems } = survey(paths, (path) => readFileSync(path, 'utf8'));
  if (always.length + scoped.length === 0) return 0;
  const total = always.reduce((sum, file) => sum + file.size, 0);
  const worst = heaviest(paths, scoped);
  const sizes = [...always, ...scoped];

  if (argv.includes('--write')) {
    const files = Object.fromEntries(sizes.filter(({ size }) => size > FILE_LIMIT).map(({ path, size }) => [path, size]));
    const next = {
      ...(total > ALWAYS_LIMIT ? { always: total } : {}),
      ...(worst.size > SCOPED_LIMIT ? { scoped: worst.size } : {}),
      ...(Object.keys(files).length > 0 ? { files } : {}),
    };
    if (Object.keys(next).length > 0) writeFileSync(BUDGETS, `${JSON.stringify(next, null, 2)}\n`);
    else rmSync(BUDGETS, { force: true });
    log(Object.keys(next).length > 0 ? `Wrote ${BUDGETS}` : 'Everything is within its limit, so there are no budgets');
    return 0;
  }

  for (const [path, budget] of Object.entries(budgets.files ?? {})) {
    if (!sizes.some((file) => file.path === path)) problems.push(`${BUDGETS}: ${path} is no instruction file; delete its budget`);
    else if (budget <= FILE_LIMIT) problems.push(`${BUDGETS}: ${path} needs no budget of ${count(budget)}; delete it`);
  }
  for (const { path, size } of sizes) {
    const limit = Math.max(FILE_LIMIT, budgets.files?.[path] ?? 0);
    if (size > limit) problems.push(`${path}: ${count(size)} characters, over ${count(limit)}; split it by the files its rules govern`);
  }
  const alwaysLimit = Math.max(ALWAYS_LIMIT, budgets.always ?? 0);
  if (total > alwaysLimit) {
    problems.push(`Every session loads ${count(total)} characters of instructions, over ${count(alwaysLimit)}; scope what not every task needs:`, ...list(always));
  }
  const scopedLimit = Math.max(SCOPED_LIMIT, budgets.scoped ?? 0);
  if (worst.size > scopedLimit) {
    problems.push(`Touching ${worst.path} loads ${count(worst.size)} characters of scoped instructions, over ${count(scopedLimit)}; narrow or split:`, ...list(worst.files));
  }
  for (const problem of problems) log(problem);
  log(
    `Instruction files: every session loads ${count(total)} characters` +
      (worst.path === null ? '' : `, and touching a file adds at most ${count(worst.size)} (${worst.path})`),
  );
  return problems.length > 0 ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
