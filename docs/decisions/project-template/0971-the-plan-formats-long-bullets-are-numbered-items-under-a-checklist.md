# 0971. The plan format's long bullets are numbered items under a checklist

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0907

## Context

[ADR-0907](0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md) decision 6
leaves the commands' long lines as they are. The plan format grew past it: four of its bullets hold 5,600 to 13,300
characters each and state up to thirty unrelated rules. A planner that writes a long plan met rules of the later parts,
such as the checks before handoff, late or not at all.

## Decision

1. The plan format, `workflow/templates/_plan-format.md`, opens with a checklist of what a planner checks at handoff:
   one line for each rule, with the opening words of the bullet that holds it and the number of its part.
2. A bullet there that states several rules is a bullet with numbered items, one item for each rule or each group of
   rules on one subject. No line of that file is longer than 4,000 characters, which `tests/Test-Workflow.ps1` checks.
3. Turning a bullet into items moves its text and changes no word. The step that does it proves that: with the item
   numbers taken out again, the file is the text it was.
4. A paragraph or an item still stays on one line, never wrapped at a width, and every other command's long lines stay
   as ADR-0907 decision 6 leaves them.

## Options considered

- Wrap the long lines at a width. Rejected: it changes no structure, and every edit of a rule would rewrap a paragraph.
- Only add the checklist. Rejected: the bullet it points to still buries the rule.
- Shorten the rules. Rejected: each came from a run that failed without it.
- A checklist, and long bullets as numbered items (chosen).

## Consequences

- A step that edits a rule finds it by its item, so its text to find is short.
- The checklist is a second place that names a rule, so a plan that moves a bullet or renames its opening words changes
  the checklist too.

## References

- [ADR-0907](0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md): a split
  skill's files keep within a read limit.
- [NCodeGroup/project-template#2039](https://github.com/NCodeGroup/project-template/issues/2039)
