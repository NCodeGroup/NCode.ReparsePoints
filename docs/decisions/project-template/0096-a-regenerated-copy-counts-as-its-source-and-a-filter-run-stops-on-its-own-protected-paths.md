# 0096. A regenerated copy counts as its source, and a filter run stops on its own protected paths

- **Status:** Accepted (amended by 0901, 0933 and 0974)
- **Date:** 2026-12-05
- **Amends:** 0033, 0094

## Context

[ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md) decision 4 keeps every
protected-path rule in a `/run-issues-all-in` filter run, and
[ADR-0094](0094-a-maintainers-word-in-the-session-authorizes-protected-paths-in-a-filter-run.md) lets the maintainer's
message in the session lift them. Those rules cover follow-up fixes, review-finding fixes and the rounds after the pull
request opens, not the plan's own steps, so a filter run's plan can change protected paths unchecked while every
finding whose fix lies in the same files is left for the maintainer. In the template's own repository every command's
text is a source under `workflow/templates/` whose generated copies live under `.claude/` and `.github/`, both
protected, so a filter run can fix almost no finding on a command's text. `/run-epic` sends each story through a
filter run's rules, and the `Take <repository> <version>` step it adds nearly always edits a protected path, such as a
`*.props` file or a `uses:` pin under `.github/`.

## Decision

1. A file the repository's own generator writes from a source that isn't a protected path counts as an edit of that
   source, not of a protected path, when a change edits only the source and runs the generator, so the copy changes
   only as the generator writes it. A copy edited by hand, or written from a protected source or by a protected
   generator, stays a protected path. The description's `Protected paths changed:` list still names the copy.
2. In a filter run, before the run first follows `/ship-plan`, it reads the branch's diff and stops the entry when the
   diff lists a protected path, naming each one and asking whether the maintainer authorizes it, unless the maintainer
   authorized protected paths in the session, as ADR-0094 says.
3. The `Take <repository> <version>` step `/run-epic` adds is exempt from decision 2, because the pass computed what it
   changes from a published release. The plan lists each protected path it edits under Decisions, and the
   description's `Protected paths changed:` list names it.
   The exemption holds only in a run `/run-epic`'s Ready action follows, for a release that action named, never for a
   commit a plan alone titles so, which a filter run's issue could steer.
4. Under `/run-epic`, the maintainer's message that authorizes protected paths lifts these rules only in the session
   that takes a story's action: the pass's own session, or the worker of the story's repository, in its own session.
   The coordinator never relays it, as ADR-0079 keeps every other word of the maintainer's from a worker, and its mode
   question and report say where to give it.

This amends ADR-0033, whose decision 4 leaves the plan's own steps outside the protected-path rules, and ADR-0094,
whose authorization in the session also lifts decision 2's stop.

## Options considered

- Count a regenerated copy as a protected path. Rejected: a filter run in a repository that ships commands could fix
  almost no finding on a command's text, while its plan's own steps change the same copies.
- Leave the plan's own steps unchecked. Rejected: the guard against issues the maintainer may not have read would
  cover the small changes and skip the large one.
- Name the plan's protected paths in the run summary and go on. Rejected: under `merge: auto` a story's pull request
  can land with no person's review.
- Stop before `/ship-plan` (chosen): nothing is pushed until the maintainer has authorized the paths.

## Consequences

- A filter run fixes a finding on a command's text by editing its source and regenerating the copies.
- A filter run whose plan edits CI, agent configuration, the build or the dependencies stops before it opens a pull
  request, unless the maintainer authorized protected paths in the session.
- A `/run-epic` story that takes a release changes its pins without a stop, and its pull request names each one.
- On an epic whose stories need protected paths, the maintainer authorizes them in each session that takes a story's
  action.

## References

- [ADR-0033](0033-an-all-in-run-lifts-the-autopilots-limits-on-the-maintainers-word.md): an all-in run lifts the
  autopilot's limits on the maintainer's word.
- [ADR-0094](0094-a-maintainers-word-in-the-session-authorizes-protected-paths-in-a-filter-run.md): a maintainer's
  word in the session authorizes protected paths in a filter run.
- [ADR-0079](0079-a-run-epic-worker-acts-once-a-person-confirms-the-run-in-its-session.md): a run-epic worker acts
  once a person confirms the run in its session.
