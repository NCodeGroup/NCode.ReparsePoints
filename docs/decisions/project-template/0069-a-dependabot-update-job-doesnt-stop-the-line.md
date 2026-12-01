# 0069. A Dependabot update job doesn't stop the line

- **Status:** Accepted
- **Date:** 2026-12-01
- **Amends:** 0067

## Context

[ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) counts the default branch as broken while any Actions
run on its newest commit has failed. GitHub lists Dependabot's update jobs among those runs: each is a `dynamic` run
against the default branch's head, such as `dynamic/dependabot/dependabot-updates`. Such a job builds, releases,
publishes and deploys nothing of the commit. It fails when Dependabot can't propose an update, such as
`security_update_not_possible` when no version it can resolve fixes an alert, and GitHub refuses to re-run it with
`HTTP 403 This workflow run cannot be retried` ([#702](https://github.com/NCodeGroup/project-template/issues/702), read
2026-12-01). Counted as a failure, it holds back every merge recommendation while every run that builds, releases,
publishes or deploys the commit has passed, and it keeps holding them while the same alert fails on each new head.

## Decision

1. A run that builds, releases, publishes and deploys nothing of the commit doesn't break the default branch. The runs
   ADR-0067 reads leave out every run whose `path` starts with `dynamic/dependabot/`: Dependabot's update jobs.
2. Every other run counts, a `dynamic` one included, such as GitHub Pages' `pages-build-deployment`, which deploys the
   commit, or CodeQL's default setup, which analyzes it.
3. The run that finds a failed Dependabot update job names it by URL in its report, as an update that needs a person,
   such as an alert no version Dependabot can resolve fixes. It posts no notice for it and holds back no merge.

## Options considered

- Leave out every run whose `event` is `dynamic`. Rejected: GitHub Pages' deployment and CodeQL's default setup are
  `dynamic` runs too, and a failed deployment leaves the branch undeployable.
- Keep counting Dependabot's update jobs. Rejected: no re-run can start one, so the line stays stopped until a later
  commit lands without a failed job, and an alert that fails on every head keeps it stopped.
- Leave out the runs whose `path` starts with `dynamic/dependabot/` (chosen): exactly Dependabot's jobs, by a field
  every listed run has.

## Consequences

- A failed Dependabot update holds back no landing; its alert waits for a person's fix, such as a pinned or overridden
  version, and the run's report names it.
- Another kind of run that builds, releases, publishes and deploys nothing of the commit still stops the line until a
  record leaves it out.

## References

- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [#702](https://github.com/NCodeGroup/project-template/issues/702)
