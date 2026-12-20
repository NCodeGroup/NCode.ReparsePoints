# 0093. A follow-up is filed in the repository whose files it changes

- **Status:** Accepted (amended by 0920)
- **Date:** 2026-12-05
- **Amends:** 0007

## Context

[ADR-0007](0007-pending-work-is-tracked-as-issues.md) decision 2 has `/ship-plan` file every line of a plan's
`## Follow-ups` in one repository: this one, or the one `follow-ups: <owner/repo>` names. A plan often finds work whose
files are in another repository, such as a plan in a planning repository that finds work in the template's command
sources, or a product repository's plan that finds work in a sibling. Filed in the plan's repository, such a follow-up
waits where no command can run it, because its files aren't in the clone, until someone files it again by hand.
[ADR-0057](0057-planning-is-private-and-execution-is-public.md) decision 4 already files every story in the repository
whose files it changes.

## Decision

1. A follow-up line whose files are in another repository names it before its short title, as `` `<owner/repo>`: ``,
   in backticks so a title such as `CI/CD: …` is never read as one. The planning commands, `/review-plan-diff` and
   `/run-issues` write it.
2. `/ship-plan` files such a line in that repository: it searches there for the same work, labels it with that
   repository's own `follow-up-label`, read from its `AGENTS.md`, or `follow-up` when it has no such file or line,
   gives it a type and its epic link as for this repository, and marks the line ` — filed as <owner/repo>#<number>`.
   A line that names this repository is filed here, and a line that names none keeps the `follow-ups` target.
3. A read that fails files nothing: the line stays unfiled and is listed for the person, never filed in this
   repository or the one `follow-ups` names instead. So is a line for a repository whose Landing section says
   `follow-ups: none`.
4. Filed in a public repository from a private one, the issue stands on its own, as ADR-0057 decision 6 says.

This amends ADR-0007 decision 2, which filed every follow-up in one repository.

## Options considered

- Keep one target and move a misfiled issue by hand. Rejected: that is the work this record removes, and the issue
  waits meanwhile.
- A `## Follow-ups` section per repository. Rejected: the state script and every command read one section, and a
  line can carry its own target.
- Name the repository on the line (chosen): one form that the state script, `/ship-plan` and a reader all read.

## Consequences

- A follow-up reaches a repository where `/run-issues` can plan it.
- A session that can't reach the named repository files nothing for its lines and lists them, and `/finish-plan`
  waits until the person files or drops each.

## References

- [ADR-0007](0007-pending-work-is-tracked-as-issues.md): pending work is tracked as issues.
- [ADR-0057](0057-planning-is-private-and-execution-is-public.md): planning is private and execution is public.
