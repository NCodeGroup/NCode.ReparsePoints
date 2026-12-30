# 0965. A head is reviewed once any review of it ran every reviewer

- **Status:** Accepted
- **Date:** 2026-12-28
- **Amends:** 0957

## Context

[ADR-0957](0957-a-review-whose-reviewer-failed-is-no-review.md) has a run read the review's summary of a head, and the
commands read the newest one. A head can get several reviews: one that failed in part, the one the run asked for after
it, and a third that reads the run's replies. When the second ran every reviewer and the third didn't, the newest
summary said the head wasn't reviewed, and the one request the rule allows was spent. A head that was fully reviewed
could then never be recommended.

## Decision

1. **Any complete review counts.** A head is reviewed once the summary of any review of that head says that every
   reviewer the review started ran. This amends ADR-0957 decision 1.
2. **The findings of every review count.** A finding that a later review adds, a partly failed one's included, is
   answered like any other. Only the question whether the head was reviewed at all is settled by the complete one.
3. **Without a complete review, ADR-0957 decision 2 holds**: one more request, then no recommendation.

## Options considered

- The newest review alone decides. Rejected: it takes back a review that happened.
- Ask again until the newest one is complete. Rejected: each request costs a review and can fail again.
- Any complete review of the same head (chosen): the code it read is the code that would merge.

## Consequences

- A push still makes a new head, which needs a review of its own.

## References

- [ADR-0957](0957-a-review-whose-reviewer-failed-is-no-review.md): a review whose reviewer failed is no review.
- [NCodeGroup/project-template#1985](https://github.com/NCodeGroup/project-template/issues/1985)
