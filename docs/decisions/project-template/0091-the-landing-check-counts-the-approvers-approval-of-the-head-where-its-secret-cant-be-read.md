# 0091. The landing check counts the approver's approval of the head where its secret can't be read

- **Status:** Accepted (amended by 0945)
- **Date:** 2026-12-04
- **Amends:** 0064

## Context

[ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md) makes the
landing stage verify the merge gate before every autonomous merge, and refuses a gate with a part it can't read. One
part is the review bot's approver
([ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md)), which
`.template/Test-MergeGate.ps1` reads as the `NCODE_REVIEW_APPROVER_PRIVATE_KEY` secret of the `code-review`
environment.

A Claude Code cloud session's proxy refuses GitHub's environment secrets endpoint, so from such a session that part is
never readable and the landing stage, which lands a clean pull request through auto-merge under `merge: auto`
([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)), never lands, though
every other part is present and the approver works. Landing
[NCodeGroup/LiveCollections#79](https://github.com/NCodeGroup/LiveCollections/pull/79),
[NCodeGroup/LiveCollections#81](https://github.com/NCodeGroup/LiveCollections/pull/81),
[NCodeGroup/LiveCollections#86](https://github.com/NCodeGroup/LiveCollections/pull/86) and
[NCodeGroup/LiveCollections#88](https://github.com/NCodeGroup/LiveCollections/pull/88) met this: each time
`ncode-review-approver[bot]` had approved the pull request's last push. A stored secret shows only that a key is there;
an approval of the head shows the approver is set up and signed in, and is what the ruleset's required approval counts.

## Decision

1. `.template/Test-MergeGate.ps1 -Landing` takes `-PullRequest <number>`, the pull request the landing stage is about
   to land, and only with `-Landing`.
2. Where the approver's secret can't be read, other than a 404, the review bot's approver is present when the newest
   review on that pull request by `ncode-review-approver[bot]`, whose `user.type` is `Bot`, is `APPROVED` with a
   `commit_id` equal to the pull request's head. The part's detail names that evidence and why the secret couldn't be
   read. Any other review, a review of an older commit, another login or a person's account, or a read that fails
   leaves the part not readable, and the gate refuses as before.
3. A secret GitHub answers 404 for stays missing, and the scheduled `merge-gate.yml` check, which lands nothing and
   has no pull request, reads the secret alone.
4. This amends ADR-0064 decision 2: the landing stage passes `-PullRequest <pr>`, and the approver's approval of the
   head being landed counts as its part of the gate where the secret can't be read.

## Options considered

- Leave the part not readable from a cloud session. Rejected: an agent there can never land under `merge: auto`,
  though the gate is complete.
- Treat an unreadable secret as present. Rejected: the gate would then pass a repository whose approver isn't set up.
- Count the approver's approval of the head, only for the pull request being landed (chosen): only a set-up approver
  can give it, and the ruleset's required approval of the last push holds the merge to it anyway.

## Consequences

- An agent in a Claude Code cloud session lands a clean pull request under `merge: auto` once the approver has approved
  its head.
- The check reads the pull request and its reviews only when the secret can't be read and `-PullRequest` is given.
- A push after the approval leaves the part not readable until the approver approves the new head, as the ruleset's
  required approval of the last push already does.

## References

- [ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md): a required approval is met by NCode
  Review's approver app.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch, and is held to that all the time.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [#801](https://github.com/NCodeGroup/project-template/issues/801)
