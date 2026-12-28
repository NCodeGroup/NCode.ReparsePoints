# 0922. /plan-fable sizes the work before Fable designs it, and keeps a stopped run's design on the issue

- **Status:** Accepted (amended by 0954)
- **Date:** 2026-12-18
- **Amends:** 0908, 0909

## Context

[ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md) has `/plan-fable` plan any kind of
work on Fable, the model that costs the most, while Sonnet subagents gather the facts into `PLAN-CONTEXT.md`, and has a
request of several pieces of work split instead of planned whole.
[ADR-0909](0909-a-session-on-any-model-starts-plan-fable-which-hands-the-planning-to-a-subagent-on-fable.md) has a
session on another model gather those facts and hand the planning to one subagent on Fable. The plan format holds
`PLAN.md` to 65,000 characters, so its snapshot fits one GitHub comment, and has a planner whose plan would be longer
write no plan and name the split instead.

A planner that estimates the plan's length only once it has designed the work learns that the plan won't fit after it
has spent the run: a Fable planner can design a whole story, build it as a prototype and run its tests before it finds
the plan past the limit and stops with no plan. A design and a prototype kept only in the session's scratch space don't
outlive the session, so the split's first story, a `Record decisions` task, makes the same decisions again on a second
Fable run. A plan's length follows from facts the legwork already gathers: the files the work creates and changes, its
tests, documents and decision records, the packages it spans and the texts a plan copies whole.

## Decision

1. Once `PLAN-CONTEXT.md` is written, and before any Fable planning, a Sonnet subagent estimates from its facts the
   plan's length and number of steps and writes the estimate into `PLAN-CONTEXT.md`. When the estimate passes the plan
   format's limit on `PLAN.md`, or the work both writes decision records and changes code in more than one package or
   project, the run stops before Fable designs anything: it starts no Fable planner, writes no `PLAN.md`, removes the
   worktree it set up and names the split, such as `/decompose-issue` with a `Record decisions` task first. An
   estimate that couldn't be made stops the run too: it never counts as one that fits.
2. The Fable planner, and a session on Fable, size the plan again themselves right after reading `PLAN-CONTEXT.md`,
   before they design in detail or build any prototype. When the plan won't fit, then or later, they stop and report
   the split, each decision reached, with its reasons, and the folder and base commit of any prototype.
3. A run that stops for size once the Fable planning has started keeps what it produced on the request's issue: the
   session posts the report, and the patch of any prototype, in comments that start with `Autopilot: Fable report`,
   each within 65,000 characters, the patch's naming the commit it applies to, and reads each back. Without an issue,
   or when a post fails, the report is in the reply and the patch in a file outside the repository.
4. `/decompose-issue` takes the decisions such a report records as made: its `Record decisions` task lists each with
   the comment that holds it, to be written down as it stands, so `plan-issue` plans that task and no second Fable run
   decides it again.
5. `/replan-fable` re-plans one step of a plan that fits already, and has no size check.

## Options considered

- Leave the size to the plan format's limit alone. Rejected: the planner learns the plan's length only once it has
  spent the run.
- Have only the Fable planner estimate the length, first. Rejected as the only check: a Sonnet estimate from the facts
  already gathered stops an oversized story before any Fable run starts, and the planner's own estimate stays as a
  second check, for what those facts didn't show.
- Keep a stopped run's design in `PLAN-CONTEXT.md` or in the worktree. Rejected: both are untracked scratch that the
  worktree's removal loses, while the issue is what `/decompose-issue` and the next planning run read.
- A Sonnet estimate before the run, the planner's own estimate before it designs, and a stopped run's report on the
  issue (chosen).

## Consequences

- A story too large for one plan costs minutes of Sonnet instead of a Fable run.
- The estimate can be wrong either way: a story it passes can still stop the planner, which then reports and posts
  what it has, and a story it stops may be split where one plan would have held it.
- An issue gains `Autopilot: Fable report` comments when a run stops for size, and `/decompose-issue` reads them.
- `/plan-fable`'s copies grow by the size check, and their size budgets with them.

## References

- [ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md): a person starts `/plan-fable` and
  `/replan-fable` to plan on Fable.
- [ADR-0909](0909-a-session-on-any-model-starts-plan-fable-which-hands-the-planning-to-a-subagent-on-fable.md): a
  session on any model starts `/plan-fable`, which hands the planning to a subagent on Fable.
