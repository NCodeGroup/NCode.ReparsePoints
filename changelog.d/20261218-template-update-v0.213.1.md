### Changed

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
