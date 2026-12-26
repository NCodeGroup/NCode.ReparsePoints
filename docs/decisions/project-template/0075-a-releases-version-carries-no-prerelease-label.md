# 0075. A release's version carries no prerelease label

- **Status:** Accepted (amended by 0934)
- **Date:** 2026-12-02

## Context

[ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md) tags a release from a plan's
`Release:` line, and `Publish-Release.ps1` reads that line only as `v1.2.3`. A plan with a `Release:` line writes that
version into `version.json`, so a project whose packages carry a label from `version.json`, as NCodeGroup/Identity's
`0.0.1-alpha` does, loses it at its first release. Meanwhile `publish-image.yml` accepts a tag such as `v1.2.3-rc.1`, so
the template's scripts and workflows disagree about what a release's version is
([#721](https://github.com/NCodeGroup/project-template/issues/721),
[NCodeGroup/Identity#992](https://github.com/NCodeGroup/Identity/issues/992)).

As ADR-0010 asks, this record decides the consumer-visible change before it is built.

## Decision

A release's version is `major.minor.patch` and never carries a prerelease label.

1. A plan's `Release:` line, a changelog release heading and the tags `Publish-Release.ps1` pushes name
   `major.minor.patch`, such as `v0.3.0`, with no label such as `-alpha` or `-rc.1`. A pre-release project's releases
   are `0.y.z` ([ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md)).
2. `Publish-Release.ps1` refuses a merged pull request whose `Release:` line carries a label, and tags nothing. A newest
   changelog heading with a label tags nothing and says so. `Get-PlanState.ps1` prints `renumber: invalid` for a
   `Release:` line that isn't `major.minor.patch`, `/ship-plan` stops on it, and the plan format says so.
3. At a release's commit, `version.json` holds the release's version exactly, and `Publish-Release.ps1` refuses another,
   so the plan with the `Release:` line sets it and drops any label. Between releases a project may keep a label there,
   such as `0.4.0-alpha`, which Nerdbank.GitVersioning puts on builds that aren't releases. nuget.org gets releases
   only, as `0.y.z` packages, which NuGet lists as stable while SemVer's major version 0 says the API may change.
4. `publish-image.yml` and `publish-chart.yml` still accept a labelled tag that a person makes and publishes by hand.
   The template's scripts never make one.

## Options considered

- Labels in `Release:` lines (rejected): the scripts compare versions as `[version]`, and a label orders below its
  release, which "newer than every tag" gets wrong.
- Keeping the label at release (rejected): `version.json` must equal the tag
  ([ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md) has the release follow the plan's
  version).
- A version without a label, refused where it isn't one (chosen): one shape that every script compares the same way.

## Consequences

- A project's first release drops the label, such as identity's `0.0.1-alpha`.
- A pre-release project's packages are `0.y.z`, which NuGet lists as stable.
- A plan with a labelled `Release:` line stops at `/ship-plan` and at `Publish-Release.ps1` until a person corrects it.

## References

- [ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md),
  [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md) and
  [ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md)
- `.template/Publish-Release.ps1` and `.template/Get-PlanState.ps1`
- [#721](https://github.com/NCodeGroup/project-template/issues/721)
