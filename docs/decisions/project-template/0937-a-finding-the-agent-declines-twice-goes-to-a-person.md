# 0937. A finding the agent declines twice goes to a person

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0033 and 0066

## Context

Under `merge: auto`
([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)) a pull request lands once
the review bot's approver approves its head, and the approver holds back while a `blocker` or `should-fix` finding
stands ([ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md)). Decision 2 of
[ADR-0066](0066-under-merge-auto-an-agent-resolves-a-thread-once-its-remediation-is-confirmed.md) lets an agent resolve
a finding it answered without a fix once that approval is in. It doesn't say what follows when the bot reviews the
answer and keeps the finding, so a run could ask for one review after another, wait for ever or change correct code to
win the approval.

## Decision

1. **One more judgment, then a person.** This adds a decision 5 to ADR-0066, whose decision 2 stays as it is: "A
   `blocker` or `should-fix` finding answered without a fix holds the approval until the bot's next review accepts the
   answer. When that review keeps the finding, the agent judges it once more. It fixes it when it holds, and otherwise
   leaves the thread unresolved, names the finding in a notice and leaves the pull request for a person."
2. **The second answer is the last.** The run asks for no further review because of that finding, and answers it again
   only when a person comments on it, also in a run that has no limit on replies. The run's notice marks the finding
   as done, so a later check doesn't start over. This amends ADR-0033 decision 6, whose run with no limit on replies per
   thread stops at this one too.
3. **The notice lets a person decide.** It gives the finding's URL, the bot's reason, the run's reason and the two ways
   on: resolve the thread and comment `/review`, or ask for the change. A finding without a thread is named by the
   review summary's URL and its id, and there the first way is an answer in a comment of the person's own, then
   `/review`.
4. **The approval keeps its meaning.** A run never changes correct code only to win the approval, and never works
   around the approver.

## Options considered

- Leave it undefined. Rejected: the pull request stalls and nobody is told.
- Always fix the finding, or file a follow-up for it. Rejected: a wrong finding would change correct code.
- Leave it for a person at the first answer without a fix. Rejected: it stops runs that the next review would clear.
- Let the agent resolve the thread, or the approver ignore it. Rejected: the agent would clear its own gate, against
  ADR-0036 and ADR-0066.
- One more review and one more judgment, then a person (chosen): one more review at most, and a defined end.

## Consequences

- A run ends on a finding the bot and the agent disagree on, with one notice, instead of waiting without an end.
- More pull requests may wait for a person, each with both reasons in one place.
- Under a `merge` other than `auto` nothing changes: a person resolves every thread there.

## References

- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
- [ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md): a required approval is met by NCode
  Review's approver app.
- [ADR-0066](0066-under-merge-auto-an-agent-resolves-a-thread-once-its-remediation-is-confirmed.md): under
  `merge: auto`, an agent resolves a thread once its remediation is confirmed.
- [NCodeGroup/project-template#1673](https://github.com/NCodeGroup/project-template/issues/1673)
