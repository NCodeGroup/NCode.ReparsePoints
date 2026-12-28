# 0952. An urgent revert passes the merge gate only through a person's scripted break-glass

- **Status:** Accepted
- **Date:** 2026-12-27
- **Amends:** 0063, 0064 and 0067

## Context

A revert goes through the same gate as any change ([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)
decision 4). In a repository with one writer, only the review bot can approve a pull request the maintainer opens. When
the bot withholds its approval, or it or its model provider is down, an urgent revert waits, and the way out is to edit
the ruleset by hand, which nobody writes down and which can be left half undone.

## Decision

1. **A person may merge an urgent revert past the gate, through one script.** `tools/break-glass-revert.mjs` in the
   project template takes one pull request and does nothing else. This amends
   [ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md) decision 3, which
   ends: "The one way past it is the break-glass of ADR-0952." It amends ADR-0067 decision 4 the same way: a revert goes
   through the same gate, or, when a person decides it can't wait, through the break-glass.
2. **Only an exact revert passes.** Each commit of the pull request must be the exact revert of a commit on the default
   branch, which the script proves by making the revert again with Git and comparing the trees; the commit's message is
   only the claim. Every required check must have passed on the pull request's head. What the break-glass passes over is
   the review's approval, the open conversations, the up-to-date branch and the merge queue.
3. **No bypass stays.** The script adds a bypass for repository admins, in `pull_request` mode, to the repository's own
   rulesets on the default branch, merges, removes the bypass also when a step fails or the person interrupts it, and
   reads each ruleset back. This amends
   [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md) decision 1,
   whose ruleset has no bypass actor but that one, while the script runs, and decision 6, whose "no bypass" has that one
   exception.
4. **No agent runs it.** It refuses a session without a terminal and one an agent or a workflow runs, and it has the
   person type the pull request's name. An agent that finds a revert stuck says so and names the script.
5. **Each use leaves an issue** that names who ran it, why, what it reverts, the checks that passed and whether the
   bypass came off. ADR-0064 decision 5 still holds: the gap that let the defect in gets its own issue.
6. **A bypass an interrupted run left is found and removed.** The script exits 3 and names the command that removes it,
   `--restore`, when its read-back fails. `.template/Test-MergeGate.ps1` reports a bypass as a missing part to an admin,
   so the repository baseline does too. The weekly gate workflow can't: GitHub shows its token no bypass list, so there
   the read-back is what holds.

## Options considered

- No break-glass: wait for the bot, or edit the ruleset by hand. Rejected: the emergency path would stay slow, unwritten
  and easy to leave half undone.
- A standing bypass for repository admins, with a check that reports each merge that used it. Rejected: ADR-0064's gate
  would be optional for every change an admin merges, not only for a revert.
- Let an agent run the script. Rejected: an agent that can pass the gate has no gate.
- Take any revert the commit message names. Rejected: a message proves nothing, and a change beside the revert would
  pass unreviewed.
- A script a person runs, for one exact revert, that puts the ruleset back (chosen).

## Consequences

- An urgent revert lands as soon as its required checks pass.
- A revert that needs a conflict resolved, or a fix forward, isn't exact and goes through the gate.
- For the seconds the script runs, an admin could merge another pull request past the gate.
- A ruleset of the organization's isn't changed, so its rules still hold.

## References

- [ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md): the default branch is
  always deployable, and the merge gate is the only gate.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [NCodeGroup/project-template#1586](https://github.com/NCodeGroup/project-template/issues/1586)
