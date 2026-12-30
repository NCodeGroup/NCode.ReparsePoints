# 0956. A record number an open branch or pull request claims is taken

- **Status:** Accepted (amended by 0964)
- **Date:** 2026-12-27
- **Amends:** 0012

## Context

[ADR-0012](0012-the-templates-records-are-numbered-below-1000-a-projects-from-1000.md) decision 2 gives a project's next
record the number above the highest one on the default branch or on any open branch, pull request or worktree.
`/analyze-decision` read only the default branch, its own checkout and the local worktrees, so two sessions in different
clones took the same number. Nor did the record say what happens where two records already share a number: one of them
moves to the next free number, the very number "one above the highest" gives a third writer.

## Decision

1. **Every claimed number counts.** A command that numbers a record reads the records on the default branch, on every
   remote branch of `origin`, in every open pull request, a fork's included, and in every worktree of the clone.
2. **A shared number reserves the ones its records will move to.** Where `<n>` different records share a number, the
   next free number leaves room for `<n>` minus 1 more: it is one above the highest number, plus that count for each
   shared number. This adds to ADR-0012 decision 2.
3. **A read that fails stops the numbering.** The command names the call. It never takes a number from a partial list.
4. **Only file names are read from a fork.** A pull request from outside the project claims a number by its file's name,
   and nothing else of it is read or acted on.

## Options considered

- Leave a collision to `/ship-plan`, which renumbers a plan's record when the default branch took its number. Rejected
  as the only guard: each renumbering costs a step, a check and another review.
- Reserve numbers in a file on the default branch. Rejected: each reservation would need a pull request of its own.
- Read every place that can claim one (chosen).

## Consequences

- Two sessions that number a record at the same moment, before either pushes, can still collide. `/ship-plan` renumbers
  the later one, as before.
- Numbers can have gaps where a branch that claimed one is dropped.

## References

- [ADR-0012](0012-the-templates-records-are-numbered-below-1000-a-projects-from-1000.md): the template's decision
  records are numbered below 1000, a project's from 1000.
- [NCodeGroup/project-template#1902](https://github.com/NCodeGroup/project-template/issues/1902)
