# Architecture

How NCode.ReparsePoints is built. [assurance-case.md](assurance-case.md) explains why the design meets its security
requirements.

## Components

```mermaid
flowchart LR
    caller[Calling code] --> factory[ReparsePointFactory.Provider]
    factory --> provider[ReparsePointProvider]
    dsc[NCode_cReparsePoints DSC resource] --> provider
    provider --> win32[Win32: NativeMethods, ReparseData]
    win32 --> kernel[(kernel32.dll)]
```

| Component | Role |
| --- | --- |
| `IReparsePointProvider`, `ReparsePointProvider` (`src/NCode.ReparsePoints`) | The public API: `GetLinkType`, `GetLink` and `CreateLink` inspect and create hard links, junctions and symbolic links. |
| `ReparsePointFactory` | Holds the default `IReparsePointProvider` instance, `ReparsePointFactory.Provider`. |
| `LinkType`, `ReparseLink` | The public results: the kind of link, and its attributes, type and target (`null` for a hard link). |
| `Win32` namespace (internal) | P/Invoke declarations (`NativeMethods`), the reparse data buffers for junctions and symbolic links (`ReparseData`), and safe handles; the library runs only on Windows. |
| `NCode_cReparsePoints` (`src/NCode_cReparsePoints`, `src/cReparsePoints`) | A PowerShell DSC resource whose `Get-`, `Set-` and `Test-TargetResource` cmdlets call the provider; it is not part of the NuGet package. |
| `NCode.ReparsePoints.Tests` (`tests/`) | NUnit tests that create real links on disk, so they run only on Windows. |

## Design Rules

- Decisions the design rests on are recorded in [decisions/](decisions/README.md).
- Warnings are errors ([ADR-0100](decisions/project-template/0100-warnings-are-errors-in-every-project.md)), and
  disallowed APIs are banned at build time
  ([ADR-0102](decisions/project-template/0102-disallowed-apis-are-banned-at-build-time.md)).
- The public API is tracked and evolves compatibly
  ([ADR-0131](decisions/project-template/0131-public-api-is-tracked-and-evolves-compatibly.md)), and each package is
  validated against the last published package
  ([ADR-0147](decisions/project-template/0147-packages-are-validated-against-the-last-published-package.md)).

## Build and Release

CI runs the project's commands on every pull request
(`.github/workflows/ci.yml`). Releases are tagged and published as
[ADR-0016](decisions/project-template/0016-releases-are-tagged-and-published-when-their-pull-request-merges.md)
records. `publish.yml` tests and packs the tagged commit, pushes to nuget.org through trusted publishing from the
`nuget` environment, which has no required reviewer yet
([#23](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/23)), and calls `release-provenance.yml` and
`raise-baseline.yml`
([ADR-0137](decisions/project-template/0137-the-release-workflow-starts-package-publishing.md),
[ADR-0151](decisions/project-template/0151-release-follow-ups-are-jobs-publish-calls.md)).
