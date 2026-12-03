# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- From project-template v0.156.0, `/run-epic #<number>`, which takes an epic in this repository from open to closed one pass at a time through `/run-issues-all-in`, `/run-feedback`, `/ship-plan` and `/finish-plan`, and keeps one status comment on the epic.
- From project-template v0.157.0, `/run-epic <owner/repo>#<number>`, which runs an epic in another repository, such as a planning repository, across the repositories its Repositories callout names, and holds a story until its blocker's release is published.

### Changed

- Package validation compares each package with the published 1.2.0 package.
- The repository follows project-template v0.154.5, whose fixes let several template updates run at once on one PC and let `/run-feedback` recommend the merge of a pull request whose first review finds nothing; `.github/workflows/code-review.yml` drops NCode Review v1.7.0's cooldown exception, which has aged past ADR-0009's three days. ([#18](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/18))
- The repository follows project-template v0.156.0: `/plan-template-update` judges the open follow-up issues against the update, a template update's pull request closes each follow-up it completes, and `/run-issues`, `/run-issues-all-in` and `/run-feedback` open their merge recommendation with `Autopilot: ready to merge at <commit>.`
- The repository follows project-template v0.158.0: Stop the Line leaves Dependabot's update jobs out of the runs on the default branch's newest commit, `/plan-template-update` takes a project-owned hunk that an open follow-up deferred, and `AGENTS.md` and `tag-release.yml` describe the container-image publishing a project with a Dockerfile gets, which this repository doesn't use.
- The repository follows project-template v0.162.0: `publish.yml` publishes packages from a release tag whose commit the default branch or a protected release line holds, as `GOVERNANCE.md` and `docs/assurance-case.md` say; `tag-release.yml` also runs every hour to tag and publish a release whose push event GitHub dropped, and attaches release notes longer than GitHub's 125,000 characters as a file; a release's version carries no prerelease label; Stop the Line also stops for a push workflow that has no run on a merge commit two hours after it landed, as `AGENTS.md` says; and `scorecard.yml`, `tag-release.yml` and `copilot-setup-steps.yml` follow the template again, which names `master` in them. ([#32](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/32), [project-template ADR-0074](docs/decisions/project-template/0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md), [project-template ADR-0080](docs/decisions/project-template/0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md))
- The repository follows project-template v0.165.0: each plan writes its changelog entries to a file of its own in `changelog.d/`, which the release its pull request makes publishes as its notes and `.template/Publish-Release.ps1 -Fold` later writes into `CHANGELOG.md`, so plans that run at the same time don't conflict on the changelog; `codeql.yml` skips its jobs in a merge queue, where the push run analyzes the same merge commit; and `CONTRIBUTING.md` points at `changelog.d/`. ([project-template ADR-0081](docs/decisions/project-template/0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md), [project-template ADR-0084](docs/decisions/project-template/0084-a-merge-queues-codeql-run-analyzes-nothing.md))
- The `nuget` environment takes release tags only and has no required reviewers, so a merged release publishes its packages with no approval after the merge, as the project template's ADR-0135 decides: `publish.yml`'s header, `GOVERNANCE.md`, `docs/architecture.md` and `docs/assurance-case.md` say so, where they said a maintainer approves each publication. ([#31](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/31), [project-template ADR-0135](docs/decisions/project-template/0135-packages-are-published-from-a-github-release-through-trusted-publishing.md))

### Fixed

- `publish.yml` names the default branch when it refuses a release tag whose commit isn't on it; the message left the branch out.

## [1.2.0] - 2026-11-30

### Added

- From project-template v0.154.1, a dev container, `.devcontainer/`, for a GitHub Codespace or VS Code's Dev Containers; CI's `Markdown checks` job, which fails on a relative link or heading anchor that points nowhere; and `.github/workflows/dependency-review.yml`, which fails a pull request that adds a dependency with a known vulnerability. ([#29](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/29))

### Changed

- `GOVERNANCE.md` names the maintainer and the owner, `ROADMAP.md` lists the plans for the next twelve months and what isn't planned, and `docs/assurance-case.md` states the security requirements, the threat model, the design principles applied and the weaknesses countered. ([#19](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/19))
- `GOVERNANCE.md`, `ROADMAP.md`, `docs/architecture.md` and `docs/assurance-case.md` say that a maintainer approves each publication in the `nuget` environment, which deploys only `v*` tags. ([#23](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/23))
- The package's readme, which nuget.org shows, opens with the package id and its CI, target framework and license badges, and CI fails when a README leaves the template's layout. ([#29](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/29))

### Fixed

- `README.md`'s CI and target framework badges read `master`, the default branch, instead of `main`, a branch this repository doesn't have. ([#29](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/29))

## [1.1.0] - 2026-11-29

### Added

- The repository is under the NCodeGroup project template: GitHub Actions CI (build and test, the .NET support and README checks, and a reproducible-build check), CodeQL and OpenSSF Scorecard analysis, Dependabot, an NCode Review workflow, agent instructions, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `GOVERNANCE.md`, `ROADMAP.md` and architecture decision records. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))
- The contribution policy is `curated`: issues and discussion are welcome, and code is by invitation while the design settles, as `CONTRIBUTING.md` and `README.md` say. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))
- Releases are tagged and published as their pull request merges, and each carries build provenance, an SBOM and its packages; `SECURITY.md` says how to verify a package and a signed release tag. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))
- The public API of `NCode.ReparsePoints` is tracked in `PublicAPI.Shipped.txt`, so the build fails on an unrecorded public change, and each pack is validated against 1.0.2, the last published package. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))
- Source Link and a symbols package for `NCode.ReparsePoints`.
- The package carries a readme of its own, which nuget.org shows. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))

### Changed

- The projects are SDK-style and still target .NET Framework 4.5.1 (the tests target .NET Framework 4.8). The solution, now `NCode.ReparsePoints.slnx`, moved to the repository root and the test project to `tests/`. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))
- The tests moved from NUnit 2.6.4 to NUnit 5 and run with `dotnet test`.
- The package's metadata (license expression, readme, icon, repository) comes from the project instead of a nuspec; the license expression is `Apache-2.0`.
- The package's version comes from `version.json` through Nerdbank.GitVersioning. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))
- `ReparseLink.Target` is annotated as nullable: it is `null` for hard links, as its documentation always said. 1.0.x declared no nullability, so code built with nullable reference types that reads `Target` into a non-nullable `string` now gets a nullable warning, an error under TreatWarningsAsErrors, until it checks for `null`. No runtime behavior changes. ([#10](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/10))
- Argument-validation and diagnostic messages are formatted with the invariant culture, and the trailing-backslash check on DOS device paths compares ordinally.

## [1.0.6] - 2016-11-04

### Added

- `NCode_cReparsePoints`, a PowerShell DSC resource in the `cReparsePoints` module that creates and checks reparse points through the library; it isn't part of the NuGet package.

## [1.0.5] - 2015-07-27

### Changed

- Nothing: the tag names the same commit as 1.0.2.

## [1.0.2] - 2015-07-27

### Changed

- `README.md` documents the interface. No code changes.

## [1.0.1] - 2015-07-27

### Added

- The first release: `IReparsePointProvider`, `ReparsePointProvider` and `ReparsePointFactory` create and inspect hard links, junctions and symbolic links.

[unreleased]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.2.0...HEAD
[1.2.0]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.6...v1.1.0
[1.0.6]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.5...v1.0.6
[1.0.5]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.2...v1.0.5
[1.0.2]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/NCodeGroup/NCode.ReparsePoints/releases/tag/v1.0.1
