# 0065. Under `merge: auto`, an agent lands a clean pull request through auto-merge

- **Status:** Accepted (amended by 0089, 0913, 0943 and 0975)
- **Date:** 2026-11-29
- **Amends:** 0006, 0022 and 0033

## Context

[ADR-0006](0006-a-person-merges-every-pull-request.md) keeps every merge with a person, so every story waits for someone
at the keyboard, though the person's click checks nothing the merge gate
([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)) doesn't.
GitHub's auto-merge merges only once the ruleset's conditions hold, so the decision stays with rules that no agent can
change.

## Decision

1. The `## Landing` section of `AGENTS.md` takes a `merge` key: `person`, the default and what a missing line means, or
   `auto`. A template update never writes it, because a template update never changes how a project lands, so each
   repository opts in by writing `merge: auto`.
   [#655](https://github.com/NCodeGroup/project-template/issues/655) adds the key to the template's Landing section
   and to the commands that read it.
2. Under `merge: person`,
   [ADR-0006](0006-a-person-merges-every-pull-request.md) holds as written.
3. Under `merge: auto`, once a pull request is clean, the landing agent resolves the threads
   [ADR-0066](0066-under-merge-auto-an-agent-resolves-a-thread-once-its-remediation-is-confirmed.md) lets it resolve,
   marks the pull request ready and turns on auto-merge with the first merge method that both the repository's settings
   and the branch's rules allow: a merge commit, else a rebase, else a squash, as
   [ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md) and ADR-0006's exception order them.
   The ruleset and the merge queue decide the merge.
4. Clean means:
   - Every required check passes on the last push.
   - The review bot's approval of the last push is in.
   - No blocker or should-fix finding is open.
   - Every discussion is remediated and replied to
     ([ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md)).
5. The agent never presses merge, never merges through a bypass or an admin override, never changes a ruleset, never
   dismisses a review and never force-pushes. A push after auto-merge is on dismisses the approval, so the merge waits
   for the bot's review of that push.
6. Only a repository whose merge gate is complete lands this way (ADR-0064). A repository whose plan can't enforce the
   gate, such as a private repository on GitHub Free
   ([ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md)), never says
   `merge: auto`.
7. After the merge, the landing command runs `/finish-plan` and waits for every Actions run on the merge commit, release
   and publish included. A failure stops the line
   ([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)).
8. This amends decision 3 of [ADR-0022](0022-ncode-reviews-approval-gates-the-merge.md): under `merge: auto`, marking a
   draft ready is the agent's step, taken once the pull request is clean, not the maintainer's review.
9. This amends decision 7 of
   [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): under `merge: auto`, an all-in
   run goes on past the merge recommendation to land the pull request as decisions 3 to 7 say. ADR-0033's first two
   "What doesn't change" items hold under `merge: person` only.
10. ADR-0006's exception for Dependabot's NCode Review pin bump holds under either value.

## Options considered

- A person merges every pull request (ADR-0006). Kept as the default, `merge: person`.
- The agent presses merge itself. Rejected: the agent then decides the merge, and could merge before a required check
  posts or through a bypass it holds.
- The agent marks a clean pull request ready and turns on auto-merge (chosen).
- `merge: auto` as the default. Rejected: a template update never changes how a project lands.

## Consequences

- In a `merge: auto` repository a story lands with no person's action, so the gate (ADR-0064) carries the whole review.
- Marking ready, turning on auto-merge and resolving a thread are GraphQL-only operations, which a session whose network
  refuses GraphQL makes through its GitHub tools.
- The person keeps every power: turning auto-merge off, leaving a thread unresolved, or setting `merge: person`.

## References

- [ADR-0006](0006-a-person-merges-every-pull-request.md): a person merges every pull request.
- [ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md): pull requests merge with a merge commit
  or by rebasing.
- [ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md): every pull request
  discussion is remediated and replied to before it merges.
- [ADR-0022](0022-ncode-reviews-approval-gates-the-merge.md): NCode Review's approval gates the merge.
- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
- [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md): NCodeGroup is on
  GitHub Free, and a private repository is protected by the hook.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch.
- [ADR-0066](0066-under-merge-auto-an-agent-resolves-a-thread-once-its-remediation-is-confirmed.md): under `merge: auto`,
  an agent resolves a thread once its remediation is confirmed.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [#654](https://github.com/NCodeGroup/project-template/issues/654),
  [#655](https://github.com/NCodeGroup/project-template/issues/655) (the landing commands),
  [#656](https://github.com/NCodeGroup/project-template/issues/656) (the gate's baseline)
