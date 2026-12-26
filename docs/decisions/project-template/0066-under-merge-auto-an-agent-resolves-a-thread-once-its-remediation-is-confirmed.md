# 0066. Under `merge: auto`, an agent resolves a thread once its remediation is confirmed

- **Status:** Accepted (amended by 0937)
- **Date:** 2026-11-29
- **Amends:** 0014

## Context

Decision 6 of
[ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md) has the person resolve
every thread. Under `merge: auto`
([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)) the ruleset's conversation
rule would then hold every pull request for a person. A fix nobody read must never close a person's question.

## Decision

1. Under `merge: person`, which keeps [ADR-0006](0006-a-person-merges-every-pull-request.md) as written, decision 6 of
   ADR-0014 holds: an agent never resolves a thread.
2. Under `merge: auto`, an agent resolves a thread that a review bot the Landing section's `review-bots` key names
   started, in either of two cases:
   - Its fix is pushed and that bot's review of that push doesn't raise it again.
   - The agent has answered why nothing changed and the bot's approval of the last push is in.
3. An agent resolves a thread any other author started, a person or another bot, only after that author replies to the
   agent's answer or reacts to it. Until then the pull request waits for them. A thread whose author never answers stays
   for a person to resolve.
4. A resolution always follows the reply ADR-0014 requires. An agent never resolves a thread it hasn't replied to, and
   never resolves one because it is outdated.

## Options considered

- The person resolves every thread (ADR-0014). Kept under `merge: person`.
- The agent resolves every thread it answered. Rejected: a fix nobody read closes a person's question.
- Confirmation by the thread's own author, the bot's review or the person's reply (chosen).

## Consequences

- A bot's thread closes as soon as the bot's next review confirms it.
- A person's thread holds the merge until that person answers, so a run says so and asks the maintainer once.
  [#655](https://github.com/NCodeGroup/project-template/issues/655) builds the notice.
- This amends decision 6 of ADR-0014 for `merge: auto`.

## References

- [ADR-0006](0006-a-person-merges-every-pull-request.md): a person merges every pull request.
- [ADR-0014](0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md): every pull request
  discussion is remediated and replied to before it merges.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [#654](https://github.com/NCodeGroup/project-template/issues/654),
  [#655](https://github.com/NCodeGroup/project-template/issues/655)
