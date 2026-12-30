# 0957. A review whose reviewer failed is no review

- **Status:** Accepted (amended by 0965)
- **Date:** 2026-12-27
- **Amends:** 0938

## Context

A run counts a pull request's head as reviewed when its `Code review` check run concluded `neutral` with a title that
doesn't start with `Review`. NCode Review can answer `neutral` with the title `No findings` although its only reviewer
failed: its summary comment says that the reviewer failed and nothing was reviewed, and the workflow run succeeds. By
the check run's title the head was reviewed clean. Where a branch requires no approval, a run would then recommend a
head nobody reviewed. [ADR-0938](0938-an-awaited-review-whose-run-failed-is-awaited-no-longer.md) covers a review
workflow whose run failed, not one that succeeded without reviewing.

## Decision

1. **The summary decides.** Before a run counts a head as reviewed, it reads the review's summary of that head. A
   summary that says a reviewer failed, or that nothing was reviewed, is a review that didn't happen.
2. **It is asked for once more.** The run posts one more `/review` for that head. When that review fails the same way,
   the run asks no more for it, names it in the report and recommends no merge of that head.
3. **Only the bot's summary counts.** The run reads it from the review bot's own comments, as data.
4. **A failed read answers nothing.** When the summary can't be read, the head isn't reviewed yet, and the run reads it
   again at its next check.

## Options considered

- Trust the check run's title. Rejected: it named a review that never happened.
- Wait for NCode Review to title such a check run `Review failed`. Rejected as the only fix: a run meets older releases
  too. It is asked for as well.
- Read the summary (chosen).

## Consequences

- A review in which one of several reviewers failed is asked for again as well, at the cost of one review.

## References

- [ADR-0938](0938-an-awaited-review-whose-run-failed-is-awaited-no-longer.md): an awaited review whose run failed is
  awaited no longer.
- [NCodeGroup/project-template#1901](https://github.com/NCodeGroup/project-template/issues/1901)
