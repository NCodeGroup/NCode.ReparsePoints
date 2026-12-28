# 0949. A record a plan renames keeps its number

- **Status:** Accepted
- **Date:** 2026-12-27
- **Amends:** 0081

## Context

[ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md) decision 6 has
`.template/Get-PlanState.ps1` print `decision-renumber`, each decision record the plan adds whose number a record on the
default branch already has, and `/ship-plan` add a step that renumbers it. A project can rewrite a record in place when
its decision changes, and a rewrite can give the record a new title, so the plan deletes the file under its old name
and adds it under the new one with the same number. The default branch still holds the old name until the plan lands,
so the rule names a record that collides with nothing, and renumbering it breaks every citation of it.

## Decision

1. **A renamed record keeps its number.** This changes ADR-0081 decision 6's sentence on `decision-renumber` to:
   "`.template/Get-PlanState.ps1` prints `decision-renumber`: each decision record the plan adds whose number a record
   on the default branch already has, with the lowest number neither side uses. A record of the default branch that the
   plan's branch has deleted since it left that branch doesn't count."
2. The comparison is of paths: the merge base holds the file at that path, and the branch's head doesn't. A record that
   another plan adds under the same number has another path, so it still counts, and the renamed record is then named.

## Options considered

- Git's rename detection between the merge base and the head. Rejected: a rewrite can leave less of the text than the
  similarity Git asks for, and the rename then reads as a deletion and an addition.
- Leave out every added record whose number the branch deletes a file for. Rejected: a second record that another plan
  merged under that number would go unnoticed.
- Leave out the default branch's own copy of a record the branch deleted (chosen).

## Consequences

- A plan that renames a record lands without a renumber step, and citations of its number hold.
- When the default branch also edits the record the plan renames, the merge conflicts, which `conflicts` names.

## References

- [ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md): a plan's changelog
  entries are a file of its own, and its merge settles its version.
- `.template/Get-PlanState.ps1`
- [NCodeGroup/project-template#1863](https://github.com/NCodeGroup/project-template/issues/1863)
