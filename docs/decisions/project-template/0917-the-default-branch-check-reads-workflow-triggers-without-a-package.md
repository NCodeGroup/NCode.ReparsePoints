# 0917. The default-branch check reads workflow triggers without a package

- **Status:** Accepted
- **Date:** 2026-12-18

## Context

Stop the Line has an agent check the default branch's newest commit before it lands anything: a failed run stops the
line ([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)), and so does a workflow that watches the
commit and has had no run on it for two hours
([ADR-0080](0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md)). Whether a workflow watches a
commit depends on its `on:` triggers: a `push` trigger, its `branches`, `branches-ignore`, `tags` and `tags-ignore`
filters, and its `paths` and `paths-ignore` filters, matched as GitHub matches filter patterns. Each run of
`run-issues` or `run-epic` wrote that reading itself, and one such reader counted every workflow whose `on:` block
mentioned `push` as one that watches the commit, so pull-request-only workflows read as missing
([#872](https://github.com/NCodeGroup/project-template/issues/872)). Stop the Line moves that reading into one script
the template ships, `.template/check-default-branch.mjs`.

[ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) has a Node.js tool use Node's built-in modules
where they do the job, and pins a package it needs in a `package.json` with a committed lock file. Node.js has no YAML
reader among its built-in modules, and `.template/`, which every project gets, has no `package.json` and no lock file:
each of its `.mjs` tools uses built-in modules alone. A package there would be one more input every project pins and
keeps current ([ADR-0008](0008-external-inputs-are-pinned-and-kept-current.md)), and one more install before a command
can check the line.

A reader that judges wrongly is worse than none: a workflow it reads as skipping the commit is never expected to run,
so a dropped push event would pass unseen, the silent pass ADR-0080 exists to prevent.

## Decision

1. **The check reads workflow triggers with a reader of its own, with no package.** It reads only the part of a
   workflow file that decides whether its `push` trigger takes a push, and answers `takes`, `skips` or `unreadable`.
2. **It reads a small subset of YAML.** The file's lines may end in LF or CRLF, and a UTF-8 byte order mark at its
   start is ignored, as are blank lines and comments: a `#` at the start of a line, or after a space outside quotes,
   to the end of its line. The reader finds the top-level `on` key, written `on`, `"on"` or `'on'` at the start of a
   line, and reads its value in one of these forms:
   - one event on the key's line, such as `on: push`, or a flow list of events on that line, such as
     `on: [push, pull_request]`;
   - a block list of events on the lines below it, one `- <event>` on each line;
   - a block map of events on the lines below it, each event a key at one indentation. The value of each event other
     than `push` is skipped, whatever it holds, up to the next line at that indentation or less. The value of `push`
     is nothing, `{}` or `null`, or a block map of its filters, `branches`, `branches-ignore`, `tags`, `tags-ignore`,
     `paths` and `paths-ignore`, each a flow list on the filter's line or a block list below it, whose `- ` items sit
     at the filter's indentation or deeper.

   Each event and each pattern is a plain scalar, a single-quoted one, which writes a quote as `''`, or a
   double-quoted one.
3. **Anything else is `unreadable`, never `skips`.** Such as a file with no top-level `on` key or with two, a `push`
   key twice, another key under `push`, both `branches` and `branches-ignore`, both `paths` and `paths-ignore`, a
   filter that is one scalar or an empty list, an anchor, an alias, a tag, a block scalar, a flow map other than `{}`,
   a flow list that spans lines, a double-quoted scalar that holds a backslash, a tab in the indentation, or a pattern
   the matcher can't read. A workflow whose `on` value, in a form the reader reads, holds no `push` event `skips`.
4. **It matches patterns as GitHub's filter pattern cheat sheet says.** `*` matches any characters but `/`, `**` any
   characters, `?` zero or one and `+` one or more of the character or class right before it, `[...]` one character
   the brackets list, from `a-z`, `A-Z` and `0-9`, and `\` makes the next character literal. A `!` at the start of a
   pattern in `branches`, `tags` or `paths` excludes what it matches, and the last pattern that matches decides. A `?`
   or `+` at the start of a pattern or after `*`, a bracket that isn't closed or that lists any other character, a
   list of `!` patterns alone, and a `!` pattern in a `-ignore` filter are unreadable.
5. **It judges a push to the default branch as GitHub does.** A `push` trigger with `tags` or `tags-ignore` and no
   `branches` or `branches-ignore` takes no branch push. The branch filters judge the branch's name. The path filters
   judge the files that `git diff --no-renames --name-only` lists against the commit before the push, as ADR-0080
   decision 1 says: `paths` takes the push when one of them is included, `paths-ignore` when one of them matches none
   of its patterns, and neither takes a push that changed no file. A push of more than 1,000 commits passes every path
   filter, as GitHub then always runs the workflow, and a path filter is unreadable for a push that changed more than
   3,000 files, since GitHub then reads only the first 3,000, in an order the check can't see. A trigger with both
   branch and path filters takes a push only when both pass it.

## Options considered

- A YAML package, such as `yaml` from npm, pinned in a `package.json` with a lock file in `.template/`. Rejected: every
  project would pin it, keep it current and install it before each check, and a full YAML reader still leaves the
  filters and their patterns to the check.
- Ask GitHub which workflows a push should have started. Rejected: GitHub's REST API lists the runs that started, not
  the ones that should have.
- A reader of the `on:` subset with no package (chosen): it reads the forms the template's workflows and GitHub's
  examples use, and calls everything else unreadable, which holds the line instead of passing it.

## Consequences

- A workflow written outside the subset is reported as unreadable whenever the check needs its trigger, and holds the
  line, so a person rewrites its `on:` in a form the reader reads.
- Every workflow the template ships is written in the subset, and the check's tests read each one.
- The reader reads no commit message. A commit whose message holds a skip instruction, such as `[skip ci]`, starts no
  push workflow on GitHub, so each workflow that watches it goes without a run and stops the line, as a commit that
  nothing tested should.
- A change GitHub makes to how it reads triggers or filter patterns needs a change to the reader.

## References

- [ADR-0008](0008-external-inputs-are-pinned-and-kept-current.md): external inputs are pinned and kept current.
- [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md): tooling is written in Node.js, then Go,
  then PowerShell.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [ADR-0080](0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md): a push workflow that doesn't
  run on a merge commit stops the line.
- GitHub's [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax): its
  `on.push` filters, its filter pattern cheat sheet and its Git diff comparisons, read 2026-12-18.
- [#872](https://github.com/NCodeGroup/project-template/issues/872),
  [#1540](https://github.com/NCodeGroup/project-template/issues/1540)
