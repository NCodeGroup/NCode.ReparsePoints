# 0205. A package without a description of its own fails its pack

- **Status:** Accepted
- **Date:** 2026-12-07
- **Amends:** 0204

## Context

This decision applies to projects published as NuGet packages.

A packable project that sets no `<Description>` gets the SDK's default, `Package Description`, from `dotnet pack`, and
nuget.org lists that placeholder as the package's description.
[ADR-0204](0204-a-package-that-publishes-the-sdks-default-description-is-named.md) has the update and adoption name such
a package, but only once nuget.org lists it: a release has already published the placeholder, and that version keeps it.

## Decision

1. `build/ProjectTemplate.props` fails `dotnet pack` of a packable project, one whose `IsPackable` isn't `false`, with
   `PT0205` when its `PackageDescription` is empty or the SDK's default, `Package Description`. The project sets a
   `<Description>` of its own, or sets `IsPackable` to `false` when it isn't published.
2. The check runs when the package is generated, not on every build: `dotnet build` still passes, while
   `./build/dod.ps1`, which packs a library, fails, and so does CI, which runs it, before the first release.

This amends ADR-0204, which names the placeholder only after nuget.org lists it.

## Options considered

- Name it only after a release, as ADR-0204 does. Rejected: the released version keeps the placeholder on nuget.org.
- Fail every build. Rejected: every local build, and adoption's build of a library that never set a description, would
  fail on metadata only a pack uses.
- Fail the pack (chosen): the Definition of Done packs a library, so the first pull request that would publish the
  placeholder fails.

## Consequences

- A library that sets no description fails its pack, and its CI, from the update that brings this check until it sets
  one.
- A project that isn't published sets `IsPackable` to `false`, as its public API tracking already asks.
- ADR-0204's note still names a package that published the placeholder before this check, until its project sets a
  description.

## References

- [ADR-0204](0204-a-package-that-publishes-the-sdks-default-description-is-named.md): a package that publishes the
  SDK's default description is named.
- [ADR-0147](0147-packages-are-validated-against-the-last-published-package.md): packages are validated against the
  last published package when they are packed.
