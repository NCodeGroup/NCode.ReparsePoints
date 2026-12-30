# 0955. A push run cancelled before it started stops nothing once a later run took its place

- **Status:** Accepted (amended by 0962)
- **Date:** 2026-12-27
- **Amends:** 0067 and 0918

## Context

[ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) stops the line for a run on the merge commit that
failed, and counts `cancelled` as failed. A workflow with a `concurrency` group and `cancel-in-progress: false`, such as
`tag-release.yml`, keeps one run waiting: when two merges land while an earlier run holds the group, GitHub cancels the
waiting run of the first merge and queues the second's in its place. The cancelled run has no jobs, and GitHub refuses
to re-run it. The check of the first merge commit then said `state=stopped`, and Stop the Line led to a revert of a
merge that broke nothing.

## Decision

1. **Such a run is superseded, not failed.** A run counts so when its event is `push`, its conclusion is `cancelled`, it
   has no job in any attempt, and a run of the same workflow with a higher `run_number`, itself not cancelled, is on a
   later commit of the default branch. This amends ADR-0067 decision 1: every other cancelled run still stops the line.
2. **The check names it on a line of its own.** `superseded=<url><TAB><path><TAB><later url>`, after the `failed=`
   lines, which adds a key to those of
   [ADR-0918](0918-the-default-branch-check-prints-its-state-and-one-line-per-finding.md) decision 2. It never changes
   the state.
3. **Nothing acts on it.** No run re-runs it, reverts a merge for it or posts a notice for it.
4. **A failed read leaves it failed.** When the run's jobs, the later commits or their runs can't be read, the run keeps
   its `failed=` line, and an `error=` line names the call.

## Options considered

- Say in Stop the Line's text that such a run stops nothing. Rejected: the check would still print `state=stopped`, and
  the watcher and every reader of the state would act on it.
- Count every cancelled run as superseded once a later run passed. Rejected: a run cancelled while it ran may have
  tested or published part of what it should.
- Give the workflow a queue that holds more than one run. Rejected: GitHub's concurrency groups keep one waiting run.
- Superseded only with no job and a later run that took its place (chosen).

## Consequences

- What the cancelled run would have done for its commit, the later run does for the later one. A workflow whose work
  belongs to one commit alone shouldn't share a concurrency group between commits.
- The check makes up to three more kinds of reads, and only for a cancelled run.

## References

- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [ADR-0918](0918-the-default-branch-check-prints-its-state-and-one-line-per-finding.md): the default-branch check
  prints its state and one line per finding.
- [NCodeGroup/project-template#1918](https://github.com/NCodeGroup/project-template/issues/1918)
