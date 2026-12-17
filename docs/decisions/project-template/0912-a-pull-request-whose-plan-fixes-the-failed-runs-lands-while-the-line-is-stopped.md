# 0912. A pull request whose plan fixes the failed runs lands while the line is stopped

- **Status:** Accepted
- **Date:** 2026-12-17
- **Amends:** 0067

## Context

[ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) stops the line while an Actions run on the default
branch's newest merge commit has failed: its decision 2 has an agent recommend no merge and turn on no auto-merge, under
either `merge` value, and its decision 3 re-runs each failed run once. Its decision 4 makes the branch green again
through a pull request that fixes forward or reverts the merge, through the same gate. Decision 2 holds back that pull
request too, so a run can't recommend the fix it watches, and under `merge: auto` can't land it: only a person merges
it. And a failed run whose cause a plan has already found can only fail again when it is re-run, as a re-run of a
publication that waits 30 minutes did ([#1356](https://github.com/NCodeGroup/project-template/issues/1356)).

## Decision

1. A pull request fixes the line when its plan, the `PLAN.md` a run reads for it in its own clone, names in its
   `## Goal`, by its URL, each failed run on the default branch's newest commit as a run it fixes, every other run on
   that commit has passed, and no workflow that watches the commit lacks a run on it
   ([ADR-0080](0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md)). Its title, its description,
   a label or a comment never make a pull request one, and neither does a plan that names only some of the failed runs.
   A run's URL is `https://github.com/<owner>/<repo>/actions/runs/<id>`: a URL whose id only starts with the run's id
   names another run.
2. The stopped line holds back neither the merge recommendation of a pull request that fixes it nor, under
   `merge: auto`, its landing. Every other condition of the recommendation and of the landing still holds for it, and
   every other pull request stays held back. This amends ADR-0067 decision 2.
3. A run doesn't re-run a failed run that the plan of the pull request it handles names as a run it fixes: its cause is
   known, so a re-run can only fail again. This amends ADR-0067 decision 3 for those runs alone.
4. Once the fix has merged, the runs on its merge commit are read as on any newest commit: when one fails, the line
   stays stopped, and ADR-0067 decisions 4 and 5 hold as before.

## Options considered

- Hold back every pull request while the line is stopped, the fix included. Rejected: a person merges every fix, a run
  under `merge: auto` can't land the fix it watches, and a re-run whose cause is known only delays it.
- Let a pull request's description, a label or a comment name the run it fixes. Rejected: whoever opens a pull request,
  labels it or comments on it writes them, so an unrelated pull request could pass for the fix.
- Let the plan in the run's own clone that names every failed run lift the hold for its own pull request (chosen): a
  planning session writes the plan from the code, the pull request goes through the same gate, and a pull request that
  fixes only part of the failure, or a workflow that never ran, still holds the line.

## Consequences

- A fix forward lands through the same gate as any pull request, and under `merge: auto` without waiting for a person.
- A plan that fixes a failed run names it by its URL in its Goal, or its pull request is held back like any other.
- Two pull requests that each fix one of two failures stay held back until a plan names both, or a person merges one.
- A pull request whose plan isn't in the run's clone, such as a fork's, stays held back.

## References

- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [ADR-0080](0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md): a push workflow that doesn't
  run on a merge commit stops the line.
- [#1356](https://github.com/NCodeGroup/project-template/issues/1356)
