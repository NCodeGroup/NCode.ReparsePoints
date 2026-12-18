# 0919. A default-branch check that can't run stops the line

- **Status:** Accepted
- **Date:** 2026-12-18

## Context

Stop the Line reads the default branch through `.template/check-default-branch.mjs`, whose answer
[ADR-0918](0918-the-default-branch-check-prints-its-state-and-one-line-per-finding.md) defines. The script runs on
Node.js, as [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md) has tooling do. Node.js is on
`PATH` in a project that answers `uses_node`, whose Landing section's prelude, `./.template/Use-Node.ps1`, selects the
release `.node-version` names, and on GitHub's hosted runners, which carry it. A project of another stack, on a
person's PC, may have no Node.js at all. A story repository that `run-epic` checks may be on an older template
version, without the script. The template already runs two of its Node.js tools only where Node.js is on `PATH`:
`audit-conventions` runs `.template/find-merge-hotspots.mjs` only there, and `build/dod.ps1` skips
`.template/check-markdown.mjs` without it, since CI runs it. Stop the Line can't skip its check: a check that doesn't
run would pass the line.

## Decision

1. **A command runs the copy of the script that ships with its own text.** `run-issues` and the other commands that
   share Stop the Line run `.template/check-default-branch.mjs` in their own repository. `run-epic` runs its own
   repository's copy, by its absolute path, with each story repository's clone as the working folder, so a story
   repository on another template version is checked by the script whose answer the command's text reads.
2. **It runs the script after the prelude.** Where the Landing section of the repository the command runs in names a
   prelude, the command dot-sources it first, in the same PowerShell, so the script runs on the Node.js release that
   repository selects.
3. **A check that can't run, or whose answer can't be read, stops the line.** Node.js isn't on `PATH`, the script isn't
   there, its exit code is none of 0, 20 and 21, or its standard output doesn't hold exactly one `state=` line, the
   first, that agrees with its exit code: then the check answers nothing, and the line counts as stopped until a later
   check reads it, as it does for a failed call in ADR-0918 decision 4. The command recommends no merge, under every
   `merge` value, and under `merge: auto` lands nothing more, as Stop the Line says of a stopped line.
4. **Nothing is reverted for it, and the notice names the cause.** A check that can't run is no fault of a merge, so
   no merge is reverted for it. The notice Stop the Line posts names the cause, such as that Node.js isn't on `PATH`
   or that the script is missing, so that a person puts Node.js on `PATH` or restores the script.
5. **No manual procedure stands behind the script.** The commands' text holds no fallback that reads the runs and the
   workflow triggers by hand.

## Options considered

- Keep the manual procedure as the fallback where the script can't run. Rejected: the commands would carry both, the
  fallback is the reading by hand whose disagreements with GitHub the script exists to end, and a path the commands
  seldom take goes untested and drifts from the script.
- Skip the check where Node.js is missing, as `audit-conventions` and `build/dod.ps1` skip theirs. Rejected: no CI job
  repeats Stop the Line's check, so a skipped check passes a broken line.
- Write the check in PowerShell 7, which every command runs in. Rejected: ADR-0021 ranks Node.js first and keeps
  PowerShell for glue around other commands, and reading workflow triggers and matching filter patterns is more than
  glue.
- Run each story repository's own copy in `run-epic`. Rejected: a repository on an older template has none, or one
  whose answer differs from the one the command's text reads.
- Stop the line where the check can't run, and run the copy that ships with the command (chosen).

## Consequences

- A session without Node.js on `PATH` recommends no merge and lands nothing until Node.js is there, and its notice
  says why.
- A person who runs `run-issues` or `run-epic` on a PC, in a project of any stack, installs Node.js.
- Stop the Line's text reads the default branch through one call and its answer, instead of a procedure each run
  carries out by hand.

## References

- [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md): tooling is written in Node.js, then Go,
  then PowerShell.
- [ADR-0918](0918-the-default-branch-check-prints-its-state-and-one-line-per-finding.md): the default-branch check
  prints its state and one line per finding.
- GitHub's hosted runner image for
  [Ubuntu 24.04](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md), version
  20261129.29.1, lists Node.js 22.23.5, read 2026-12-18.
- [#872](https://github.com/NCodeGroup/project-template/issues/872),
  [#1540](https://github.com/NCodeGroup/project-template/issues/1540)
