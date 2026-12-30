# 0966. A withdrawn plan snapshot claims nothing

- **Status:** Accepted
- **Date:** 2026-12-29
- **Amends:** 0964

## Context

[ADR-0964](0964-a-plan-snapshot-claims-its-record-number-its-release-and-its-files.md) counts a plan
snapshot on an open issue as a claim until the issue closes or a newer one replaces it. When a pull request for another
issue makes the plan's change, neither happens, and the snapshot stops every planning command.

## Decision

1. A session that gives up a plan it posted marks its snapshot: the comment's second line that isn't blank starts with
   `Withdrawn:` and names what replaced the plan.
2. A withdrawn snapshot claims no record number, release or file, and puts no story in progress. A planning command
   plans its issue again once no open pull request and no worktree's plan names the issue.
3. The marker counts only in a comment of the project's own people, as ADR-0964 decision 3 says of the snapshot.

## Options considered

- Free text, or deleting the comment. Rejected: no command can read the first, and the second loses the history.
- One marker line (chosen).

## Consequences

- A session that ends without marking its snapshot leaves the claim standing, as before.

## References

- [NCodeGroup/project-template#2010](https://github.com/NCodeGroup/project-template/issues/2010)
