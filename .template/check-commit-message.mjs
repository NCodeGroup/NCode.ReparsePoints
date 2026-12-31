// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Checks the first line of a commit message against Conventional Commits 1.0.0, as the template's ADR-0978 sets it:
// type(scope)!: description. .githooks/commit-msg runs it with the path of the message file Git gives the hook.
// Git's own subjects and the subjects the template's workflow and scripts write and read pass as they are.
// Usage: node check-commit-message.mjs <message file>
// Exit 0 when the message passes, 1 when it is refused, 2 when the call is wrong or the file can't be read.
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export const types = ['build', 'chore', 'ci', 'docs', 'feat', 'fix', 'perf', 'refactor', 'revert', 'style', 'test'];
export const maxSubjectLength = 100;

const conventional = new RegExp(`^(${types.join('|')})(\\([a-z0-9][a-z0-9./-]*\\))?!?: \\S`);
const gitGenerated = /^(Merge |Revert "|fixup! |squash! |amend! )/;
const workflowWritten = /^(Plan: \S|Plan step \d+: \S|Re-plan step \d+(: \S|$)|Record decision: \S|Create project from project-template( \S|$)|Update from project-template \S|Adopt project-template \S|Reset template-owned files$)/;

// The first line Git keeps: it drops comment lines and blank lines before the subject.
export function subjectOf(message) {
  for (const line of message.split(/\r?\n/)) {
    if (line.startsWith('#') || !line.trim()) continue;
    return line.trimEnd();
  }
  return '';
}

export function checkMessage(message) {
  const subject = subjectOf(message);
  if (!subject || gitGenerated.test(subject) || workflowWritten.test(subject)) return { ok: true };
  if (subject.length > maxSubjectLength) {
    return { ok: false, reason: `the first line is ${subject.length} characters, over the limit of ${maxSubjectLength}` };
  }
  if (!conventional.test(subject)) {
    return { ok: false, reason: `"${subject}" doesn't start with type(scope): description` };
  }
  return { ok: true };
}

function main(argv) {
  if (argv.length !== 1) {
    console.error('Usage: node check-commit-message.mjs <message file>');
    return 2;
  }
  let message;
  try {
    message = readFileSync(argv[0], 'utf8');
  } catch (error) {
    console.error(`Can't read ${argv[0]}: ${error.message}`);
    return 2;
  }
  const result = checkMessage(message);
  if (result.ok) return 0;
  console.error(`Commit message refused: ${result.reason}.`);
  console.error(`The first line is type(scope): description, with type one of ${types.join(', ')}, and at most ${maxSubjectLength} characters`);
  console.error('(Conventional Commits 1.0.0, ADR-0978 in docs/decisions/project-template/). Example: fix(api): return 404 for a missing project');
  return 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
