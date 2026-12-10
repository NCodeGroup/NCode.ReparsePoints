# 0900. The template's every-project records continue from 0900

- **Status:** Accepted
- **Date:** 2026-12-08
- **Amends:** 0012

## Context

[ADR-0012](0012-the-templates-records-are-numbered-below-1000-a-projects-from-1000.md) numbers the template's
decision records below 1000 and a project's from 1000, so an ADR number names one record across both folders. It gives
the template's records for every project 0001–0099, and the records of a stack or an option 0100–0999.
[ADR-0099](0099-epic-workers-reach-their-storys-repositories-and-person-only-work-stays-off-the-epic.md) takes 0099,
the last number of the first range, so the template's next record for every project, such as one that amends a rule of
its workflow commands, has no number.

Records, issues, commits, changelog entries and the template's own commands cite a record by its number, so a number,
once a record takes it, stays. The stacks' and options' records sit near the start of a hundred each: .NET's,
ASP.NET Core's and the libraries' from 0100, Node.js's from 0200. Numbers from 1000 are a project's own.

## Decision

1. **Every project's records continue from 0900.** The template's records for every project take 0001–0099 and
   0900–0999: the next one takes the lowest free number from 0900. A stack's or an option's record takes a number in
   0100–0899. A project's own records still take numbers from 1000.
2. **The index and its check take both ranges.** The template's index lists the records numbered 0900–0999 in its
   Every Project table, after those numbered 0001–0099, from their row files in `decision-index/every-project/`. The
   project template's `tests/Test-DecisionIndex.ps1` fails an Every Project row, or a row file in that folder,
   numbered outside those two ranges, and a row file of another table numbered in either of them.
3. **The next range is decided before it is needed.** Once 0999 is taken, a record that amends this one names the
   range the template's next record for every project takes, before that record is written.

This amends ADR-0012 decision 1, which gave every project 0001–0099 alone and a stack or an option 0100–0999.

## Options considered

- Renumber a stack's records to free a range next to 0099. Rejected: records, issues, commits and the commands cite
  them by number, and a project's own files that cite a renumbered record would name another one.
- Number the template's next record for every project from 1000. Rejected: numbers from 1000 are a project's own, and
  a template record there would bring back the ambiguity ADR-0012 removed.
- The next free hundred, 0300–0399. Rejected: each stack so far starts its records at a hundred of its own, so the
  every-project records would sit between two stacks' ranges, and the next stack would skip a hundred.
- The last hundred below 1000, 0900–0999 (chosen): no stack or option has a record there, the stacks' and options'
  records grow up from 0100 and stay apart from it, and four digits still name one record across both folders.

## Consequences

- A template record numbered 0001–0099 or 0900–0999 is listed in the index's Every Project table, and one numbered
  0100–0899 in the table of its stack or option, which a project has only when it uses that stack or option.
- A record numbered 0900–0999 ships to every project unless `copier.yml` excludes it for an answer, as one numbered
  0001–0099 does.
- A stack or an option has 0100–0899 for its records.
- A change to these ranges supersedes or amends this record.

## References

- `docs/decisions/project-template/README.md`, and `decision-index/` and `tests/Test-DecisionIndex.ps1` in the project
  template's repository
- [ADR-0012](0012-the-templates-records-are-numbered-below-1000-a-projects-from-1000.md): the template's records are
  numbered below 1000, a project's from 1000.
- [ADR-0099](0099-epic-workers-reach-their-storys-repositories-and-person-only-work-stays-off-the-epic.md): epic
  workers reach their story's repositories, and person-only work stays off the epic.
