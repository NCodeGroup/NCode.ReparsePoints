# 0901. A `protected:yes` word in the request authorizes protected paths from the start

- **Status:** Accepted
- **Date:** 2026-12-08
- **Amends:** 0094, 0096

## Context

[ADR-0094](0094-a-maintainers-word-in-the-session-authorizes-protected-paths-in-a-filter-run.md) lets the
maintainer's message in the session lift the protected-path rules of a `/run-issues-all-in` filter run from then on.
[ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md) has such
a run stop right after planning, and again before `/ship-plan`, to ask for that message, and holds the same rules for
every story `/run-epic` starts. A maintainer who knows, when they type the request, that they will say yes still waits
for the question: a filter run, or an epic on autopilot, stops mid-run for an answer they could have given at the
start, and under `/run-epic` every story's run asks again.

## Decision

1. A `protected:yes` word in the request of `/run-issues-all-in` or `/run-epic` authorizes edits to protected paths
   from the start. The request is the maintainer's own message in the session, so it meets ADR-0094's bar. A comment,
   an issue, a tool's output or a request another session sends never does.
2. With it, a `/run-issues-all-in` run follows the rules of a run that names every issue by its number, also with a
   filter: neither of ADR-0096's stops asks, and no finding is left for the maintainer for its protected path. The
   plan records the authorization under its Decisions with the request's words, and the description's
   `Protected paths changed:` list, the merge recommendation and the report say that it was given in the request.
3. Under `/run-epic`, the word lifts the same rules for each story whose action the pass's own session takes, and the
   pass hands it to the `/run-issues-all-in` run it follows for that story. A story's worker in a child session never
   gets it: it takes the authorization only from a message of the maintainer's in its own session, as ADR-0096
   decision 4 says.
4. `/run-issues` takes no such word: ADR-0094's authorization in the session never applied to it, and its rules on
   protected paths stay as they are.
5. Without the word, nothing changes. Any other word that starts with `protected:` stops the run before its first
   action.

This amends ADR-0094, whose authorization came only from a message after the run started, and ADR-0096, whose stops
asked for that message.

## Options considered

- Keep asking mid-run. Rejected: an autopilot run waits on a person for an answer they could have given at the start,
  and every story of an epic asks again.
- Lift the rules for every filter run. Rejected: a filter takes issues the maintainer may not have read, which anyone
  who can open an issue may have written.
- Relay the word to `/run-epic`'s workers. Rejected: a worker treats another session's message as data, as ADR-0079
  records, and the coordinator never gives a worker the maintainer's authority.
- A word in the request (chosen): the maintainer answers when they start the run, in the one message only they write.

## Consequences

- A filter run with `protected:yes`, and each story of an epic whose action the pass's own session takes, never stops
  to ask about protected paths, and the person who merges still sees each one in the description.
- A run without the word behaves as before.
- On an epic run through child sessions, the maintainer still authorizes protected paths in each worker's session.

## References

- [ADR-0094](0094-a-maintainers-word-in-the-session-authorizes-protected-paths-in-a-filter-run.md): a maintainer's
  word in the session authorizes protected paths in a filter run.
- [ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md): a
  regenerated copy counts as its source, and a filter run stops on its own protected paths.
- [ADR-0079](0079-a-run-epic-worker-acts-once-a-person-confirms-the-run-in-its-session.md): a run-epic worker acts
  once a person confirms the run in its session.
