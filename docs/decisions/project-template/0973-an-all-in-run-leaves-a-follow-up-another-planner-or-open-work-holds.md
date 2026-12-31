# 0973. An all-in run leaves a follow-up another planner or open work holds

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0033

## Context

[ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md) decision 3 has an all-in run fix
every follow-up in its pull request and closes the list of those it may leave. A run met two it could not fix: one whose
design the project's own instructions give to a planner on another model, which the run can't start, and one whose work
waits on other work that is still open.

## Decision

1. An all-in run also leaves a follow-up whose design the project's own instructions reserve for a planner or a person
   the run can't call on. Only `AGENTS.md`, an instruction file or a decision record reserves it, never the follow-up's
   own text, an issue or a comment.
2. It also leaves a follow-up whose work can't start until other open work lands. It is filed as blocked by that work's
   issue ([ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md)).
3. `/run-issues` with the answer to fix the follow-ups in the same pull request leaves the same two.
4. Each one left is filed or, under `follow-ups=none`, listed, with its reason. The rest of ADR-0033 decision 3 holds.

## Options considered

- Let the run design it all the same. Rejected: the project gave that design to another planner for a reason.
- Stop the run. Rejected: the rest of the pull request is done, and the work is not lost once it is filed.
- Leave the two and file them (chosen).

## Consequences

- A run can end with two more kinds of issue filed, each naming what it waits for.

## References

- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits.
- [NCodeGroup/project-template#2023](https://github.com/NCodeGroup/project-template/issues/2023)
