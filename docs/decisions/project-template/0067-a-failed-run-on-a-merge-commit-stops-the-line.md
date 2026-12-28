# 0067. A failed run on a merge commit stops the line

- **Status:** Accepted (amended by 0069, 0080, 0912, 0952 and 0955)
- **Date:** 2026-11-29

## Context

A merge is released and published by its workflows
([ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md)) with nothing after it
([ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md)). A failure on the
default branch, such as a broken build, a failed release or a failed publication, means the branch isn't deployable. A
further merge on top of it hides the cause and ships on a broken base.

## Decision

1. The default branch is broken while any Actions run on its newest merge commit has failed: CI, the release, a
   publication or a deployment. The newest merge commit is the merge commit, or the last commit a rebase merge added.
2. While it is broken, an agent merges nothing more in that repository. It turns on no auto-merge, turns off the
   auto-merge it turned on for its other pull requests there, and recommends no merge, under either `merge` value
   ([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)).
3. A failed run is re-run once, to rule out a transient failure such as a registry outage. A second failure is real
   ([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)'s decision
   6).
4. The default branch is green again once every Actions run on its newest commit succeeds. It gets there through a pull
   request that fixes forward, when the run that landed the change can do so within its fix budget, or else one that
   reverts the merge. Either goes through the same gate, and the agent never pushes to the default branch. A published
   version is never replaced: a release that fails part way is finished by a re-run on its tag or fixed by the next
   version.
5. The run that finds the failure tells the maintainer once, naming the failed run and the pull request that fixes or
   reverts it. The fix also follows ADR-0064's decision 5 for the gap that let the defect through.

## Options considered

- Keep merging and fix the failure in its own time. Rejected: each merge after the failure ships on a broken base and
  hides the cause.
- Stop only the story that broke it. Rejected: every other merge lands on the same broken branch.
- Stop every merge in the repository until it is green (chosen).

## Consequences

- One failure holds every agent's landing in its repository, so a flaky workflow costs throughput and is itself a gap to
  close.
- A person's merge isn't blocked by this record, only an agent's.

## References

- [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md): releases are tagged and
  published when their pull request merges.
- [ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md): the default branch is
  always deployable, and the merge gate is the only gate.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [#654](https://github.com/NCodeGroup/project-template/issues/654),
  [#655](https://github.com/NCodeGroup/project-template/issues/655)
