# 0157. A pre-release library sets no package validation baseline before its first stable release

- **Status:** Accepted
- **Date:** 2026-11-30
- **Amends:** 0147

## Context

[ADR-0147](0147-packages-are-validated-against-the-last-published-package.md) validates each pack against the last
published package, and `.template/Update-Project.ps1` and the template's `Adopt-Project.ps1` name the version to set
as `PackageValidationBaselineVersion` once a package is on nuget.org. A pre-release project
([ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md)) changes or removes public members in place
and keeps no compatibility. With a baseline, each such break fails `dotnet pack` until a
`CompatibilitySuppressions.xml` records it, a step ADR-0147 keeps for a new major version.

## Decision

- A pre-release project, whose `AGENTS.md` Landing section says `pre-release: untracked` and whose branch has no
  version tag of 1.0.0 or later merged, sets no package validation baseline before its first stable release. No
  consumer is owed compatibility, so no pre-release break is recorded in `CompatibilitySuppressions.xml`. Package
  validation still compares its target frameworks.
- `.template/Update-Project.ps1` and the template's `Adopt-Project.ps1` name no baseline version for a pre-release
  project. They read the Landing section as `.template/Get-PlanState.ps1` does: its last `pre-release` line, in
  backticks or double quotes, by its first word. When Git can't list the tags, they read the project as tracked and
  name the version.
- Once its first stable release reaches nuget.org, the project sets the baseline as ADR-0147 says. A tracked project,
  with `pre-release: tracked` or no such line, sets it once its first release reaches nuget.org, a `0.y.z` one
  included.

## Options considered

- A baseline from the first published release in every project. Rejected: each pre-release break needs a
  suppression, though no consumer is owed compatibility (ADR-0015).
- A warning on every update, left to each template-update plan to judge. Rejected: it repeats on every update, and no
  record settles it.
- No baseline before a pre-release project's first stable release (chosen).

## Consequences

- A pre-release library records no break in `CompatibilitySuppressions.xml`, and its update and adoption name no
  baseline until a version tag of 1.0.0 or later is merged into its branch.
- [ADR-0150](0150-a-workflow-raises-the-package-validation-baseline-after-each-release.md)'s workflow raises only a
  baseline that is set, so it changes nothing in a pre-release library without one.
- A pre-release library that sets a baseline anyway keeps it: no update removes the setting.

## References

- [ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md): a pre-release project describes the product
  as it is and keeps no compatibility.
- [ADR-0147](0147-packages-are-validated-against-the-last-published-package.md): each pack is validated against the
  last published package.
- `.template/Update-Project.ps1` and the template's `Adopt-Project.ps1`: `Test-PreReleaseProject`.
