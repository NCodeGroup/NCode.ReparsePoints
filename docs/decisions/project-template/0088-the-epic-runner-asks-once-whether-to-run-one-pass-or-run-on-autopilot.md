# 0088. The epic runner asks once whether to run one pass or run on autopilot

- **Status:** Accepted (amended by 0098 and 0940)
- **Date:** 2026-12-03
- **Amends:** 0078

## Context

[ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md) made each `/run-epic` run one
reconcile pass: it advances each story by at most one action, writes the status comment and ends. Taking an epic from
open to closed then means running the command again after every change: once a pull request opens, once it is clean,
once it merges and once the next story can start. Under `merge: auto`
([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)) the stories land without
a person, but outside a Claude Code cloud session's hourly check-in nothing runs the next pass, so a person who expects
the epic to finish on its own learns otherwise only when the first pass ends
([#776](https://github.com/NCodeGroup/project-template/issues/776)).

## Decision

1. **One question, once.** Before its first action, `/run-epic` asks how to run: one pass, as before, or autopilot. The
   question gives each answer's cost: one pass costs its reads and the actions it takes; autopilot keeps the session
   busy for as long as the epic runs, possibly days, every pass costs what one pass costs, and under every `merge`
   value but `merge: auto` it still stops each story at the merge recommendation until a person merges. It asks
   nothing after the answer, and an answer that names neither runs one pass.
2. **A word answers it up front.** `mode:pass` or `mode:autopilot` in the request answers the question, so a scheduled
   or delegated run never stops to ask. A worker, as
   [ADR-0079](0079-a-run-epic-worker-acts-once-a-person-confirms-the-run-in-its-session.md) describes, never asks, and
   a turn that a Claude Code cloud session's check-in, pull request event or worker message starts runs one pass,
   whatever its words.
3. **Autopilot repeats the pass.** It runs passes back to back in the session that asked for it, each the pass
   ADR-0078 decision 1 describes, within every bound of its decision 4. It keeps nothing between passes but the mode,
   so it can stop at any time and any later run picks up from GitHub, as ADR-0078 decision 2 says. It sleeps five
   minutes between passes, as `/run-issues` does between checks, and starts the next pass at once when a story the
   pass acted on changed its stage. It ends when the epic closes, or when every story left waits on a person: Stopped,
   at a merge recommendation under every `merge` value but `merge: auto`, behind a stopped line, on a plan a person
   continues, on a confirmation a person sends, or behind only such stories. It also ends after three passes in a row
   stop on a failed read, or when a pass stops for any other reason. It then reports each story left and what it
   waits on.

This amends ADR-0078 decision 1, under which each run was exactly one pass, and its first consequence: running an epic
is repeating one command, or answering autopilot once.

## Options considered

- Keep one pass per run, and leave repeating it to the person. Rejected: an epic under `merge: auto` still needs a
  person to type the command after every change, which is what an autopilot exists to avoid.
- Always run on autopilot. Rejected: it holds a session for days and spends a pass every five minutes, a cost a person
  must choose, and a person who runs a pass by hand to see where the epic stands wants one pass.
- A scheduled workflow or an external service that runs passes. Rejected: it needs a credential and an agent outside
  the session, while the pass already runs in a session a person started.
- A loop that keeps the epic's state between passes. Rejected for the reason ADR-0078 rejects a long-running loop:
  the state would die with its session.
- Ask once, and let a word answer up front (chosen): a person sees the cost before a long run starts, and a run nobody
  watches never waits on a question.

## Consequences

- An epic can run from open to closed from one command, for as long as its session lives and a story can move
  without a person.
- Every pass on autopilot costs what one pass costs, including the reads of a pass that finds nothing changed.
- Ending autopilot, by stopping its session or with the `autopilot: stop` label, loses nothing: the next run reads the
  same state from GitHub.
- Under `merge: person`, autopilot ends once the stories that can move are at their merge recommendations, and a
  later run carries on once a person merges.

## References

- [ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md): the epic runner is a bounded
  reconcile pass over state on GitHub.
- [ADR-0079](0079-a-run-epic-worker-acts-once-a-person-confirms-the-run-in-its-session.md): a run-epic worker acts
  once a person confirms the run in its session.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [#776](https://github.com/NCodeGroup/project-template/issues/776)
