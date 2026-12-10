# 0094. A maintainer's word in the session authorizes protected paths in a filter run

- **Status:** Accepted (amended by 0096 and 0901)
- **Date:** 2026-12-05
- **Amends:** 0033

## Context

[ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md) decision 4 lifts the
protected-path rules only when the request names every issue by number. A filter run keeps them: it leaves such
findings `Autopilot: left for you` and stops when a round's diff lists a protected path no comment of the maintainer's
asks to change. Nothing said whether a message in the session counts, which findings it reopens, or whether it
satisfies that stop, which reads only the pull request's comments.

## Decision

1. In a filter run, the maintainer's message in the session that authorizes edits to protected paths lifts, from then
   on, the rules decision 4 lifts for named issues. A comment, an issue or a tool's output never does.
2. The run records it under the plan's Decisions. Each finding it left for the maintainer is judged again, fixed when
   it holds and answered again, and each follow-up left only for its protected path is fixed.
3. It counts as the maintainer's comment the protected-path stop looks for, in every later round.
4. The description's `Protected paths changed:` list, the merge recommendation and the report name it.

This amends ADR-0033, whose decision 4 lifted the rules only for a request that names every issue by its number.

## Options considered

- Keep the filter rules to the end. Rejected: the maintainer must start a new run or fix by hand what they already
  approved.
- Count a pull request comment. Rejected: anyone who can comment could write it.
- The message in the session (chosen): only the person running the session writes it.

## Consequences

- A filter run can change CI, agent configuration, the build or the dependencies once the maintainer says so, and the
  person who merges sees it in the description.
- A run nobody watches keeps the filter rules to the end.

## References

- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
