# 0944. A pin update of NCode Review loads the release before it merges

- **Status:** Accepted
- **Date:** 2026-12-25
- **Amends:** 0064

## Context

A Dependabot pull request that moves the NCode Review pin to a minor or patch release merges itself
([ADR-0041](0041-ncode-review-reviews-and-approves-dependabots-pull-requests.md) decision 3 and
[ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md) decision 10). The review of
that pull request runs the default branch's workflow, with the old pin, so nothing loads the new release before the
merge. A release whose action file doesn't load then fails every review after the merge, the one of the pull request that
pins the old release again included, and no approval can come from the bot.

## Decision

1. **A required check loads the pin.** A project with `code_review` gets `.github/workflows/code-review-pin.yml`, whose
   one job, `Code review pin`, runs on `pull_request` and `merge_group` from the pull request's own workflow file, with
   no permissions. One of its steps names the action at the pin and never runs, so the job reads no secret and calls no
   model. This adds to the required checks of
   [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md) decision 1:
   `tools/Set-RepositoryBaseline.ps1` requires it and `.template/Test-MergeGate.ps1` checks it where the answers say
   `code_review: true`.
2. **A step that never runs is still loaded.** GitHub's runner downloads the action of every step of a job and reads its
   manifest while it sets the job up, before it looks at any step's condition: in actions/runner v2.339.1,
   `JobExtension.cs` passes all the job's steps to `ActionManager.PrepareActionsAsync`, which loads each manifest and
   reads no condition, and the runner's own tests cover a manifest that doesn't load. A manifest that doesn't load fails
   the job.
3. **The pins move together.** The file's pin is the one `code-review.yml` has when the template ships them, and
   Dependabot's `ncode-review` group moves both in one pull request.
4. ADR-0041 decision 3 and ADR-0065 decision 10 hold: a release that loads keeps merging on its own.

## Options considered

- A required check that loads the action (chosen).
- Keep each pin update for a person until the release has loaded once. Rejected: it goes against those two decisions,
  and nothing loads the release until after some merge anyway.
- Leave it, and fix a broken pin by hand. Rejected: the broken pin also stops the approval the fix needs.
- Read the manifest at the pinned commit with a script. Rejected: only the runner's own reading says what the runner
  takes.

## Consequences

- The check proves that a release loads, not that its review works.
- A repository made before this check gets the workflow with a template update, and requires the check once a person runs
  `tools/Set-RepositoryBaseline.ps1` for it. Until then its merge gate check reports `Code review pin` as missing.
- A runner that came to skip the download for a step that never runs would leave the check green and empty.

## References

- [ADR-0041](0041-ncode-review-reviews-and-approves-dependabots-pull-requests.md): NCode Review reviews and approves
  Dependabot's pull requests.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [NCodeGroup/project-template#1759](https://github.com/NCodeGroup/project-template/issues/1759)
