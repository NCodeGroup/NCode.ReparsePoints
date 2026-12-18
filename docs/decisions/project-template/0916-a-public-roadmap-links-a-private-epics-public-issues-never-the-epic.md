# 0916. A public roadmap links a private epic's public issues, never the epic

- **Status:** Accepted
- **Date:** 2026-12-18
- **Amends:** 0057

## Context

[ADR-0057](0057-planning-is-private-and-execution-is-public.md) decision 8 makes each product repository's
`ROADMAP.md` its public statement of direction, which links its epics and never copies their stories, priorities or
timing. Where a project's `planning` line names a private repository, its epics that span repositories live there, so a
roadmap's link to one leads its public readers to a page that doesn't exist for them, and ADR-0057 decision 6 lets a
public text name such an epic only through the sub-issue link GitHub shows on the story. A planning run that wrote a
roadmap had to settle alone what to link.

## Decision

1. A public document, such as `ROADMAP.md`, links an epic only when the epic is public.
2. For an epic in a private repository, such as the planning repository, it links the public issues that carry the
   direction, such as the epic's stories in the product's repository, and never quotes or sums up the epic, its
   priorities or its timing, or copies its list of stories. This replaces "it links its epics" in ADR-0057 decision 8
   for such an epic; the rest of that decision stands.

## Options considered

- Link the private epic. Rejected: its public readers get a page that doesn't exist for them.
- Name the epic in words without a link. Rejected: ADR-0057 decision 6 lets a public text name a private epic only
  through the sub-issue link.
- Link the public issues that carry the direction (chosen).

## Consequences

- A roadmap of a project whose epics are private lists public issues, each a story of an epic it doesn't name.
- The Backlog rules of the template's instructions say the same for every public document.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): work is planned as epics,
  stories and plan steps on a kanban flow.
- [ADR-0057](0057-planning-is-private-and-execution-is-public.md): planning is private and execution is public.
