# 0942. A split's fixture runs are a person's follow-up

- **Status:** Accepted (amended by 0953)
- **Date:** 2026-12-23
- **Amends:** 0907

## Context

Decision 5 of
[ADR-0907](0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md) has a person
run a split command's fixtures in the Copilot CLI on the text before and after the split, and the plan's Decisions give
both results. No planner can follow that: the text after the split doesn't exist when the plan is written, and the runs
are paid and use a person's sign-in, so no agent can make them. Under `merge: auto`, waiting for them would stop every
split. Both texts stay in Git, so the runs give the same evidence after the merge as before it.

## Decision

1. **The runs are a follow-up.** This replaces ADR-0907 decision 5: "**The command's fixtures run in the Copilot CLI on
   the text before and after.** Where `tests/evals/<command>/` holds fixtures for the command, the plan lists a
   follow-up that ends in ` — person`. A person runs them with `tests/evals/Invoke-Evals.ps1 -Tool copilot` on the
   plan's base commit and on the commit the split merged as, and comments both results on that follow-up's issue: each
   deterministic grader that passed before passes after, and the judge's scores are listed. The pull request merges on
   the check of decision 4 and doesn't wait for the runs. A grader that passed before and fails after is filed as a
   `Bug` labelled `feedback`, whose plan mends or reverts the split. A plan for a command with no fixture says so under
   its Decisions and names the check of decision 4."
2. **The Consequences follow.** There, "a person's Copilot CLI runs before and after" becomes "a person's Copilot CLI
   runs, before and after, as a follow-up".

## Options considered

- Leave the rule as it is. Rejected: no planner can follow it.
- Give both results in the pull request's description before the merge. Rejected: it makes a paid, manual step a gate
  on a change that moves text without rewording it, which a check proves byte for byte.
- Drop the runs. Rejected: the check can't show that a model opens the part its case needs.
- A person's follow-up after the merge (chosen).

## Consequences

- A split merges on the check that every word stayed.
- A bad split can ship before anyone runs the fixtures. It reaches only Copilot CLI users of one command, and a revert
  is one commit.
- Model runs vary, so a person repeats a failing case once before filing the `Bug`.

## References

- [ADR-0907](0907-a-split-skills-files-keep-within-a-read-limit-and-a-split-proves-its-text-unchanged.md): a split
  skill's files keep within a read limit, and a split proves its text unchanged.
- [NCodeGroup/project-template#1682](https://github.com/NCodeGroup/project-template/issues/1682)
