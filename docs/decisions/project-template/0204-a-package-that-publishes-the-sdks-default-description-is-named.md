# 0204. A package that publishes the SDK's default description is named

- **Status:** Accepted (amended by 0205)
- **Date:** 2026-12-06
- **Amends:** 0158

## Context

This decision applies to projects published as NuGet packages.

[ADR-0158](0158-package-metadata-drift-names-only-lost-metadata.md) has `Get-PackageMetadataDrift` name a package's
`Description` only when the build has lost it. A project that sets no `<Description>` gets the SDK's default,
`Package Description`, from `dotnet pack`, and nuget.org lists that placeholder as the package's description. It isn't
lost, since the next pack publishes the same placeholder, so the comparison names nothing, and nothing tells the
project what nuget.org shows.

## Decision

1. When the newest published package's `Description` is the SDK's default, `Package Description`, and the project
   still sets none, or sets that default, `Get-PackageMetadataDrift` names the package as one that publishes the
   SDK's default description, never as lost metadata, and says to give the project a `<Description>`.
2. The update prints such packages under `Packages that publish the SDK's default description:`, apart from the
   metadata lost, and adoption lists each as a follow-up, as it lists lost metadata. The function's two copies, in
   the update and in adoption, stay the same.

This amends ADR-0158, which names a field only when the build has lost it.

## Options considered

- Name nothing, as ADR-0158 does. Rejected: nuget.org keeps showing the placeholder, and nothing says so.
- Name it as lost metadata. Rejected: nothing was lost, and "restore it" sends the reader to put the placeholder
  back.
- Name it apart, with what to do (chosen): the note says what nuget.org shows and how to replace it.

## Consequences

- A library that never set a description is told so on each update, and by adoption, until it sets one.
- A project that sets a description after it published the placeholder hears nothing more.

## References

- [ADR-0158](0158-package-metadata-drift-names-only-lost-metadata.md): package metadata drift names only lost
  metadata.
- [ADR-0149](0149-stale-nuget-logistics-are-named-not-fixed.md): stale NuGet logistics are named, not fixed.
