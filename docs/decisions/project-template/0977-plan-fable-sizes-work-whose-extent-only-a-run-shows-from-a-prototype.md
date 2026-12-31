# 0977. /plan-fable sizes work whose extent only a run shows from a prototype

- **Status:** Accepted
- **Date:** 2026-12-30
- **Amends:** 0954

## Context

[ADR-0954](0954-plan-fable-counts-roughly-first-and-its-planner-syncs-before-it-designs.md) decision 3 sizes a work whose
cause isn't known from the planner's design note. A work can have a known cause and still name no file to count: a
request to correct every test and every figure that a change of one model moves says which ones only once the changed
code runs. The text allowed a prototype only after both estimates, so a run had to find its own order.

## Decision

1. The size check has a second case beside `cause unknown`: `extent unknown`, for work whose cause is known while the
   files and texts it moves show only when the changed code runs. It stops nothing by itself.
2. In that case the planner first builds the smallest prototype that shows what moves, in a scratch clone, and writes
   the list of what moved, each with its length, into `PLAN-CONTEXT.md` as its design note.
3. The Sonnet estimate and the planner's own sizing are both made from that note, before any step's text is written, and
   stop the run as ADR-0954 says.
4. The rough count can name the case, when a request asks for each thing a change moves without listing them.

## Options considered

- Estimate from the candidates. Rejected: the range runs from well under the limit to above it.
- Let every planner prototype before the estimate. Rejected: work whose files are known would pay for it.
- A case of its own (chosen).

## Consequences

- A run of this case pays for one small prototype before it knows whether the plan fits.

## References

- [ADR-0954](0954-plan-fable-counts-roughly-first-and-its-planner-syncs-before-it-designs.md): `/plan-fable` counts
  roughly before the legwork.
- [NCodeGroup/project-template#2017](https://github.com/NCodeGroup/project-template/issues/2017)
