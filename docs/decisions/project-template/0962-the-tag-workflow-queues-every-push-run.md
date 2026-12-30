# 0962. The tag workflow queues every push run

- **Status:** Accepted
- **Date:** 2026-12-28
- **Amends:** 0955

## Context

`tag-release.yml` runs once per merge, one run at a time, and each run tags the commit its own merge made. A concurrency
group keeps one run going and one waiting, so when three releases merge within seconds, the run of the second replaces
the one that waits. That merge's version is then never tagged.
[ADR-0955](0955-a-push-run-cancelled-before-it-started-stops-nothing-once-a-later-run-took-its-place.md) made such a run
stop nothing, and rejected a longer queue because GitHub had none. GitHub now has one: `queue: max` lets up to 100 runs
of a group wait, in the order they started to wait. It can't stand beside `cancel-in-progress: true` ([workflow
syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax), read 2026-12-28).

## Decision

1. **The tag workflow queues.** `tag-release.yml`, and the template repository's own `release.yml`, set `queue: max`
   beside `cancel-in-progress: false`. This amends the third option ADR-0955 rejected.
2. **ADR-0955's rule stays.** A run cancelled before it started, as beyond 100 waiting runs or in a project that hasn't
   taken this change, still stops nothing once a later run took its place.
3. **Only this workflow changes.** A workflow whose newest run does the work of every run it replaces, such as CI on a
   pull request, keeps the default queue of one.

## Options considered

- Have a later run find and tag each older merge whose release is missing. Rejected: it needs the history and every
  merged pull request at each run, to repair what a queue prevents.
- A group for each commit. Rejected: two runs would then tag at once, and each reads the newest tag to choose its
  version.
- `queue: max` (chosen).

## Consequences

- Ten releases that merge together take ten runs one after the other, and the last one waits for them all.
- GitHub promises no strict order. A later merge's run that goes first tags a version that holds the earlier merge,
  which [ADR-0963](0963-a-release-a-later-release-contains-is-done.md) then counts as released.

## References

- [ADR-0955](0955-a-push-run-cancelled-before-it-started-stops-nothing-once-a-later-run-took-its-place.md): a push run
  cancelled before it started stops nothing once a later run took its place.
- [NCodeGroup/project-template#1964](https://github.com/NCodeGroup/project-template/issues/1964)
