# 0968. The watcher wakes a run for a failed or the last check

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0947

## Context

Decision 5 of [ADR-0947](0947-coordinators-stay-thin-stages-run-in-fresh-contexts-and-code-does-the-mechanics-and-the-waiting.md)
has a script wait on a pull request and wake the run when a check fails or finishes. A pull request can have dozens of
check runs, so each one that passes starts a model turn in which nothing needs doing.

## Decision

1. `.template/watch-pull-requests.mjs` raises its `check` event at once for a check run on the head that concluded
   `failure`, `timed_out`, `startup_failure` or `action_required`, and for any other that completed only once no check
   run on the head is pending.
2. The rest of ADR-0947 decision 5 stands.

## Options considered

- Wake for every check run that completes. Rejected: it spends the model turns the script is there to save.
- Wake only once every check run has completed. Rejected: a fix would wait for the slowest one.
- Wake for a failure at once and for the rest together (chosen).

## Consequences

- A cancelled check run wakes the run with the last one, since a newer push often cancels it.

## References

- [NCodeGroup/project-template#2030](https://github.com/NCodeGroup/project-template/issues/2030)
