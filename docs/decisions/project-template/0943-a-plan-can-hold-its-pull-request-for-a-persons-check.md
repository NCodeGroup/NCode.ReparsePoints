# 0943. A plan can hold its pull request for a person's check

- **Status:** Accepted
- **Date:** 2026-12-25
- **Amends:** 0065

## Context

An issue can make a person's check part of its acceptance before the merge, such as running the built product by hand.
Under `merge: auto`
([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)), such a pull request is
clean like any other, so a run marks it ready and turns on auto-merge, and the check never happens. The `needs-person`
label covers only an issue whose whole work needs a person, and an action listed for after the merge comes too late.

## Decision

1. **A plan names the check.** Where an issue's acceptance needs a person to check something before the merge, the plan's
   Decisions have one line per check, `- Hold: <what the person checks>`. No other plan has one.
2. **The description carries it.** `/ship-plan` writes each of those lines into the pull request's description as
   `Hold: <what the person checks>`, on a line of its own right before the `Release:` line, or before the first of the
   closing lines when there is none. Under `integrate: direct` no pull request can wait, so `/ship-plan` stops and names
   the check. It opens the pull request of such a plan as a draft.
3. **A run never lands it.** This adds to ADR-0065 decision 4: a pull request whose description has a `Hold:` line isn't
   clean, whatever its checks say. The run recommends the merge as under `merge: person`, leaves the pull request a
   draft and posts one notice that quotes each `Hold:` line. The person makes the check, marks the pull request ready
   and merges it. A description that can't be read lands nothing at that check.
4. **An epic shows the wait.** `/run-epic` shows such a story, once it is clean, as waiting on `my check before the
   merge`, which counts as waiting on a person.
5. A pull request without the line lands as before.

## Options considered

- Hold the whole landing for a person (chosen).
- A confirmation comment the landing check waits for, after which the run merges. Rejected: the run and the maintainer
  can share one login, so it needs rules on which comment counts, and for which commit.
- A label on the pull request. Rejected: anyone with triage rights can remove it, and it doesn't say what to check.

## Consequences

- The person who makes the check also merges, so no protocol says when a check is done.
- A hold a plan adds without need costs one merge by hand.

## References

- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [NCodeGroup/project-template#1752](https://github.com/NCodeGroup/project-template/issues/1752)
