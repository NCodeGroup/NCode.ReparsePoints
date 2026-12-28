# 0938. An awaited review whose run failed is awaited no longer

- **Status:** Accepted (amended by 0957)
- **Date:** 2026-12-23
- **Amends:** 0033

## Context

Decision 5 of [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md) has an all-in run
await the review bot's review without a time limit and ask for it again each hour it hasn't come. A run learns that a
review came from the bot's `Code review` check run on the pull request's head. When the review workflow fails before
the bot starts, such as on an action that doesn't load, no such check run exists. GitHub files a run that a `/review`
comment started under the default branch's commit, so the failure shows neither among the head's check runs nor in the
check that stops the line. The run then saw no review and no failure, and waited and asked for as long as it lived.

## Decision

1. **A failed run ends the wait.** This adds to the end of ADR-0033 decision 5: "While a review is awaited, the run also
   reads the review workflow's runs started since it asked. When the newest one for the pull request failed, it stops
   awaiting that review, doesn't ask again for the same push and says so, naming the run."
2. **It holds for every run that awaits a review**, so for `/run-issues` and `/run-feedback` too, which otherwise stop
   awaiting one after an hour.
3. **A failed read answers nothing.** When the runs can't be read, the run goes on awaiting the review as before.
4. **The approval stays required.** A review that failed approves nothing. Where the default branch's rules require an
   approval, an all-in run ends with no merge recommendation and names the failed run, for a person to mend.

## Options considered

- Go on waiting and asking. Rejected: each request starts the same failing workflow, and nobody is told.
- A time limit on the wait. Rejected: a slow review and a broken one look alike until the limit, and ADR-0033 lifted the
  limit because a review can be slow.
- Read the head's check runs alone. Rejected: a run that a comment started isn't filed there.
- Read the review workflow's own runs (chosen): it takes one more read for each check while a review is awaited.

## Consequences

- A broken review workflow is reported at the first check after it fails, by its URL.
- The runs of a comment carry no pull request number, so a run is matched by the pull request's title. Two open pull
  requests with one title can be taken for each other.
- Asking for the review again, once the workflow is mended, is a person's `/review` comment.

## References

- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
- [NCodeGroup/project-template#1758](https://github.com/NCodeGroup/project-template/issues/1758)
