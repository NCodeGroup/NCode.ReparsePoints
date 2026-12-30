// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Checks the project's Markdown: every relative link in a Markdown file Git tracks or would add points to a file that
// exists, and a link with a # anchor into a Markdown file to one of its headings, as GitHub makes the anchor. A list
// item whose only text is a link to a decision record, such as "- [ADR-0042](path)", is a problem too: it names the
// record's title as well, unless an indented line right below it goes on with its text, such as a description of the
// record. Fenced code, inline code and links with a scheme, such as https: or mailto:, are skipped.
// The "Markdown checks" job of .github/workflows/ci.yml runs it, and the merge gate requires that job (the template's
// ADR-0064). It runs on the runner's own Node.js, in any project's stack, with built-ins only.
// Usage: node .template/check-markdown.mjs [<file>...]
// With no file it checks every *.md file `git ls-files --cached --others --exclude-standard` lists outside a vendor/
// folder, whose copies of other repositories' files keep their source's links, as .template/Test-FileHeaders.ps1
// skips them. A file named on the command line is checked as given.
// A documentation site's *.mdx pages aren't read: their links are the site's own routes and components, so the build of
// the site, which .github/workflows/docs.yml runs where the project has one, is their link check.
// An entry file, changelog.d/<name>.md, has its links written for the changelog at the root, so a relative path in it
// resolves against the repository root, not its own folder (the template's ADR-0081).

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const HEADING = /^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$/;
// A fence opens and closes at any indentation, so a fenced block indented under a list item, as CommonMark reads one
// there, is skipped too.
const FENCE = /^\s*(`{3,}|~{3,})(.*)$/;
const INLINE_CODE = /`[^`]*`/g;
const VENDORED = /(^|\/)vendor\//i;
const ENTRY_FILE = /(^|\/)changelog\.d\/(?!README\.md$)[^/]+\.md$/i;
// A list item whose only text is a link whose text is a decision record's number, with an optional period.
const BARE_CITATION = /^\s*(?:[-*+]|[0-9]+[.)])\s+\[ADR-[0-9]{4}\]\([^)\s]+\)\.?\s*$/;
// A line that opens a list item or a fenced block, which never goes on with the text of the item above it.
const ITEM_OR_FENCE = /^\s*(?:[-*+]|[0-9]+[.)])\s|^\s*(?:`{3,}|~{3,})/;

// Whether the line after a list item's first line goes on with the item's own text: it isn't blank, is indented past
// the item's marker and opens neither a list item of its own nor a fenced block.
function continuesItem(item, next) {
  if (next === undefined || next.trim() === '') return false;
  const indent = (line) => line.length - line.trimStart().length;
  return indent(next) > indent(item) && !ITEM_OR_FENCE.test(next);
}

// Returns a function that takes a text's lines in order and returns true for each line that opens, is inside or closes
// a fenced code block. A block closes only on a bare run of its opening character at least as long, and an unclosed
// block runs to the end.
function fenceTracker() {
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

/**
 * Returns { line, level, text, slug } (line is 1-based) for each heading in the Markdown text, skipping fenced code
 * blocks. The slug is GitHub's anchor: links reduced to their text, lowercase, punctuation removed, whitespace as "-",
 * and a repeated slug gets "-1", "-2", ... appended.
 */
export function headings(text) {
  const result = [];
  const seen = new Map();
  const inFence = fenceTracker();
  text.split(/\r?\n/).forEach((line, index) => {
    if (inFence(line)) return;
    const match = HEADING.exec(line);
    if (!match) return;
    const title = match[2];
    const base = title
      .replace(/!?\[([^\]]*)\]\([^)]*\)/g, '$1')
      .toLowerCase()
      .replace(/[^\p{L}\p{N}\s_-]/gu, '')
      .replace(/\s/g, '-');
    const count = seen.get(base) ?? 0;
    seen.set(base, count + 1);
    result.push({ line: index + 1, level: match[1].length, text: title, slug: count === 0 ? base : `${base}-${count}` });
  });
  return result;
}

// Decodes a link path's percent escapes, or returns the path as written when an escape is malformed, such as "100%.md".
function decodePath(path) {
  try {
    return decodeURIComponent(path);
  } catch (error) {
    if (error instanceof URIError) return path;
    throw error;
  }
}

/**
 * Returns a problem string for each relative link in the files whose file or heading does not exist, as
 * "<file>:<line>: link to a missing file: <target>" or "<file>:<line>: link to a missing heading: <target>".
 * Fenced code blocks and inline code are skipped.
 */
export function checkLinks(files) {
  const problems = [];
  const slugs = new Map();
  const slugsOf = (path) => {
    if (!slugs.has(path)) slugs.set(path, new Set(headings(readFileSync(path, 'utf8')).map((heading) => heading.slug)));
    return slugs.get(path);
  };
  for (const file of files) {
    const inFence = fenceTracker();
    const folder = ENTRY_FILE.test(file.replace(/\\/g, '/')) ? process.cwd() : dirname(file);
    const lines = readFileSync(file, 'utf8').split(/\r?\n/);
    lines.forEach((raw, index) => {
      if (inFence(raw)) return;
      const where = `${file}:${index + 1}`;
      if (BARE_CITATION.test(raw) && !continuesItem(raw, lines[index + 1])) {
        problems.push(
          `${where}: a list item that only links a decision record names its title too, such as - [ADR-0042](<path>): <title>`,
        );
      }
      for (const [, target] of raw.replace(INLINE_CODE, '').matchAll(/\]\(([^)\s]+)\)/g)) {
        if (/^[a-z][a-z0-9+.-]*:/i.test(target)) continue;
        // A link starting with // is a scheme-relative URL, not a file.
        if (target.startsWith('//')) continue;
        const hash = target.indexOf('#');
        const path = hash < 0 ? target : target.slice(0, hash);
        const anchor = hash < 0 ? '' : target.slice(hash + 1);
        // On GitHub a link starting with / is relative to the repository root, which is the current directory here.
        const resolved =
          path === ''
            ? resolve(file)
            : path.startsWith('/')
              ? resolve(process.cwd(), decodePath(path).slice(1))
              : resolve(folder, decodePath(path));
        if (!existsSync(resolved)) problems.push(`${where}: link to a missing file: ${target}`);
        // GitHub lowercases a link's fragment when it resolves it, so "#TOP" finds "## Top".
        else if (anchor !== '' && resolved.endsWith('.md') && !slugsOf(resolved).has(decodePath(anchor).toLowerCase())) {
          problems.push(`${where}: link to a missing heading: ${target}`);
        }
      }
    });
  }
  return problems;
}

// The Markdown files Git tracks or would add, leaving out ignored ones, tracked files deleted in the working tree and
// those under a vendor/ folder.
export function markdownFiles() {
  const output = execFileSync('git', ['ls-files', '-z', '--cached', '--others', '--exclude-standard', '--', '*.md'], {
    encoding: 'utf8',
  });
  const names = output.split('\0').filter((name) => name !== '' && !VENDORED.test(name));
  return [...new Set(names)].filter((name) => existsSync(name));
}

/**
 * Checks argv's files, or the Markdown files Git lists, and returns the exit code: 0 for no problem, 1 for a broken
 * link, 2 when git fails.
 */
export function main(argv, log = console.log) {
  let files = argv;
  if (files.length === 0) {
    try {
      files = markdownFiles();
    } catch (error) {
      log(`check-markdown: couldn't list the Markdown files with git ls-files: ${error.message}`);
      return 2;
    }
  }
  const problems = checkLinks(files);
  if (problems.length === 0) {
    log(`Markdown checks: ${files.length} files, every relative link resolves`);
    return 0;
  }
  for (const problem of problems) log(problem);
  log(`Markdown checks: ${problems.length} broken links in ${files.length} files`);
  return 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
