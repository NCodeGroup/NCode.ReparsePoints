// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Applies the edits of one step of a PLAN.md to a folder, as an executor reads them, so every planner and executor
// applies a step's text the same way.
// Usage: node .template/apply-plan-step.mjs <step number> [--plan <file>] [--root <folder>] [--check]
// --plan is the plan, PLAN.md by default; --root is the folder the edits' paths are relative to, the current folder by
// default; --check does everything but write the files.
// The plan is read as UTF-8 and must be LF-only. The step is the text from its heading, a line
// "### [<marker>] <number>. <title>", to the next heading of one to three # outside a fenced block. An edit opens on a
// line of the step, outside a fenced block, that ends with one of these shapes, and takes the next fenced block:
//   In `<path>`, replace:           then the text to find, a line "with:", then the replacement; the text occurs once
//   In `<path>`, replace every:     the same, for a text that occurs at least once; each occurrence is replaced
//   Create `<path>` with:           the whole new file, which must not exist
//   Replace the whole of `<path>` with:   the whole file, which must exist
//   Append to `<path>`:             the text to add to a file that exists
// A block's text is its lines between the fences, each less the opening fence's indentation. A file that holds CRLF
// line endings is matched and written with CRLF. The edits apply in order, in memory, each to the text the earlier ones
// left, and the files are written only when every edit succeeded, so a failed step changes nothing.
// Exit codes: 0 when every edit applied; 1 when one failed, a read failed or a line opens an edit before a fenced block
// in none of these shapes: it names a file in backticks after Create, Replace the whole of or Append to, or after In
// when the name ends in an extension and no word comes right before the In, or when an edit's verb, such as change or
// add, comes right after the name or among the last four words before the colon at its end, unless the name ends in
// a slash, which names a folder; 2 for a missing or invalid step number or an option it doesn't take; 3 when the step
// holds no edit in these shapes.
import { lstatSync, mkdirSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { basename, dirname, isAbsolute, join, relative, resolve, sep } from 'node:path';
import { pathToFileURL } from 'node:url';

const usage = 'Usage: node .template/apply-plan-step.mjs <step number> [--plan <file>] [--root <folder>] [--check]';

const shapes = [
  { kind: 'replace-every', pattern: /In `([^`]+)`, replace every:\s*$/ },
  { kind: 'replace', pattern: /In `([^`]+)`, replace:\s*$/ },
  { kind: 'create', pattern: /Create `([^`]+)` with:\s*$/ },
  { kind: 'whole', pattern: /Replace the whole of `([^`]+)` with:\s*$/ },
  { kind: 'append', pattern: /Append to `([^`]+)`:\s*$/ },
];

// A line that reads as an edit's opening ends with a colon; followed by a fenced block in none of the shapes, it fails
// the step instead of being skipped.
// Create, Replace the whole of or Append to and a name in backticks name an edit themselves, as in "Create `c.txt`:".
// In or in and a name that ends in an extension open an edit whatever words follow, as in "In `b.txt`, put:".
// A word right before the In makes that line prose, as in "The text in `a.md` now reads:".
// In or in and a name that doesn't end in a slash open an edit after any word when an edit's verb comes right after the
// name or among the last four words before the colon, as in "In `Makefile`, after its first line, add:".
// Update counts only right after the name, since prose also writes it as a noun, as in "run the template update:".
// A name that ends in a slash is a folder, which prose names before a command, so "In `src/`, run:" is no edit.
const EDIT_LIKE =
  /(?<![\w`]\s+)\b[Ii]n `[^`]*\.[A-Za-z0-9]+`.*:\s*$|\b[Ii]n `[^`]*[^`/]`,? (?:(?:replace|change|edit|add|insert|remove|delete|append|rewrite|update|modify)\b.*|.*\b(?:replace|change|edit|add|insert|remove|delete|append|rewrite|modify)(?: [^\s:]+){0,3}):\s*$|\b(?:Create|Replace the whole of|Append to) `[^`]+`.*:\s*$/;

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

// The edits of a step, in order, as { kind, path, find, text }; throws an Error naming the step, the path and the line
// for an edit whose fenced blocks are not as the shape says.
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
      if (EDIT_LIKE.test(stepLines[i]) && opensFence(stepLines, i + 1)) {
        throw new Error(`step ${number}: line ${lineNumber(i)} opens an edit in no shape the plan format gives: ${stepLines[i].trim()}`);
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
      return fence;
    };
    const checked = (fence, what) => {
      if (!fence.text.length || fence.text[0] === '' || fence.text.at(-1) === '') {
        throw bad(`the ${what} is empty or begins or ends with a blank line`);
      }
      return fence.text.join('\n');
    };
    if (shape.kind === 'replace' || shape.kind === 'replace-every') {
      const first = block(i + 1, 'the text to find');
      const find = checked(first, 'text to find');
      const j = skipBlank(first.end + 1);
      if (j >= stepLines.length || !/^\s*(- )?with:\s*$/.test(stepLines[j])) throw bad(`line ${lineNumber(j)} is not the line with:`);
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

// Applies the edits in memory, in order; returns { files, lines } where files holds each changed file's new text and
// lines the output line of each edit. Throws an Error whose message is the failure line.
export function applyEdits(edits, number, root) {
  const files = new Map();
  const load = (path) => {
    const absolute = resolveInside(root, path);
    let file = files.get(absolute);
    if (!file) {
      let text = null;
      try { text = readFileSync(absolute, 'utf8'); } catch (error) {
        if (error.code !== 'ENOENT') throw new Error(`the file can't be read: ${error.message}`);
      }
      file = { absolute, exists: text !== null, text: text ?? '', crlf: text?.includes('\r\n') ?? false, changed: false };
      files.set(absolute, file);
    }
    return file;
  };
  const lines = [];
  for (const edit of edits) {
    try {
      const file = load(edit.path);
      const eol = file.crlf ? '\r\n' : '\n';
      const withEol = (text) => (file.crlf ? text.replaceAll('\n', '\r\n') : text);
      if (edit.kind === 'create') {
        if (file.exists) throw new Error('the file exists');
        file.text = `${withEol(edit.text)}${eol}`;
        file.exists = true;
        lines.push(`step ${number}: created ${edit.path}`);
      } else {
        if (!file.exists) throw new Error('the file does not exist');
        if (edit.kind === 'whole') {
          file.text = `${withEol(edit.text)}${eol}`;
          lines.push(`step ${number}: replaced the whole of ${edit.path}`);
        } else if (edit.kind === 'append') {
          const lead = file.text === '' || file.text.endsWith('\n') ? '' : eol;
          file.text = `${file.text}${lead}${withEol(edit.text)}${eol}`;
          lines.push(`step ${number}: appended to ${edit.path}`);
        } else {
          const find = withEol(edit.find);
          const replacement = withEol(edit.text);
          const count = countOccurrences(file.text, find);
          if (edit.kind === 'replace') {
            if (count !== 1) throw new Error(`the text to find occurs ${count} times, not once`);
            const at = file.text.indexOf(find);
            file.text = file.text.slice(0, at) + replacement + file.text.slice(at + find.length);
            lines.push(`step ${number}: replaced in ${edit.path}`);
          } else {
            if (count < 1) throw new Error('the text to find occurs 0 times, not at least once');
            file.text = file.text.split(find).join(replacement);
            lines.push(`step ${number}: replaced ${count} in ${edit.path}`);
          }
        }
      }
      file.changed = true;
    } catch (error) {
      throw new Error(`step ${number}: ${edit.path}: ${error.message}`);
    }
  }
  return { files: [...files.values()].filter((file) => file.changed), lines };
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
    result = applyEdits(edits, number, resolve(cwd, options.root));
  } catch (error) {
    console.error(error.message);
    return 1;
  }
  if (!options.check) {
    for (const file of result.files) {
      try {
        mkdirSync(dirname(file.absolute), { recursive: true });
        writeFileSync(file.absolute, file.text);
      } catch (error) {
        console.error(`step ${number}: ${file.absolute}: the file can't be written: ${error.message}`);
        return 1;
      }
    }
  }
  for (const line of result.lines) console.log(line);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
