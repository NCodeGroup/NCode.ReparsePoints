# 0914. An issue that waits on an event no issue tracks opens with a `Waits on` callout

- **Status:** Accepted
- **Date:** 2026-12-18
- **Amends:** 0049

## Context

[ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md) records a wait as a "blocked
by" link to the issue of the work it waits for. Some work waits on what no GitHub issue tracks: a standards body
publishing an RFC, a runtime shipping a stable release, or an event in the project that no issue stands for yet, such as
another feature's first use. Runs filed such issues with a label and a callout of their own, which no command read, and
a run that judged issues by their links alone took them up as ready.

## Decision

1. An issue whose work can't start until something happens that no GitHub issue tracks opens, after the Repositories
   callout when it has one, with the callout `> [!IMPORTANT]`, then a line `> **Waits on <what>: don't start this
   yet.**`, then one line for each condition that ends the wait, saying where to check it. Its title says it waits,
   such as `… (waits on <what>)`.
2. Such an issue isn't ready to plan while a condition holds, with or without a "blocked by" link, and neither is one
   whose own text, with no callout, makes its work wait on an event that hasn't happened, in this project or another:
   `/triage-issues` judges it as waiting until that event, `/plan-issue` stops on it as not ready, and a run leaves it
   out, naming its reason.
3. When the event is work an issue could track, such as a feature of this project, that issue is filed and linked as
   ADR-0049 says, in place of the callout.
4. No label records the wait: the callout is text every command reads already, and a label would have to be made in
   each repository before a command could set it.

## Options considered

- A label, such as `blocked-external`, beside the callout. Rejected: no command reads labels for readiness, and each
  repository would need the label made first.
- An issue for each outside event, linked as a blocker. Rejected: no work in the repository closes it, so it stays open
  as a placeholder.
- The callout alone, read with the issue's own text (chosen). Every command that judges readiness reads the body
  already.

## Consequences

- A run no longer takes up an issue whose own text says it waits, whether or not a link records the wait.
- A person removes the callout once each condition holds, and the issue is ready again.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): work is planned as epics,
  stories and plan steps on a kanban flow.
- [ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md): an issue that waits on
  other work is filed blocked by that work's issue.
