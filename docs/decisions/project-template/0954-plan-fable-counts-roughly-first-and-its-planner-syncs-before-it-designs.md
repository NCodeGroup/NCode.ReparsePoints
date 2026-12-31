# 0954. /plan-fable counts roughly before the legwork, and its planner syncs before it designs

- **Status:** Accepted (amended by 0977)
- **Date:** 2026-12-27
- **Amends:** 0909 and 0922

## Context

[ADR-0922](0922-plan-fable-sizes-the-work-before-fable-designs-it-and-keeps-a-stopped-runs-design-on-the-issue.md) has a
Sonnet subagent estimate the plan's length once the facts are gathered, and stops the run when the estimate passes the
limit. The runs since then showed where that falls short:

- An estimate of 55,000 to 80,000 characters stopped a plan that came out at 50,000.
- A story far past the limit still paid for the whole legwork, and, in a session on Fable, for Fable reading it.
- For a bug whose cause isn't known, the facts name no file to count, and tables of measured values went uncounted.
- A session on Fable that the estimate stopped had decisions to keep, and no text said whether it posts them.

[ADR-0909](0909-a-session-on-any-model-starts-plan-fable-which-hands-the-planning-to-a-subagent-on-fable.md) has a
session find which model serves it and hand the planning to a subagent on Fable. The harness's call can name the model
of the turn before, and the planner synced its branch only right before it wrote the plan, so it designed on a stale
base.

## Decision

1. **A rough count comes before the legwork.** One Sonnet subagent counts from the request's text and the sizes of the
   files it names. Only a request whose lowest count passes the limit stops there.
2. **The estimate is a range, and only its low end stops the run.** A range that straddles the limit is uncertain, and
   the planner's own sizing decides. A table or list of measured values the change can move counts at its whole length.
   This replaces the stop on a single number in ADR-0922 decision 1.
3. **A work whose cause isn't known is sized from the design note.** The estimate then says `cause unknown` and stops
   nothing. The planner writes a note of its design into `PLAN-CONTEXT.md` once it knows the cause and sizes the plan
   from it before it writes a step.
4. **A stopped run posts what it decided.** A run that any size check stops posts each decision it reached and each
   gathered fact the split's stories need as an `Autopilot: Fable report`, before it removes the worktree. A run that
   reached no decision and gathered no fact posts nothing.
5. **Model reads that disagree mean the session can't tell.** A read made as the turn's first tool call is no answer
   yet, whatever it names. When the harness's call and the system prompt name different models after that, the session
   coordinates.
6. **The planner syncs before it designs.** It brings the branch up to the default branch right after it reads
   `PLAN-CONTEXT.md`, checks again each fact that came from the old base, the next free decision-record number among
   them, and syncs again before it writes `PLAN.md`.
7. **The planner may run its own code.** It can write, run and try its steps in a scratch clone of its own. The
   session's dry run is still the one that counts.

## Options considered

- Ask the person whether to lift the limit when the range straddles it. Rejected: the planner's own sizing answers it.
- Drop the Sonnet estimate and size on Fable alone. Rejected: ADR-0922's reason holds, a clear case is cheap to stop.
- Trust the harness's call over the system prompt. Rejected: either can be a turn behind, and a session that coordinates
  plans on Fable either way.
- A rough count, a range, a design note and an early sync (chosen).

## Consequences

- A story far past the limit costs one subagent. A story near it costs a planner's sizing, never a false stop.
- An issue can gain a report from a run that never started a Fable planner. `/decompose-issue` reads it as any other.

## References

- [ADR-0909](0909-a-session-on-any-model-starts-plan-fable-which-hands-the-planning-to-a-subagent-on-fable.md): a
  session on any model starts `/plan-fable`, which hands the planning to a subagent on Fable.
- [ADR-0922](0922-plan-fable-sizes-the-work-before-fable-designs-it-and-keeps-a-stopped-runs-design-on-the-issue.md):
  `/plan-fable` sizes the work before Fable designs it.
- [NCodeGroup/project-template#1884](https://github.com/NCodeGroup/project-template/issues/1884) and
  [NCodeGroup/project-template#1920](https://github.com/NCodeGroup/project-template/issues/1920)
