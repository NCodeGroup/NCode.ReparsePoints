# 0923. The state script names its computed pre-release line in-pre-release

- **Status:** Accepted
- **Date:** 2026-12-19
- **Amends:** 0015

## Context

[ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md) decision 1 says
`.template/Get-PlanState.ps1` prints `pre-release: yes` while a project is pre-release. The same output's `landing`
line prints the Landing section's setting as `pre-release=tracked` or `pre-release=untracked`, so one key name
carried two meanings, the project's computed state and its policy, and a planning stage reading the output had to
work out which one a rule reads
([NCodeGroup/project-template#1559](https://github.com/NCodeGroup/project-template/issues/1559)).

## Decision

1. The state script prints the computed line as `in-pre-release: yes` or `in-pre-release: no`; the `landing` line
   keeps `pre-release=` for the Landing section's setting. ADR-0015's sentence on `pre-release: yes` reads
   `in-pre-release: yes`.

## Options considered

- Print the policy only on the `landing` line. Rejected: it already is, and the computed line still shared its key.

## Consequences

- Every command that reads the line reads it under its new name, which the same template version ships; a project's
  own script that read `pre-release:` reads `in-pre-release:` once it takes that version.
