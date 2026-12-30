# 0161. A project names its own metrics catalog

- **Status:** Accepted
- **Date:** 2026-12-29
- **Amends:** 0113, 0114

## Context

[ADR-0113](0113-metrics-have-one-owner-per-signal-and-bounded-dimensions.md) decision 6 and
[ADR-0114](0114-one-activity-source-named-like-its-meter.md) decision 3 name `docs/metrics.md` as the catalog of every
instrument and span. A project whose documentation site publishes that catalog then has two pages for one list.

## Decision

The catalog is `docs/metrics.md` unless the project's own instructions, `AGENTS.md` or an instruction file of its own,
name another page. That page is then the catalog, and every rule on the catalog holds for it.

## Options considered

- A template answer for the path. Rejected: a line of the project's instructions says the same with no new question.
- Let the project's instructions name it (chosen).

## Consequences

- An update brings a deleted `docs/metrics.md` back, so such a project keeps it as one line that links to its page.

## References

- [NCodeGroup/project-template#2005](https://github.com/NCodeGroup/project-template/issues/2005)
