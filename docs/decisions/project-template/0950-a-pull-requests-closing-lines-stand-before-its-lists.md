# 0950. A pull request's closing lines stand before its lists

- **Status:** Accepted
- **Date:** 2026-12-27
- **Amends:** 0007

## Context

[ADR-0007](0007-pending-work-is-tracked-as-issues.md) decision 3 has `/ship-plan` end a pull request's description with
one `Closes` line per issue. The description also lists the issues the plan leaves open, each protected path it changes
and, for a template update, each template version it takes. The list of protected paths names every generated copy, so
it can hold hundreds of lines and has no limit below 60,000 characters. A reader that takes in only the start of a long
description, as a review bot can, then misses the closing lines or reads one cut short as another issue's number.

## Decision

1. **Closing lines come before the lists.** This changes the second sentence of ADR-0007 decision 3 to: "The planning
   command posts the plan to each issue once, and `/ship-plan` writes one `Closes <reference>` line per issue into the
   pull request description, right after its summary and before every list, so the merge closes them."
2. The lines that hold for the merge stand together there, in this order: `Hold:`, right before `Release:` or the first
   closing line as [ADR-0943](0943-a-plan-can-hold-its-pull-request-for-a-persons-check.md) decision 2 says, `Release:`,
   `Closes`, `Partly completes` and `Refs`. The other lines follow, and each list has a blank line before and after it.
3. Every command that writes a whole description keeps this order, and one that adds a closing line to a description
   adds it after the last one of its kind or, when there is none, where this order puts the first. `/ship-plan`, when it
   writes an open pull request's description for another reason, moves such lines it finds below a list; a command that
   only adds or corrects a line leaves the others where they are.

## Options considered

- Keep the closing lines last and cap the lists. Rejected: the person who merges reads each protected path there, and a
  cap low enough for every reader would hide most of them.
- Put the lists in a comment of their own. Rejected: the description is what a review reads beside the diff.
- Put the closing lines first (chosen).

## Consequences

- The summary is followed by what the merge does, and a long list costs a reader nothing it needs.
- GitHub and the release workflow find the lines wherever they stand, so a description in the old order still works.

## References

- [ADR-0007](0007-pending-work-is-tracked-as-issues.md): pending work is tracked as issues.
- [ADR-0943](0943-a-plan-can-hold-its-pull-request-for-a-persons-check.md): a plan can hold its pull request for a
  person's check.
- [NCodeGroup/project-template#1866](https://github.com/NCodeGroup/project-template/issues/1866)
