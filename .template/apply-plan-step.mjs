// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Applies the edits of one step of a PLAN.md to a folder, as an executor reads them, so every planner and executor
// applies a step's text the same way.
// Usage: node .template/apply-plan-step.mjs <step number> [--plan <file>] [--root <folder>] [--check]
// --plan is the plan, PLAN.md by default; --root is the folder the edits' paths are relative to, the current folder by
// default; --check does everything but write the files, and prints what each edit would do, as in "would append to".
// The plan is read as UTF-8 and must be LF-only. The step is the text from its heading, a line
// "### [<marker>] <number>. <title>", to the next heading of one to three # outside a fenced block. An edit opens on a
// line of the step, outside a fenced block, that ends with one of these shapes, and takes the next fenced block, but
// for the last two, which take none:
//   In `<path>`, replace:           then the text to find, a line "with:", then the replacement; the text occurs once
//   In `<path>`, replace every:     the same, for a text that occurs at least once; each occurrence is replaced
//   Create `<path>` with:           the whole new file, which must not exist
//   Replace the whole of `<path>` with:   the whole file, which must exist
//   Append to `<path>`:             the text to add to a file that exists
//   Move `<path>` to `<path>`:      the file moves as it is, a binary one too, and the second path names no file
//   Delete `<path>`:                the file, which must exist, is deleted
// A block's text is its lines between the fences, each less the opening fence's indentation. A file that holds CRLF
// line endings is matched and written with CRLF. The edits apply in order, in memory, each to the text the earlier ones
// left, and the files are written only when every edit succeeded, so a failed step changes nothing. A text to find that
// occurs no time fails with its first line the file doesn't hold and the longest run of its lines the file holds.
// Exit codes: 0 when every edit applied; 1 when one failed, a read failed or a line opens an edit before a fenced block
// in none of these shapes: it names a file in backticks after Create, Replace the whole of, Append to, Move or Delete,
// or after In when the name ends in an extension and no word comes right before the In, or when an edit's verb, such as
// change or add, comes right after the name or among the last four words before the colon at its end, unless the name
// ends in a slash, which names a folder; or it opens an edit with a verb in lower case, as "Then append to `a`:" does;
// or it opens an edit that names no file, as "In the same file, replace:" and "In the same paragraph, replace:" do;
// or it is a line "with:" that belongs to no edit, so the line before it opened one in words this script doesn't know;
// or it asks for a move or a delete in another form than the two above, as "Then delete `a` and `b`:" does;
// 2 for a missing or invalid step number or an option it doesn't take; 3 when the step holds no edit in these shapes.
import { lstatSync, mkdirSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { basename, dirname, isAbsolute, join, relative, resolve, sep } from 'node:path';
import { pathToFileURL } from 'node:url';

const usage = 'Usage: node .template/apply-plan-step.mjs <step number> [--plan <file>] [--root <folder>] [--check]';

const shapes = [
  { kind: 'replace-every', pattern: /In `([^`]+)`, replace every:\s*$/ },
  { kind: 'replace', pattern: /In `([^`]+)`, replace:\s*$/ },
  { kind: 'create', pattern: /Create `([^`]+)` with:\s*$/ },
  { kind: 'whole', pattern: /Replace the whole of `([^`]+)` with:\s*$/ },
  { kind: 'append', pattern: /Append to `([^`]+)`:\s*$/ },
  { kind: 'move', pattern: /\bMove `([^`]+)` to `([^`]+)`:\s*$/ },
  { kind: 'delete', pattern: /\bDelete `([^`]+)`:\s*$/ },
];

// A line that reads as an edit's opening ends with a colon; followed by a fenced block in none of the shapes, it fails
// the step instead of being skipped.
// Create, Replace the whole of, Append to, Move or Delete and a name in backticks name an edit themselves, as in
// "Create `c.txt`:".
// In or in and a name that ends in an extension open an edit whatever words follow, as in "In `b.txt`, put:".
// A word right before the In makes that line prose, as in "The text in `a.md` now reads:".
// In or in and a name that doesn't end in a slash open an edit after any word when an edit's verb comes right after the
// name or among the last four words before the colon, as in "In `Makefile`, after its first line, add:".
// Update counts only right after the name, since prose also writes it as a noun, as in "run the template update:".
// A name that ends in a slash is a folder, which prose names before a command, so "In `src/`, run:" is no edit.
const EDIT_LIKE =
  /(?<![\w`]\s+)\b[Ii]n `[^`]*\.[A-Za-z0-9]+`.*:\s*$|\b[Ii]n `[^`]*[^`/]`,? (?:(?:replace|change|edit|add|insert|remove|delete|append|rewrite|update|modify)\b.*|.*\b(?:replace|change|edit|add|insert|remove|delete|append|rewrite|modify)(?: [^\s:]+){0,3}):\s*$|\b(?:Create|Replace the whole of|Append to|Move|Delete) `[^`]+`.*:\s*$/;

// The shapes' verbs start with a capital, so one in lower case is an edit the script would skip: create, replace the
// whole of, append to, move or delete and a name in backticks, where the verb starts the line's text or comes right
// after a comma, a semicolon, a colon, a period or one of the words then, and, also, next, finally and now, as in
// "Then replace the whole of `a.md` with:". After any other word the line is prose, as in "Run this to create `a.md`:".
const EDIT_LOWER =
  /^\s*(?:- )?(?:Change: )?(?:.*(?:[,;:.]|\b(?:then|and|also|next|finally|now)) )?(?:create|replace the whole of|append to|move|delete) `[^`]+`.*:\s*$/i;

// Each edit names its own file, so a line that opens one without naming it fails the step too: In or in and "the same
// file", "this file" or "that file", unless a word comes right before the In, as in "The text in the same file now
// reads:", or a line that holds only an edit's verb, as in "Replace:" or "Then replace every:".
const EDIT_NO_FILE =
  /(?<![\w`]\s+)\bin (?:the same|this|that) file\b.*:\s*$|\bin (?:the same|this|that) file\b,? (?:(?:replace|change|edit|add|insert|remove|delete|append|rewrite|update|modify)\b.*|.*\b(?:replace|change|edit|add|insert|remove|delete|append|rewrite|modify)(?: [^\s:]+){0,3}):\s*$|^\s*(?:- )?(?:Change: )?(?:(?:Then|And|Also),? )?(?:replace|change|edit|add|insert|remove|delete|append|rewrite|modify)(?: every)?:\s*$/i;

// So does a line that opens an edit by a place in a file alone: a preposition of place, words that end in a part of a
// file, such as "the same paragraph", or it or them, then an edit's verb right after them or among the last four words
// before the colon, after a comma, as in "Then, in the same paragraph, replace:" and "Below it, add:". Any other word
// after that comma makes the line prose, as in "In the same step, the output must not change:", and so do the words
// "command line".
const EDIT_PLACE =
  /^\s*(?:- )?(?:Change: )?(?:(?:Then|And|Also|Next|Finally),? )?(?:in|at|on|after|before|under|below|above) (?:(?:the|this|that|its)\b[^:]*\b(?:block|bottom|bullet|comment|end|entry|file|function|heading|item|(?<!command )line|list|method|page|paragraph|part|row|section|sentence|start|step|table|text|top)s?\b(?:[^:]*,)?|it,|them,)(?: then| also)? (?:replace|change|edit|add|insert|remove|delete|append|rewrite|modify)(?: [^\s:]+){0,3}:\s*$/i;

// The line before a replacement. One outside every edit, before a fenced block, means that the text to find before it
// was read as prose, so it fails the step whatever words opened that edit.
const WITH = /^\s*(- )?with:\s*$/;

// A move or a delete takes no fenced block, so a line that asks for one in another form fails the step by itself. Only
// a line that ends with the verb and names in backticks is one, with the verb where the pattern for a lowercase verb
// takes it, so prose such as "Run this to delete `a`:" isn't.
const EDIT_NO_BLOCK =
  /^\s*(?:- )?(?:Change: )?(?:.*(?:[,;:.]|\b(?:then|and|also|next|finally|now)),? )?(?:move|delete) `[^`]+`(?:(?:,| and| to) `[^`]+`)*:\s*$/i;

// Whether the first line at or after start that isn't blank opens a fenced block.
function opensFence(lines, start) {
  let i = start;
  while (i < lines.length && lines[i].trim() === '') i += 1;
  return i < lines.length && fenceOpen(lines[i]) !== null;
}

// The fence a line opens, or null: three or more backticks or tildes after any indentation; a backtick fence's
// info text holds no backtick.
function fenceOpen(line) {
  const match = /^(\s*)(`{3,}|~{3,})(.*)$/.exec(line);
  if (!match || (match[2][0] === '`' && match[3].includes('`'))) return null;
  return { indent: match[1], character: match[2][0], length: match[2].length };
}

// A fence closes on a line of the same character, at least as many, with only white space after it.
function fenceCloses(line, fence) {
  const text = line.trim();
  return text.length >= fence.length && [...text].every((character) => character === fence.character);
}

// Reads the fenced block that opens at lines[start]: its text lines, each less the opening fence's indentation, the
// index of its closing line, and the first line that isn't blank and lacks that indentation.
function readFence(lines, start) {
  const fence = fenceOpen(lines[start]);
  const text = [];
  let badLine;
  for (let i = start + 1; i < lines.length; i++) {
    if (fenceCloses(lines[i], fence)) return { text, end: i, closed: true, badLine };
    if (lines[i].trim() === '') text.push('');
    else if (lines[i].startsWith(fence.indent)) text.push(lines[i].slice(fence.indent.length));
    else {
      badLine ??= i;
      text.push(lines[i]);
    }
  }
  return { text, end: lines.length, closed: false, badLine };
}

// The lines of step <number>, and the 1-based line number of the first, or null when the plan has no such step.
export function findStep(planLines, number) {
  let start = -1;
  let end = planLines.length;
  let fence = null;
  for (let i = 0; i < planLines.length; i++) {
    const line = planLines[i];
    if (fence) {
      if (fenceCloses(line, fence)) fence = null;
      continue;
    }
    fence = fenceOpen(line);
    if (fence) continue;
    if (start < 0) {
      const heading = /^### \[[ xX!?]\] (\d+)\. /.exec(line);
      if (heading && Number(heading[1]) === number) start = i + 1;
    } else if (/^#{1,3} /.test(line)) {
      end = i;
      break;
    }
  }
  return start < 0 ? null : { lines: planLines.slice(start, end), firstLine: start + 1 };
}

// The edits of a step, in order, as { kind, path, find, text, to }; throws an Error naming the step, the path and the
// line for an edit whose fenced blocks are not as the shape says.
export function parseEdits(stepLines, number, firstLine) {
  const lineNumber = (index) => firstLine + Math.min(index, stepLines.length - 1);
  const edits = [];
  let i = 0;
  while (i < stepLines.length) {
    if (fenceOpen(stepLines[i])) {
      i = readFence(stepLines, i).end + 1;
      continue;
    }
    const shape = shapes.find((candidate) => candidate.pattern.test(stepLines[i]));
    if (!shape) {
      if (EDIT_NO_BLOCK.test(stepLines[i]) || ([EDIT_LIKE, EDIT_LOWER, EDIT_NO_FILE, EDIT_PLACE].some((pattern) => pattern.test(stepLines[i])) && opensFence(stepLines, i + 1))) {
        throw new Error(`step ${number}: line ${lineNumber(i)} opens an edit in no shape the plan format gives: ${stepLines[i].trim()}`);
      }
      if (WITH.test(stepLines[i]) && opensFence(stepLines, i + 1)) {
        throw new Error(`step ${number}: line ${lineNumber(i)} gives a replacement for no edit: the line that opens it is in no shape the plan format gives`);
      }
      i += 1;
      continue;
    }
    const path = shape.pattern.exec(stepLines[i])[1];
    const bad = (reason) => new Error(`step ${number}: ${path}: ${reason}`);
    const skipBlank = (from) => {
      let j = from;
      while (j < stepLines.length && stepLines[j].trim() === '') j += 1;
      return j;
    };
    const block = (from, what) => {
      const j = skipBlank(from);
      if (j >= stepLines.length || !fenceOpen(stepLines[j])) throw bad(`line ${lineNumber(j)} is not the fenced block of ${what}`);
      const fence = readFence(stepLines, j);
      if (!fence.closed) throw bad(`the fenced block of ${what} at line ${lineNumber(j)} is not closed`);
      if (fence.badLine !== undefined) throw bad(`line ${lineNumber(fence.badLine)} is indented less than its fence`);
      return { ...fence, line: lineNumber(j) };
    };
    const checked = (fence, what) => {
      if (!fence.text.length || fence.text[0] === '' || fence.text.at(-1) === '') {
        throw bad(`edit ${edits.length + 1} of the step: the ${what}, the block at line ${fence.line}, is empty or begins or ends with a blank line, as a line of white space alone is: extend it to the next line of text`);
      }
      return fence.text.join('\n');
    };
    if (shape.kind === 'move' || shape.kind === 'delete') {
      if (opensFence(stepLines, i + 1)) throw bad(`line ${lineNumber(i)} opens a ${shape.kind}, which takes no fenced block`);
      edits.push({ kind: shape.kind, path, to: shape.pattern.exec(stepLines[i])[2] });
      i += 1;
    } else if (shape.kind === 'replace' || shape.kind === 'replace-every') {
      const first = block(i + 1, 'the text to find');
      const find = checked(first, 'text to find');
      const j = skipBlank(first.end + 1);
      if (j >= stepLines.length || !WITH.test(stepLines[j])) throw bad(`line ${lineNumber(j)} is not the line with:`);
      const second = block(j + 1, 'the replacement');
      edits.push({ kind: shape.kind, path, find, text: checked(second, 'replacement') });
      i = second.end + 1;
    } else {
      const only = block(i + 1, 'the text');
      edits.push({ kind: shape.kind, path, text: only.text.join('\n') });
      i = only.end + 1;
    }
  }
  return edits;
}

// Whether an absolute path lies under the root, and isn't the root itself.
function isUnder(root, absolute) {
  const inside = relative(root, absolute);
  return !(inside === '' || inside === '..' || inside.startsWith(`..${sep}`) || isAbsolute(inside));
}

// The real path of an absolute path: its nearest part that exists, with each symbolic link or junction in it resolved,
// then the parts after it, which don't exist yet and so pass through no link. A part that can't be read, or a link
// whose target is missing, throws, so a path that can't be resolved is refused.
function realPath(absolute) {
  const rest = [];
  let at = absolute;
  for (;;) {
    try {
      lstatSync(at);
      break;
    } catch (error) {
      if (error.code !== 'ENOENT' || dirname(at) === at) throw new Error(`the path can't be resolved: ${error.message}`);
    }
    rest.unshift(basename(at));
    at = dirname(at);
  }
  try {
    return join(realpathSync(at), ...rest);
  } catch (error) {
    throw new Error(`the path can't be resolved: ${error.message}`);
  }
}

// The absolute path of an edit's path. A path that is absolute, holds a .. segment or leads outside the root is
// refused, also when it leads there through a symbolic link or junction in the root, so an edit reads and writes only
// files under the root.
function resolveInside(root, path) {
  if (isAbsolute(path) || /^[A-Za-z]:/.test(path) || /^[\\/]/.test(path)) throw new Error('the path is absolute');
  if (path.split(/[\\/]/).includes('..')) throw new Error('the path holds a .. segment');
  const absolute = resolve(root, path);
  if (!isUnder(root, absolute)) throw new Error('the path resolves outside the root');
  if (!isUnder(realPath(root), realPath(absolute))) throw new Error('the path resolves outside the root through a link');
  return absolute;
}

function countOccurrences(text, find) {
  let count = 0;
  for (let at = text.indexOf(find); at >= 0; at = text.indexOf(find, at + find.length)) count += 1;
  return count;
}

// Says, for the message of an edit whose text to find occurs no time, where the match fails, line by line: the first
// line of find that the file's text doesn't hold, and the longest run of its lines the text holds one after another.
// The first line of find may be the end of a line of the file, and its last line the start of one.
function describeMiss(text, find) {
  const fileLines = text.split(/\r?\n/);
  const findLines = find.split('\n');
  const last = findLines.length - 1;
  const holds = (at, line) => {
    if (at > 0 && at < last) return line === findLines[at];
    if (at === 0 && at === last) return line.includes(findLines[at]);
    return at === 0 ? line.endsWith(findLines[at]) : line.startsWith(findLines[at]);
  };
  const missing = findLines.findIndex((wanted, at) => wanted !== '' && !fileLines.some((line) => holds(at, line)));
  let best = { length: 0 };
  // ending[at] is the length of the run that ends with line at of the text to find on the file's current line.
  let ending = [];
  for (let line = 0; line < fileLines.length; line++) {
    ending = findLines.map((_, at) => (holds(at, fileLines[line]) ? (at ? ending[at - 1] ?? 0 : 0) + 1 : 0));
    for (const [at, length] of ending.entries()) {
      const from = at - length + 1;
      if (length > best.length && findLines.slice(from, at + 1).some((wanted) => wanted !== '')) best = { length, from, line: line - length + 1 };
    }
  }
  if (!best.length) return 'the file holds none of its lines';
  if (best.length === findLines.length) return `the file holds its lines at line ${best.line + 1}, with other line endings between them`;
  const run = best.length === 1 ? `line ${best.from + 1}` : `lines ${best.from + 1} to ${best.from + best.length}`;
  const longest = `the longest run of its lines it holds is ${run}, at line ${best.line + 1} of the file`;
  if (missing < 0) return `the file holds each of its lines, but not one after another; ${longest}`;
  const line = findLines[missing];
  return `the file doesn't hold its line ${missing + 1}, "${line.length > 80 ? `${line.slice(0, 80)}...` : line}"; ${longest}`;
}

// Applies the edits in memory, in order; returns { files, lines } where files holds each changed file's record and
// lines the output line of each edit, which says what the edit would do when check is set. Throws an Error whose
// message is the failure line. A file record holds the file's own bytes and mode, so a moved file is written as it was
// until an edit changes its text; exists says whether the file is there after the edits, and onDisk whether it was
// before them.
export function applyEdits(edits, number, root, check = false) {
  const files = new Map();
  const load = (path) => {
    const absolute = resolveInside(root, path);
    let file = files.get(absolute);
    if (!file) {
      let bytes = null;
      let stat;
      try {
        stat = lstatSync(absolute);
        bytes = readFileSync(absolute);
      } catch (error) {
        if (error.code !== 'ENOENT') throw new Error(`the file can't be read: ${error.message}`);
      }
      const text = bytes?.toString('utf8') ?? '';
      const onDisk = bytes !== null;
      file = { absolute, exists: onDisk, onDisk, isLink: stat?.isSymbolicLink() ?? false, mode: stat && stat.mode & 0o777, bytes, text, crlf: text.includes('\r\n'), changed: false };
      files.set(absolute, file);
    }
    return file;
  };
  const lines = [];
  const report = (past, verb, rest) => lines.push(`step ${number}: ${check ? `would ${verb}` : past} ${rest}`);
  for (const edit of edits) {
    try {
      const file = load(edit.path);
      const eol = file.crlf ? '\r\n' : '\n';
      const withEol = (text) => (file.crlf ? text.replaceAll('\n', '\r\n') : text);
      if (edit.kind === 'create') {
        if (file.exists) throw new Error('the file exists');
        file.text = `${withEol(edit.text)}${eol}`;
        file.exists = true;
        file.bytes = null;
        report('created', 'create', edit.path);
      } else if (edit.kind === 'move' || edit.kind === 'delete') {
        if (!file.exists) throw new Error('the file does not exist');
        if (file.isLink) throw new Error(`the path is a link, which a ${edit.kind} doesn't take`);
        if (edit.kind === 'move') {
          let target;
          try { target = load(edit.to); } catch (error) { throw new Error(`${edit.to}: ${error.message}`); }
          if (target.exists) throw new Error(`the file ${edit.to} exists`);
          Object.assign(target, { exists: true, moved: true, mode: file.mode, bytes: file.bytes, text: file.text, crlf: file.crlf, changed: true });
          report('moved', 'move', `${edit.path} to ${edit.to}`);
        } else {
          report('deleted', 'delete', edit.path);
        }
        Object.assign(file, { exists: false, moved: false, bytes: null, text: '', crlf: false });
      } else {
        if (!file.exists) throw new Error('the file does not exist');
        if (edit.kind === 'whole') {
          file.text = `${withEol(edit.text)}${eol}`;
          report('replaced', 'replace', `the whole of ${edit.path}`);
        } else if (edit.kind === 'append') {
          const lead = file.text === '' || file.text.endsWith('\n') ? '' : eol;
          file.text = `${file.text}${lead}${withEol(edit.text)}${eol}`;
          report('appended', 'append', `to ${edit.path}`);
        } else {
          const find = withEol(edit.find);
          const replacement = withEol(edit.text);
          const count = countOccurrences(file.text, find);
          const every = edit.kind === 'replace-every';
          if (count < 1) throw new Error(`the text to find occurs 0 times, not ${every ? 'at least once' : 'once'}: ${describeMiss(file.text, edit.find)}`);
          if (!every) {
            if (count !== 1) throw new Error(`the text to find occurs ${count} times, not once`);
            const at = file.text.indexOf(find);
            file.text = file.text.slice(0, at) + replacement + file.text.slice(at + find.length);
            report('replaced', 'replace', `in ${edit.path}`);
          } else {
            file.text = file.text.split(find).join(replacement);
            report('replaced', 'replace', `${count} in ${edit.path}`);
          }
        }
        file.bytes = null;
      }
      file.changed = true;
    } catch (error) {
      throw new Error(`step ${number}: ${edit.path}: ${error.message}`);
    }
  }
  // The files to write come before those to delete, so a write that fails leaves a moved file where it was.
  const changed = [...files.values()].filter((file) => file.changed);
  return { files: [...changed.filter((file) => file.exists), ...changed.filter((file) => !file.exists)], lines };
}

function parseArguments(argv) {
  const options = { plan: 'PLAN.md', root: '.', check: false, step: undefined };
  for (let i = 0; i < argv.length; i++) {
    const argument = argv[i];
    if (argument === '--check') options.check = true;
    else if (argument === '--plan' || argument === '--root') {
      const value = argv[i + 1];
      if (value === undefined || value === '' || value.startsWith('--')) return null;
      options[argument.slice(2)] = value;
      i += 1;
    } else if (argument.startsWith('-') || options.step !== undefined) return null;
    else options.step = argument;
  }
  return /^\d+$/.test(options.step ?? '') ? options : null;
}

export function main(argv, cwd = process.cwd()) {
  const options = parseArguments(argv);
  if (!options) {
    console.error(usage);
    return 2;
  }
  const number = Number(options.step);
  let plan;
  try { plan = readFileSync(resolve(cwd, options.plan), 'utf8'); } catch (error) {
    console.error(`apply-plan-step: ${options.plan} can't be read: ${error.message}`);
    return 1;
  }
  if (plan.includes('\r')) {
    console.error(`${options.plan} holds a carriage return: a plan is LF-only.`);
    return 1;
  }
  const step = findStep(plan.split('\n'), number);
  if (!step) {
    console.error(`step ${number}: ${options.plan}: the plan has no such step`);
    return 1;
  }
  let result;
  try {
    const edits = parseEdits(step.lines, number, step.firstLine);
    if (!edits.length) {
      console.error(`step ${number}: the step holds no edit in the shapes the plan format gives`);
      return 3;
    }
    result = applyEdits(edits, number, resolve(cwd, options.root), options.check);
  } catch (error) {
    console.error(error.message);
    return 1;
  }
  if (!options.check) {
    for (const file of result.files) {
      try {
        if (file.exists) {
          mkdirSync(dirname(file.absolute), { recursive: true });
          // A file moved onto a path the step deleted takes its own mode, not the one the path had.
          if (file.moved) rmSync(file.absolute, { force: true });
          writeFileSync(file.absolute, file.bytes ?? file.text, file.onDisk && !file.moved ? {} : { mode: file.mode ?? 0o666 });
        } else if (file.onDisk) {
          rmSync(file.absolute);
        }
      } catch (error) {
        console.error(`step ${number}: ${file.absolute}: the file can't be ${file.exists ? 'written' : 'deleted'}: ${error.message}`);
        return 1;
      }
    }
  }
  for (const line of result.lines) console.log(line);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
