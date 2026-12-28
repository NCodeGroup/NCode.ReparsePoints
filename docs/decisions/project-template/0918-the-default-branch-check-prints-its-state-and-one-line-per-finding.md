# 0918. The default-branch check prints its state and one line per finding

- **Status:** Accepted (amended by 0955)
- **Date:** 2026-12-18

## Context

`.template/check-default-branch.mjs` checks a commit on the default branch for Stop the Line: its runs, classified as
[ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) and
[ADR-0069](0069-a-dependabot-update-job-doesnt-stop-the-line.md) say, and the workflows that watch it, which
[ADR-0080](0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md) defines and
[ADR-0917](0917-the-default-branch-check-reads-workflow-triggers-without-a-package.md) reads. The commands that call
it, `run-issues`, `run-epic` and the others that share Stop the Line, read what it prints to decide whether they may
recommend or land a merge, which runs to re-run, and what a notice names. The script and the commands' text ship
together, so both keep one contract: what the script prints, in what form, and what its exit code says.

## Decision

1. **It checks one commit.** `node .template/check-default-branch.mjs`, run in a clone, runs `git fetch origin` and
   checks the newest commit of the default branch on `origin`. Given one argument, a commit id of 40 hexadecimal
   digits, it checks that commit instead, such as a pull request's merge commit once it has merged. Any other argument
   is a usage error.
2. **It prints one line per fact on standard output.** Each line is `<key>=<value>` and ends in a line feed. A value of
   several fields separates them with one tab, written `<TAB>` below. A field that would hold a tab, a carriage return
   or a line feed, or that starts with `"`, is written as a JSON string. The first line is `state=runs`,
   `state=waits` or `state=stopped`, and the second is `commit=<id>`, the commit it checked, or `commit=-` when it
   couldn't learn it. The lines below follow in this order, the lines of each key sorted by their first field:
   - `failed=<url><TAB><path><TAB><attempt>`: each failed run that no later run superseded, with its `run_attempt`;
   - `running=<url><TAB><path><TAB><status>`: each run that hasn't completed, with its `status`;
   - `waiting=<path>`: each workflow that watches the commit and has no run on it yet;
   - `missing=<path>`: each workflow that watches the commit and has had no run on it for two hours;
   - `unreadable=<path><TAB><reason>`: each workflow with no run on the commit whose trigger ADR-0917's reader calls
     unreadable, with the reason it gives;
   - `dependabot=<url>`: each failed Dependabot update job, which never changes the state;
   - `error=<call><TAB><message>`: each call that failed, such as `git fetch origin`, with the first line of its error.

   `<url>` is a run's `html_url`, and `<path>` a workflow's file, such as `.github/workflows/ci.yml`. The runs Stop the
   Line leaves out, other than the Dependabot update jobs, get no line.
3. **The state says what the line does.** `stopped` when a call failed, a run failed, a workflow is missing, or an
   unreadable workflow still has no run two hours after the commit's committer date. Else `waits` when a run hasn't
   completed, a workflow is waiting, an unreadable workflow has no run within those two hours, or no run that counts is
   listed and those two hours haven't passed. Else `runs`. An unreadable workflow is treated as one that watches the
   commit: it holds the line as a waiting one does and stops it as a missing one does, so the reader's limits never
   pass a dropped push event and never stop the line while a run is only slow to start.
4. **A failed call answers nothing.** When a call fails, `git fetch` included, the script prints `state=stopped` and
   an `error=` line that names it, and prints none of the lines that call would have given, never an empty list in
   their place.
5. **Its exit code repeats the state.** It exits 0 for `runs`, 20 for `waits` and 21 for `stopped`, codes Node.js
   itself never exits with. A usage error exits 2, prints its usage on standard error and prints no `state=` line.
   Standard error carries only diagnostics: the commands read standard output.

## Options considered

- One JSON document. Rejected: a person and the commands read the answer in a session's output, where a line per fact
  reads at a glance and a test matches it, and a JSON string still carries the rare field the line form can't.
- The state in the exit code alone. Rejected: an exit code the script didn't choose, such as the 1 Node.js gives a
  crash, would read as a state. The `state=` line has to agree with the exit code.
- An unreadable workflow stops the line at once. Rejected: right after a merge no run has started yet, so every
  unreadable workflow would stop the line, post the notice that the branch is broken and turn off other pull
  requests' auto-merge, until its run appeared a minute later.
- A `state=` line, one line per finding, and an exit code that repeats the state (chosen).

## Consequences

- The commands read `state=` first, then the lines they need, and re-run, name and notify from them, as Stop the Line
  says.
- A finding the commands need and the script doesn't print is a change to this record and to the script together.
- A workflow the reader can't read holds the line until it has a run on the commit, and stops it two hours after the
  commit without one, the same as a workflow that watches the commit.

## References

- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [ADR-0069](0069-a-dependabot-update-job-doesnt-stop-the-line.md): a Dependabot update job doesn't stop the line.
- [ADR-0080](0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md): a push workflow that doesn't
  run on a merge commit stops the line.
- [ADR-0917](0917-the-default-branch-check-reads-workflow-triggers-without-a-package.md): the default-branch check
  reads workflow triggers without a package.
- [#872](https://github.com/NCodeGroup/project-template/issues/872),
  [#1540](https://github.com/NCodeGroup/project-template/issues/1540)
