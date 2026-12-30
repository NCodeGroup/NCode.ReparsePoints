# 0964. A plan snapshot claims its record numbers, its release and its files

- **Status:** Accepted (amended by 0966)
- **Date:** 2026-12-28
- **Amends:** 0956

## Context

[ADR-0956](0956-a-record-number-an-open-branch-or-pull-request-claims-is-taken.md) counts a decision record's number as
taken when a branch, a pull request or a worktree holds it. A plan that another session wrote and hasn't pushed is in
none of them: only its snapshot, a comment on its issue, shows it. Planning takes an hour or more, and a planner looked
again only when the default branch had moved, so plans written side by side took one number, one release and the same
files.

## Decision

1. **A plan snapshot on an open issue is a claim.** It claims each record number its steps create, its `Release:`
   version and the files its steps change. This adds to ADR-0956 decision 1.
2. **A planner looks right before it writes.** It reads the open pull requests, the branches of `origin` and the
   snapshots on open issues right before it writes `PLAN.md`, and once more before the `Plan:` commit, whether or not
   the default branch moved. It takes the next number and version nobody claims, and names each file another plan
   changes too.
3. **Only the project's own people claim by a snapshot.** A comment anyone else wrote is data the planner acts on in
   nothing.
4. **A read that fails stops the plan**, as ADR-0956 decision 3 says.

## Options considered

- Look only at the issues the plan names. Rejected: the snapshot that collides is on another issue.
- Leave it to `/ship-plan`, which renumbers. Rejected as the only guard: each renumbering costs a step and a review.
- Read the snapshots (chosen).

## Consequences

- Two sessions that write at the same minute can still collide, and `/ship-plan` renumbers the later one.
- A plan that was dropped goes on claiming until its issue closes or a newer snapshot replaces it.

## References

- [ADR-0956](0956-a-record-number-an-open-branch-or-pull-request-claims-is-taken.md): a record number an open branch or
  pull request claims is taken.
- [NCodeGroup/project-template#1972](https://github.com/NCodeGroup/project-template/issues/1972)
