# 0936. An issue that names some of the records it amends is ready when the others only repeat the rule

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0042

## Context

Decision 5 of [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md) makes a story ready
once every decision it needs is recorded. The Definition of Ready the commands read adds that an issue which states its
amendment to a named record needs no other decision. Neither says what holds when the change also contradicts a record
the issue doesn't name, so triage runs judged such issues each their own way.

Issues are often written without a search of every record, so a missing name alone shouldn't stop work. But a record can
also give a reason of its own for the rule, and a reason nobody weighed must not be overruled by accident.

## Decision

1. **The record left out decides.** This adds to the end of ADR-0042 decision 5: "An issue that names only some of the
   records its change contradicts is ready when each record it leaves out states the same rule and no reason of its own:
   its plan's record amends those too. It needs a decision when one it leaves out rejects the change, or gives a reason
   of its own that the issue doesn't answer."
2. **A reason of its own is one the record argues.** Its Decision, or its Options considered, says why the rule holds. A
   bare statement of the rule, or a link to the record that made it, is none.
3. **Triage names what the issue leaves out.** `/triage-issues` lists in an issue's notes each record its change
   contradicts and it doesn't name, so the planner starts from that list. The planner reads the records again, and stops
   for a decision when it finds one with a reason of its own.

## Options considered

- Leave the case unsaid. Rejected: two runs give one issue two verdicts.
- Such an issue is always ready. Rejected: a planner would settle an open question alone, which the Definition of Ready
  exists to prevent.
- Such an issue always needs a decision. Rejected: several records often repeat one rule in passing, and each mention
  would stop work.
- Judge by whether the record left out has a reason of its own (chosen).

## Consequences

- A small issue isn't held back by a record that only mentions the rule it changes.
- Two runs can still differ on what counts as a reason of its own; decision 2 keeps the test to what a record says.
- An issue can turn out to need a decision only once its plan reads the records, when triage missed one.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): Work is planned as epics,
  stories and plan steps, on a Kanban flow
- `workflow/templates/_definition-of-ready.md` and `workflow/templates/triage-issues.md` in the project template's
  repository
- [NCodeGroup/project-template#1685](https://github.com/NCodeGroup/project-template/issues/1685)
