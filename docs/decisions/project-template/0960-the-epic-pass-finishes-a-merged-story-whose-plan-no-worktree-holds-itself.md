# 0960. The epic pass finishes a merged story whose plan no worktree holds itself

- **Status:** Accepted
- **Date:** 2026-12-28
- **Amends:** 0078

## Context

[ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md) decision 3 has a pass in a Claude
Code cloud session hand its actions to workers, child sessions, one for each story as
[ADR-0098](0098-runs-watch-their-pull-requests-fix-what-blocks-them-and-run-independent-work-side-by-side.md) amends
it. A worker acts only once the maintainer sends a message in its session, as
[ADR-0079](0079-a-run-epic-worker-acts-once-a-person-confirms-the-run-in-its-session.md) records.

The action that finishes a merged story can have nothing to build. When no worktree holds the story's plan, there is no
follow-up to file and no plan to retire: what is left is to read the runs of its merge commit and to record them. A
worker for that read waits for a confirmation of its own, so an epic whose stories had all merged asked for one message
in each story's session before it could close.

## Decision

1. **The pass takes such a finish itself.** In a cloud session, a pass takes the `finish` action of a story that has no
   worker when no worktree of the story's repository's clone holds the story's plan, starting no worker: it confirms
   the merge commit and sets the story's `green` or `stopped`, as a pass without child sessions does.
2. **A story whose plan is there goes to a worker.** Its finish files follow-ups and runs `/ship-plan` and
   `/finish-plan`. The finish of a story that has a worker goes to that worker, which the maintainer confirmed before
   and whose own clone can hold the plan.
3. **A failed listing answers nothing.** When the pass can't list the clone's worktrees, or read a `PLAN.md` in one, the
   action goes to a worker.

## Options considered

- One worker that finishes every merged story. Rejected: it still waits for a confirmation, for a read the pass makes
  for the line check already.
- Confirm a worker from the pass. Rejected: ADR-0079 keeps a worker's authority with the maintainer's own message.
- The pass takes the finish when no plan is there (chosen).

## Consequences

- An epic whose stories have all merged and whose plans are retired closes in one pass, with no message from the
  maintainer.
- A plan that an earlier session's clone held is gone with that clone, whoever takes the finish: its follow-ups stay
  readable in the plan's snapshot on the story.

## References

- [ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md): the epic runner is a bounded
  reconcile pass over state on GitHub.
- [NCodeGroup/project-template#1947](https://github.com/NCodeGroup/project-template/issues/1947)
