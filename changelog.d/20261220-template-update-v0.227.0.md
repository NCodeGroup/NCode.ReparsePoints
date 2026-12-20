### Changed

- The repository follows project-template v0.227.0: `.template/check-default-branch.mjs` checks the default
  branch's newest commit for Stop the Line, and lists a push workflow that has no run on it;
  `.template/apply-plan-step.mjs` applies a plan's step for the planning dry runs; `.template/check-markdown.mjs`
  fails a list item that only links a decision record; the state script prints its computed line as
  `in-pre-release:` and reports `tag: taken`; every file the template owns is listed in
  `.template/template-owned.txt`; the planning, execution and landing commands handle a plan whose files lie in
  another repository and gain rules from earlier runs; and the template records how a dev container's base names
  its Ubuntu release.
  ([project-template ADR-0917](docs/decisions/project-template/0917-the-default-branch-check-reads-workflow-triggers-without-a-package.md),
  [project-template ADR-0918](docs/decisions/project-template/0918-the-default-branch-check-prints-its-state-and-one-line-per-finding.md),
  [project-template ADR-0920](docs/decisions/project-template/0920-an-outside-plan-commits-in-its-targets-clone-and-lands-through-a-draft-pull-request.md),
  [project-template ADR-0923](docs/decisions/project-template/0923-the-state-script-names-its-computed-pre-release-line-in-pre-release.md),
  [project-template ADR-0924](docs/decisions/project-template/0924-a-dev-containers-base-names-its-own-ubuntu-release-never-the-runners.md))
