# 0064. The merge gate keeps defects off the default branch, and is held to that all the time

- **Status:** Accepted (amended by 0073, 0076, 0091, 0903, 0904, 0944, 0945 and 0952)
- **Date:** 2026-11-29
- **Amends:** 0005

## Context

Nothing waits after a merge
([ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md)), so the merge gate is
the one place a defect can be stopped. A gate set up once drifts: a ruleset is edited, a check is renamed, a workflow is
removed. A gate that drifts is found only by the defect it lets through.

## Decision

1. The gate has four parts:
   - The default branch's ruleset, with no bypass actor. It requires a pull request, refuses force-pushes and deletion,
     dismisses stale approvals on a push, and requires every conversation resolved
     ([ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md)).
   - The required checks the repository's stack needs, on an up-to-date branch. For a project that builds container
     images, one of them is `Container image`, which builds each image for every platform the `container_platforms`
     answer names and runs the Dockerfile's own `<Dockerfile>.test.ps1` before its scan
     ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).
     For a project with Helm charts, one is `Helm chart`, which lints and dry-runs each chart the `helm_chart` answer
     names ([ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md)).
   - The review bot's approval of the last push
     ([ADR-0022](0022-ncode-reviews-approval-gates-the-merge.md),
     [ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md)).
   - The merge queue, which runs the full gate on the merged result.

   [#656](https://github.com/NCodeGroup/project-template/issues/656) sets these up and lists the required checks for
   each stack.
2. The gate is verified all the time. The repository baseline sets it up and verifies it. A scheduled workflow verifies
   it again, weekly and after each change to the repository's workflows, and keeps one open issue labelled `merge-gate`
   while any part is missing. The landing stage verifies it before every autonomous merge
   ([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)). While any part is
   missing, nothing lands through auto-merge in that repository, and its pull requests wait for a person.
   [#656](https://github.com/NCodeGroup/project-template/issues/656) builds the baseline's checks, the scheduled
   workflow and the landing stage's check.
3. A gate that can't be enforced is incomplete. A repository whose plan gives it no ruleset, such as a private
   repository on GitHub Free
   ([ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md)), can't require any part of the gate, so it never says `merge: auto`. Its pull requests still run every check and the
   review bot, and a person merges them.
4. Every change proves itself. A story's acceptance criteria are tests that run in the gate, and a bug fix starts with a
   test that fails without it.
5. An escaped defect strengthens the gate. A defect that reaches the default branch is a failure of the gate as well as
   of the code. Its fix lands with a regression test. The gap that let it through, such as a missing check, a kind of
   test or a review rule, becomes an issue that closes the gap, linked from the fix.
6. Nothing weakens the gate to get a change through: no skipped, quarantined or deleted test, no lowered threshold, no
   required check removed or made optional, no bypass. A failing check is re-run at most once before it counts as a
   real failure. A change to the gate itself, such as to a required check's workflow, is reviewed as a protected-path
   change and never rides in the pull request it would let through.

## Options considered

- Trust the gate each repository has. Rejected: a gate that drifts is found only by the defect it lets through.
- Define the gate, require it before an agent lands anything, and keep verifying it (chosen).

## Consequences

- Setting up the gate is part of adopting `merge: auto`, not a one-time chore.
- A repository on a plan without rulesets keeps a person merging.
- An escaped defect costs two pull requests' worth of work: its fix and its gap's issue.
- [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md)'s required checks become one part
  of a gate that is defined and verified.

## References

- [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md): the default branch accepts changes
  only through pull requests that pass CI.
- [ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md): every pull request
  discussion is remediated and replied to before it merges.
- [ADR-0022](0022-ncode-reviews-approval-gates-the-merge.md): NCode Review's approval gates the merge.
- [ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md): a required approval is met by NCode
  Review's approver app.
- [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md): NCodeGroup is on
  GitHub Free, and a private repository is protected by the hook.
- [ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md): the default branch is
  always deployable, and the merge gate is the only gate.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [#654](https://github.com/NCodeGroup/project-template/issues/654),
  [#656](https://github.com/NCodeGroup/project-template/issues/656)
