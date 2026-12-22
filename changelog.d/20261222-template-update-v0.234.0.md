### Changed

- The repository follows project-template v0.234.0: a pull request's description names each issue its plan
  leaves open, and a plan's `Issue:` line names only the issues its steps complete; `/run-feedback`,
  `/address-feedback` and `/continue-plan` read every page of a pull request's threads and comments;
  `/replan-step` records and reverts a step that a new earlier step now runs before; `/ship-plan` rewrites a
  stale `Protected paths changed:` list; `.template/Update-Project.ps1` reads a relative `-TemplateClone` and
  shows its help in `Get-Help` again; `.template/apply-plan-step.mjs` fails on an edit it can't read;
  `.template/Publish-Release.ps1` reads the repository again after a read GitHub fails for a moment; the
  template's `tools/Set-RepositoryBaseline.ps1` turns off approval settings that block every merge in a ruleset
  of the owner's; and `docs/api-compatibility.md` says how a local pack proves the package validation baseline
  and how a restore recovers from NU1102.
  ([#67](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/67),
  [project-template ADR-0925](docs/decisions/project-template/0925-an-outside-plans-target-is-the-repository-that-holds-the-storys-files.md),
  [project-template ADR-0926](docs/decisions/project-template/0926-the-baseline-turns-off-approval-settings-that-block-every-merge-in-a-ruleset-of-the-owners.md))
