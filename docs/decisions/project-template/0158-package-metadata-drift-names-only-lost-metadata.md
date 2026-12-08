# 0158. Package metadata drift names only lost metadata

- **Status:** Accepted (amended by 0204)
- **Date:** 2026-12-05
- **Amends:** 0149

## Context

This decision applies to projects published as NuGet packages.

[ADR-0149](0149-stale-nuget-logistics-are-named-not-fixed.md) has adoption and the update compare a library's
`Description` and `PackageTags` with the newest stable package's on nuget.org, through `Get-PackageMetadataDrift`, and
name each that differs. A project that changes its description on purpose, such as a deprecation notice, then sees it
named on every update as metadata the build lost, until a release publishes it.

## Decision

1. `Get-PackageMetadataDrift` names a field only when the build has lost it: the published package has a value that
   the project leaves empty, or the project's `Description` is the SDK's default, `Package Description`. Any other
   difference may be deliberate, so it names none.
2. The update prints them under `Package metadata lost since the published package:`, and adoption lists each as a
   follow-up, as ADR-0149 has it. The function's two copies, in the update and in adoption, stay the same.

This amends ADR-0149, whose comparison named every difference.

## Options considered

- Name every difference, as ADR-0149 does. Rejected: a deliberate change is named as lost until the next release.
- A setting that silences the comparison for a project. Rejected: it hides a real loss along with the deliberate
  change.
- Name only a lost value (chosen): an empty value or the SDK's default is never what a project means to publish.

## Consequences

- A deliberate description change is never named, and neither is a mistaken one that keeps some value.
- The comparison reads nuget.org, so it is the one part of the logistics check that isn't offline.

## References

- [ADR-0149](0149-stale-nuget-logistics-are-named-not-fixed.md): stale NuGet logistics are named, not fixed.
