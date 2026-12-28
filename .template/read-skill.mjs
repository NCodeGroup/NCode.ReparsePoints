// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Gives a Copilot skill's or a Claude Code command's text as it stood before it was split into parts (the template's
// ADR-0906 and ADR-0953), so a check of the project's own that compares a skill or a command with its prompt reads the
// whole text: the entry without the note and the list of parts that open its body, with each line that names a part
// replaced by that part's text. A skill is its folder, whose entry is SKILL.md and whose parts are
// references/<name>.md; a command is its file, commands/<command>.md, whose parts are
// command-parts/<command>/<name>.md beside the commands folder. An entry with no folder of parts is given as it is.
// Usage: node .template/read-skill.mjs <skill folder or command file> [--output <file>]
// It writes the text to <file> as UTF-8 without a byte order mark, or to standard output. It exits 0 when it writes the
// text, 1 with the reason on standard error when the text doesn't keep the rules of a split or a read or the
// write fails, and 2 for a missing argument or an option it doesn't take.
import { existsSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, dirname, extname, join } from 'node:path';
import { pathToFileURL } from 'node:url';

const escape = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const commandFolder = /`((?:~\/)?\.claude\/command-parts\/[^`/]+\/)`/;
const pointer = (folder, name, partCase) => `The text of this section is in \`${folder}${name}.md\`: read that part ${partCase}.`;

// The note that opens an entry whose parts are in $folder, as the project template's installer writes it.
function noteFor(folder) {
  let where = ' of the checkout this file came from';
  if (folder === 'references/') where = ' beside this file';
  else if (folder.startsWith('~')) where = '';
  return `This command is in parts. Read this file whole first, then each part the list below names, whole, from the \`${folder}\` folder${where}, when its case applies and before you act on that case:`;
}

// The text of the skill whose folder, or of the command whose file, $path is, as it stood before its split.
// Throws an Error that says which rule the entry breaks.
export function readSkill(path) {
  const isCommand = extname(path) === '.md';
  const entry = isCommand ? path : `${path}/SKILL.md`;
  const text = readFileSync(entry, 'utf8');
  const references = isCommand ? join(dirname(dirname(path)), 'command-parts', basename(path, '.md')) : join(path, 'references');
  if (!existsSync(references)) return text;
  const lines = text.split('\n');
  const close = lines.indexOf('---', 1);
  const folder = isCommand ? (commandFolder.exec(lines[close + 1] ?? '')?.[1] ?? '') : 'references/';
  if (lines[0] !== '---' || close < 1 || lines[close + 1] !== noteFor(folder) || lines[close + 2] !== '') {
    throw new Error(`${entry} doesn't open with the note on its parts.`);
  }
  const pointers = new Map();
  let i = close + 3;
  const listItem = new RegExp(`^- \`${escape(folder)}([a-z0-9]+(?:-[a-z0-9]+)*)\\.md\`: (.+)$`);
  for (let item; i < lines.length && (item = listItem.exec(lines[i])); i++) pointers.set(pointer(folder, item[1], item[2]), item[1]);
  if (pointers.size === 0 || i >= lines.length || lines[i] !== '') {
    throw new Error(`${entry} lists no part, or no blank line follows its list.`);
  }
  const listed = new Set([...pointers.values()].map((name) => `${name}.md`));
  const unlisted = readdirSync(references).filter((name) => !listed.has(name));
  if (unlisted.length) throw new Error(`${references} holds ${unlisted.join(', ')}, which the list of parts doesn't name.`);
  const seen = new Map();
  const joined = lines.slice(0, close + 1);
  for (const line of lines.slice(i + 1)) {
    if (!pointers.has(line)) { joined.push(line); continue; }
    const name = pointers.get(line);
    seen.set(name, (seen.get(name) ?? 0) + 1);
    const file = join(references, `${name}.md`);
    if (!existsSync(file)) throw new Error(`${entry} lists ${name}, which has no file in ${basename(references)}.`);
    joined.push(readFileSync(file, 'utf8').replace(/\n+$/, ''));
  }
  const unseen = [...new Set(pointers.values())].filter((name) => seen.get(name) !== 1);
  if (unseen.length) {
    throw new Error(`${entry} doesn't name each of these parts exactly once where its text stood: ${unseen.join(', ')}.`);
  }
  return joined.join('\n');
}

export function main(argv) {
  let path;
  let output;
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--output' && output === undefined && i + 1 < argv.length) output = argv[++i];
    else if (!argv[i].startsWith('--') && path === undefined) path = argv[i];
    else path = null;
    if (path === null) break;
  }
  if (!path) {
    console.error('Usage: node .template/read-skill.mjs <skill folder or command file> [--output <file>]');
    return 2;
  }
  try {
    const text = readSkill(path);
    if (output === undefined) process.stdout.write(text);
    else writeFileSync(output, text, 'utf8');
  } catch (error) {
    console.error(`read-skill: ${error.message}`);
    return 1;
  }
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
