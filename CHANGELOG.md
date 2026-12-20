# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.2.1] - 2026-12-18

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
- The repository follows project-template v0.166.0: `.template/Publish-Release.ps1 -Notes <version> -OutFile <file>` writes a version's release notes from `CHANGELOG.md` and `changelog.d/` without tagging or publishing anything, and the comments above the step that reads whether the repository is public, in `scorecard.yml`, `dependency-review.yml` and `tag-release.yml`, say where a project lists its own copies of that step. ([project-template ADR-0087](docs/decisions/project-template/0087-notes-come-from-publish-release-and-release-none-folds-every-entry-file.md))
- The repository follows project-template v0.167.1: `/run-epic` asks once whether to run one pass or run on autopilot, and its unattended turns run one pass with `mode:pass`; a pull request that a renumber or merge step merged the default branch into lands with a merge commit, else a squash, never by rebasing. ([project-template ADR-0088](docs/decisions/project-template/0088-the-epic-runner-asks-once-whether-to-run-one-pass-or-run-on-autopilot.md), [project-template ADR-0089](docs/decisions/project-template/0089-a-pull-request-holding-a-merge-of-the-default-branch-never-lands-by-rebasing.md))
- The repository follows project-template v0.173.0: Claude Code keeps no auto memory, and a lesson no change holds goes into an issue; `build/Install-Dotnet.ps1`, `build/Test-DotnetSupport.ps1`, `build/Update-Baseline.ps1` and `.template/Test-ReproducibleBuild.ps1` need PowerShell 7.6 or later; the workflow commands hand work over as one command or decision and plan no story a `/run-epic` run holds; and `.template/Test-MergeGate.ps1 -Landing -PullRequest <number>` counts the approver's approval of the head where the approver's secret can't be read. ([project-template ADR-0090](docs/decisions/project-template/0090-claude-codes-auto-memory-is-off-and-a-lesson-no-change-holds-is-an-issue.md), [project-template ADR-0091](docs/decisions/project-template/0091-the-landing-check-counts-the-approvers-approval-of-the-head-where-its-secret-cant-be-read.md))
- The repository follows project-template v0.175.0: the workflow commands and the planner, reviewer and orchestrator agents end by filing what their run taught as issues, problems with the template's own files in `NCodeGroup/project-template`, which the Landing section's new `template-feedback` line names; a follow-up whose files are in another repository is filed there; a template update's pull request lists each template version it takes; `/run-epic` starts no story another session planned; and `AGENTS.md` and `CONTRIBUTING.md` name PowerShell 7.6 or later. ([project-template ADR-0092](docs/decisions/project-template/0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md), [project-template ADR-0093](docs/decisions/project-template/0093-a-follow-up-is-filed-in-the-repository-whose-files-it-changes.md))
- The repository follows project-template v0.181.0: `./build/dod.ps1` checks the Markdown links in a `Markdown` stage, in `-Fast` too, when Node.js is on `PATH`, as CI's `Markdown checks` job does; `./build/Update-PublicApi.ps1` lists each RS0017 symbol only under the project whose build reported it; a template update's plan writes its changelog entry right before the gate, and a plan step that changes no file says `- Files: none` and makes no commit; the workflow commands quote each `gh api` path that names `{owner}` and `{repo}` and recommend no merge until every check run on the pull request's head has passed; `docs/api-compatibility.md` gives both PublicAPI lines of an extension-block member; and `CONTRIBUTING.md` names PowerShell 7.6 or later throughout. ([project-template ADR-0094](docs/decisions/project-template/0094-a-maintainers-word-in-the-session-authorizes-protected-paths-in-a-filter-run.md), [project-template ADR-0095](docs/decisions/project-template/0095-a-web-frontend-uses-typescript-react-and-mui-and-a-documentation-site-uses-starlight.md))
- The repository follows project-template v0.191.0: planning and re-planning run on Opus and every other workflow stage on Sonnet, through the new Copilot Runner, `planning-stage` and `workflow-stage` agents; `/run-issues` takes `parallel:<n>`, and the runs that open or wait on a pull request watch it and fix what holds it back; `dotnet pack`, and with it `./build/dod.ps1` and CI, fails with `PT0205` on a packable project without a description of its own; `.template/Get-PlanState.ps1` prints `unshipped-api` and `releasing`; a follow-up only a person can do is filed with the `needs-person` label; `raise-baseline.yml` closes the earlier raises a newer one replaces and writes again the suppressions a new major version's raise needs, so `publish.yml`'s `baseline` job grants it `pull-requests: read`; and `AGENTS.md`, `CONTRIBUTING.md`, `docs/api-compatibility.md` and `docs/decisions/README.md` take the template's text. ([#49](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/49), [project-template ADR-0096](docs/decisions/project-template/0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md), [project-template ADR-0097](docs/decisions/project-template/0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md), [project-template ADR-0098](docs/decisions/project-template/0098-runs-watch-their-pull-requests-fix-what-blocks-them-and-run-independent-work-side-by-side.md), [project-template ADR-0099](docs/decisions/project-template/0099-epic-workers-reach-their-storys-repositories-and-person-only-work-stays-off-the-epic.md), [project-template ADR-0204](docs/decisions/project-template/0204-a-package-that-publishes-the-sdks-default-description-is-named.md), [project-template ADR-0205](docs/decisions/project-template/0205-a-package-without-a-description-of-its-own-fails-its-pack.md))
- The repository follows project-template v0.203.0: `/run-issues` and `/run-feedback` re-run each failed check once before judging it, ask NCode Review for a review after declining or answering a `blocker` or `should-fix` finding, and post a round's `/review` request after its replies; a plan lists the work only a CI run can do under `## After the first CI run` and records an open issue it completes that isn't a follow-up as a `Completes` decision; `/ship-plan` files the steps still open at merge as follow-ups and names re-planned steps in the pull request description; `.template/Test-MergeGate.ps1` counts a merge queue that merges one pull request at a time in place of the up-to-date requirement, and `.template/find-merge-hotspots.mjs` lists the files merges change and conflict in most; and NCode Review moves to v1.8.0. ([project-template ADR-0900](docs/decisions/project-template/0900-the-templates-every-project-records-continue-from-0900.md), [project-template ADR-0901](docs/decisions/project-template/0901-a-protected-yes-word-in-the-request-authorizes-protected-paths-from-the-start.md), [project-template ADR-0902](docs/decisions/project-template/0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md), [project-template ADR-0903](docs/decisions/project-template/0903-a-repositorys-answers-record-every-setting-the-baseline-takes-for-it.md), [project-template ADR-0904](docs/decisions/project-template/0904-a-public-repository-merges-through-a-merge-queue-and-a-high-churn-file-takes-the-paved-path.md))
- The repository follows project-template v0.205.0: a Copilot session whose subagent tool can't start the repository's custom agents runs each stage of the coordinating commands on a general-purpose subagent instead of stopping; `/ship-plan` waits for a release workflow run still going on the merge commit before it tags or publishes; `/address-feedback` answers a review bot's question `Autopilot: not changed`, gives an item an earlier commit already fixed the verdict `fix` and says its rules hold under `merge: auto`; the planning commands bring a plan branch up to the default branch before they read code and before they write `PLAN.md`; `/plan-issue` checks whether an issue's work has already landed; `/plan-bugfix` plans a list of review items; `/run-issues` waits for NCode Review's review of the head before it appends a step; `.template/Test-MergeGate.ps1` runs where there is no `.template/` copy and reads a `required_checks` name that holds a comma whole; and `.template/check-markdown.mjs` skips a fenced block indented under a list item.
- The repository follows project-template v0.208.0: every Copilot skill reads its steps and sections from parts in its own `references/` folder, with Claude Code's commands, VS Code's prompt files and the agents unchanged; Claude Code gains `/plan-fable` and `/replan-fable`, which a person starts on the Fable model for the rare plan that needs very deep thinking; `.template/Get-PlanState.ps1` prints `protected-paths`, which `/ship-plan` and `/run-issues-all-in` use for the pull request's `Protected paths changed:` list; `/ship-plan` takes the extra instruction `answered`, which `/run-issues`, `/run-issues-all-in`, `/run-feedback` and `/run-epic` give it; `/replan-step` reads `PLAN.md` itself and, with `/review-plan-diff`, tries a step's fenced code in a clone before it hands off; `/review-plan-diff` runs every command the Review checklist names; `/run-issues` and `/address-feedback` judge a finding about a command's behavior by running the command; `/plan-issue` acts only on comments of its own login or an `OWNER`, `MEMBER` or `COLLABORATOR`; and the Best Practices map checks `dynamic_analysis_unsafe` against `unsafe` code. ([project-template ADR-0906](docs/decisions/project-template/0906-a-shipped-skill-longer-than-one-read-is-split-into-parts-in-its-own-folder.md), [project-template ADR-0907](docs/decisions/project-template/0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md), [project-template ADR-0908](docs/decisions/project-template/0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md))
- The repository follows project-template v0.212.0: `.template/Test-NestedCalls.ps1` names each call or `new` expression nested in another call's arguments in C# files, and `/review-plan-diff` runs it on a change's C# files; `./build/dod.ps1 -SkipCoverage` leaves out the Coverage stage; `.template/Get-PlanState.ps1 -ProtectedPathsList` prints the protected paths a branch changes as the pull request's `Protected paths changed:` list; the plan format, the planning commands, `/replan-step`, `/review-plan-diff`, the executor and `/orchestrate-plan` gain rules for dry runs, checks and the shape of a plan; `/ship-plan` files a plan's follow-ups only once the plan has landed; `/run-issues` and `/address-feedback` check a review finding's claim only with a command the repository itself defines or carries; `/triage-issues` triages only the issues the project's own people wrote; `/plan-fable` and `/replan-fable` work from a session on any model; and a pull request whose plan names in its Goal, by its URL, each failed run it fixes is recommended, and landed under `merge: auto`, while the line is stopped. ([project-template ADR-0909](docs/decisions/project-template/0909-a-session-on-any-model-starts-plan-fable-which-hands-the-planning-to-a-subagent-on-fable.md), [project-template ADR-0910](docs/decisions/project-template/0910-the-templates-javascript-modules-carry-the-templates-copyright-and-license.md), [project-template ADR-0911](docs/decisions/project-template/0911-property-tests-use-the-fscheck-package-for-the-projects-xunit-version.md), [project-template ADR-0912](docs/decisions/project-template/0912-a-pull-request-whose-plan-fixes-the-failed-runs-lands-while-the-line-is-stopped.md))
- The repository follows project-template v0.213.1: a package's release notes link `CHANGELOG.md` and the
  `changelog.d` folder, each only where it exists; `build/Update-Baseline.ps1`'s wait for nuget.org and
  `.template/Test-Readme.ps1` read a project's `IsPackable` through MSBuild; `build/Update-PublicApi.ps1` exits 0, 1 or
  2 and replaces the entries of an API whose experimental ID prefix changes; `.template/Publish-Release.ps1` starts the
  publishing workflow again after a failed dispatch; CI runs the README layout check once, through
  `./build/dod.ps1`; the code review checks out its base with its tags; the plan format, the planning commands,
  `/replan-step`, `/review-plan-diff`, `/ship-plan`, `/run-issues`, `/run-feedback`, `/run-epic` and `/triage-issues`
  gain rules from earlier runs; an issue that waits on an event no issue tracks opens with a `Waits on` callout; and
  the template records how Stop the Line's default-branch check reads workflow triggers, what it prints and that it
  stops the line where it can't run.
  ([project-template ADR-0913](docs/decisions/project-template/0913-a-new-projects-landing-section-starts-with-merge-auto.md),
  [project-template ADR-0914](docs/decisions/project-template/0914-an-issue-that-waits-on-an-event-no-issue-tracks-opens-with-a-waits-on-callout.md),
  [project-template ADR-0917](docs/decisions/project-template/0917-the-default-branch-check-reads-workflow-triggers-without-a-package.md),
  [project-template ADR-0918](docs/decisions/project-template/0918-the-default-branch-check-prints-its-state-and-one-line-per-finding.md),
  [project-template ADR-0919](docs/decisions/project-template/0919-a-default-branch-check-that-cant-run-stops-the-line.md))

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

[unreleased]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.2.1...HEAD
[1.2.1]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.6...v1.1.0
[1.0.6]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.5...v1.0.6
[1.0.5]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.2...v1.0.5
[1.0.2]: https://github.com/NCodeGroup/NCode.ReparsePoints/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/NCodeGroup/NCode.ReparsePoints/releases/tag/v1.0.1
