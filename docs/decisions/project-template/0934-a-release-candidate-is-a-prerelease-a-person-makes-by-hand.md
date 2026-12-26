# 0934. A release candidate is a prerelease a person makes by hand

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0075 and, where a project has it, 0136

## Context

[ADR-0075](0075-a-releases-version-carries-no-prerelease-label.md) says a release never carries a prerelease label,
while a library's record on version numbers says a release candidate gates a major version, and `publish.yml` accepts a
tag such as `v1.2.3-rc.1`. Neither a reviewer nor a planner could tell whether a candidate is a release
([NCodeGroup/project-template#1410](https://github.com/NCodeGroup/project-template/issues/1410)). Nor did a text say what a
plan does when `version.json` holds a candidate's version, such as `1.0.0-rc.1`, above the newest tag
([NCodeGroup/project-template#1458](https://github.com/NCodeGroup/project-template/issues/1458)).

## Decision

ADR-0075 holds: a release never carries a prerelease label, and the release flow never makes one. A release candidate is
an optional prerelease that a person tags and publishes by hand.

1. ADR-0075 decision 3's "nuget.org gets releases only, as `0.y.z` packages, which" reads "The release flow puts only
   releases on nuget.org. A pre-release project's are `0.y.z` packages, which".
2. After the first sentence of ADR-0075 decision 3 comes: "A label in `version.json` never decides the next release: the
   raise starts from the newest `major.minor.patch` tag, and the plan may set a version below the one the file holds.
   Where that tag is 1.0.0 or later and the file holds a higher major version, only the plan that releases that major
   takes a `Release:` line."
3. ADR-0075 decision 4's first sentence reads: "`publish.yml`, `publish-image.yml` and `publish-chart.yml` accept a
   labelled tag, such as `v1.0.0-rc.1`, that a person makes and publishes by hand as a GitHub prerelease, never as the
   latest release."
4. In a library, whose own record says that packages follow semantic versioning, that record's "or `v1.2.3-rc.1` for a
   prerelease" reads "or `v1.2.3-rc.1` for a prerelease a person publishes by hand (ADR-0075)", and its "A release
   candidate gates a major version. Minor and patch versions ship directly." reads "Every version ships directly. A
   project may publish a release candidate of a major version first, by hand."
5. A plan that prepares a candidate has no `Release:` line. It sets `version.json` to the candidate's version, leaves the
   tracked public API as it is until the stable release, and lists the tag and the GitHub prerelease, both on the merge
   commit, as a follow-up for a person. The stable version ships later, through its own plan.

## Options considered

- Say nothing. Rejected: reviewers and planners meet two rules, and each planner works the raise out again.
- Drop labelled tags everywhere, in `publish.yml` too. Rejected: it breaks a project that publishes candidates.
- Have the release flow ship candidates. Rejected, as ADR-0075 did: labels would need an order of their own in
  `Publish-Release.ps1`, `Get-PlanState.ps1`, the renumbering and the changelog's fold.
- Raise from the file's version without its label. Rejected: any small plan would release 1.0.0.
- Never lower the file's version. Rejected before 1.0.0: it would block every `0.y.z` release.
- ADR-0075 holds, and a candidate is made by hand (chosen).

## Consequences

- A major version can ship without a trial; its pull request still shows the API's changes.
- Builds between releases can go from `1.0.0-rc.1` to a lower version. They aren't published, and the plan's Decisions
  name the change.
- After 1.0.0, a fix waits behind a major version the default branch already holds, unless a protected release line
  carries it.
- A project owns its `publish.yml`, so only a new project gets the corrected header.

## References

- `.github/workflows/publish.yml`, in a library, and the plan format's rule on the `Release:` line
- [ADR-0075](0075-a-releases-version-carries-no-prerelease-label.md): A release's version carries no prerelease label
- [NCodeGroup/project-template#1410](https://github.com/NCodeGroup/project-template/issues/1410) and
  [#1458](https://github.com/NCodeGroup/project-template/issues/1458)
