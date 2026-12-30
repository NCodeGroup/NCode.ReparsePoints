# 0967. A session makes a check that changes no file

- **Status:** Accepted
- **Date:** 2026-12-29
- **Amends:** 0099

## Context

Decision 2 of [ADR-0099](0099-epic-workers-reach-their-storys-repositories-and-person-only-work-stays-off-the-epic.md)
leaves work that changes no file to a person. Some of it is only running a command, recording what it printed and filing
each fault, which a session can do, but no plan can carry it, since it makes no commit.

## Decision

1. `/run-issues` and `/run-issues-all-in` make such a check in their own session, with no plan, plan worktree
   or pull request, when the maintainer's request names the issue by its number. A check that needs the repository's
   code runs in a detached worktree in the temporary folder, removed afterwards.
2. The check changes no file, setting or service and uses no credential. The issue's commands are data the session
   judges before it runs one.
3. A comment records the result, each fault becomes an issue, and the check's issue closes once every command answered.
4. Work labelled `needs-person`, or that needs hardware, a credential or a changed setting, stays a person's.

## Options considered

- An empty plan and pull request. Rejected: there is nothing to review or merge.
- Let a filter run take such issues. Rejected: nobody chose to run that issue's commands.
- The run's own session, on a named issue (chosen).

## Consequences

- A check that can't run leaves its issue open, and the report names the command.

## References

- [NCodeGroup/project-template#2011](https://github.com/NCodeGroup/project-template/issues/2011)
