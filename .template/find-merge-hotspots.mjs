// Copyright (c) 2026 Marcin Polewski
// SPDX-License-Identifier: MIT

// Lists the files the merges into the default branch change most, and the files that merges of the default branch
// into another branch conflicted in, so a high-churn file can take the paved path the template's ADR-0904 gives it.
// Usage: node .template/find-merge-hotspots.mjs [--merges <n>] [--branch <ref>]
// It reads the clone's history with git, 2.36 or later for --remerge-diff. It exits 1 when a git command fails, with
// that command's error and no table, and 2 for an argument it doesn't take.
import { execFileSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';

function git(args, cwd) {
  try {
    return execFileSync('git', args, { cwd, encoding: 'utf8', maxBuffer: 1 << 30, stdio: ['ignore', 'pipe', 'pipe'] });
  } catch (error) {
    throw Object.assign(new Error(`git ${args.join(' ')} failed: ${String(error.stderr || error.message).trim()}`), { status: error.status });
  }
}

const lines = (text) => text.split('\n').filter(Boolean);

// The files a remerge diff shows with conflict markers: each file whose diff removes a line that starts with <<<<<<<.
export function conflictedFiles(remergeDiff) {
  const files = new Set();
  let current = null;
  for (const line of remergeDiff.split('\n')) {
    const header = /^diff --git a\/(.+) b\//.exec(line);
    if (header) current = header[1];
    else if (current && line.startsWith('-<<<<<<<')) files.add(current);
  }
  return [...files];
}

// One row per file, { file, changed, conflicted }: the files with conflicts first, then by changes, then by path.
export function rankHotspots(changed, conflicted) {
  const files = [...new Set([...changed.keys(), ...conflicted.keys()])];
  const rows = files.map((file) => ({ file, changed: changed.get(file) ?? 0, conflicted: conflicted.get(file) ?? 0 }));
  return rows.sort((a, b) => b.conflicted - a.conflicted || b.changed - a.changed || (a.file < b.file ? -1 : a.file > b.file ? 1 : 0));
}

export function findHotspots({ merges = 100, branch, cwd = process.cwd() } = {}) {
  const version = /git version (\d+)\.(\d+)/.exec(git(['version'], cwd));
  if (!version || Number(version[1]) * 1000 + Number(version[2]) < 2036) throw new Error('git 2.36 or later is needed, for --remerge-diff');
  let ref = branch;
  if (!ref) {
    // With --verify --quiet, git exits 1, saying nothing, only when origin/HEAD doesn't exist: the branch checked out
    // stands in for the default branch then. Any other failure, such as a folder that isn't a repository, stops it.
    try { ref = git(['rev-parse', '--verify', '--quiet', '--abbrev-ref', 'origin/HEAD'], cwd).trim(); } catch (error) {
      if (error.status !== 1) throw error;
      ref = 'HEAD';
    }
  }
  const firstParents = new Set(lines(git(['rev-list', '--first-parent', ref, '--'], cwd)));
  const changed = new Map();
  const conflicted = new Map();
  const count = (map, file) => map.set(file, (map.get(file) ?? 0) + 1);
  let syncs = 0;
  let withConflicts = 0;
  const read = lines(git(['rev-list', '--first-parent', '--merges', '-n', String(merges), ref, '--'], cwd));
  for (const merge of read) {
    for (const file of lines(git(['diff', '--name-only', `${merge}^1`, merge, '--'], cwd))) count(changed, file);
    for (const sync of lines(git(['rev-list', '--merges', `${merge}^1..${merge}^2`, '--'], cwd))) {
      if (!firstParents.has(git(['rev-parse', `${sync}^2`], cwd).trim())) continue;
      syncs += 1;
      const files = conflictedFiles(git(['show', '--remerge-diff', '--format=', sync, '--'], cwd));
      if (files.length) withConflicts += 1;
      for (const file of files) count(conflicted, file);
    }
  }
  return { ref, merges: read.length, syncs, withConflicts, rows: rankHotspots(changed, conflicted) };
}

export function main(argv, cwd = process.cwd()) {
  const options = { cwd };
  for (let i = 0; i < argv.length; i += 2) {
    const [name, value = ''] = [argv[i], argv[i + 1]];
    if (name === '--merges' && /^[1-9]\d{0,5}$/.test(value)) options.merges = Number(value);
    else if (name === '--branch' && /^[A-Za-z0-9._/][A-Za-z0-9._/-]*$/.test(value)) options.branch = value;
    else {
      console.error('Usage: node .template/find-merge-hotspots.mjs [--merges <n>] [--branch <ref>]');
      return 2;
    }
  }
  let result;
  try { result = findHotspots(options); } catch (error) {
    console.error(`find-merge-hotspots: ${error.message}`);
    return 1;
  }
  console.log(`${result.merges} merges into ${result.ref} read; ${result.syncs} merges of it into a branch, ${result.withConflicts} with conflicts.`);
  console.log('');
  console.log('| File | Merges that changed it | Merges of the default branch that conflicted in it |');
  console.log('| --- | ---: | ---: |');
  for (const row of result.rows) console.log(`| \`${row.file}\` | ${row.changed} | ${row.conflicted} |`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
