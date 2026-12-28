# 0909. A session on any model starts /plan-fable and /replan-fable, which hand the planning to a subagent on Fable

- **Status:** Accepted (amended by 0922 and 0954)
- **Date:** 2026-12-12
- **Amends:** 0908

## Context

[ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md) has `/plan-fable` and `/replan-fable`
check the model first and stop, saying to run `/model fable`, in a session whose system prompt names another model. A
command's `model: fable` starts a local session on Fable, but a cloud session, or one whose `/model` a person changed,
keeps its own model, so in such a session each command only told the person to switch: the one person who may start
a Fable run had to leave the session they were in, change its model and ask again. Planning is the only stage that
runs on Fable, and every other stage runs on Sonnet or Opus
([ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md)), so a session on another model can do
everything but the planning itself. Claude Code's Agent tool starts a subagent on a model the call names, `fable`
among them, from a session on any model ([subagents](https://code.claude.com/docs/en/sub-agents)). A subagent can't
start subagents of its own and can't ask the person a question.

## Decision

1. In a session whose system prompt names a model other than Fable, `/plan-fable` and `/replan-fable` don't stop.
   The session coordinates: it runs the command's worktree section and its legwork, the Sonnet subagents that write
   `PLAN-CONTEXT.md`, then starts one planner with the Agent tool, `subagent_type: general-purpose`, `model: fable`
   and `effort: high`, which reads the command's installed file and plans as it says.
2. The planner writes `PLAN.md` from `PLAN-CONTEXT.md`, and reads more itself only where that isn't enough, since it
   can't start subagents. It returns each question the command would ask the person, which the session asks and
   answers back with SendMessage.
3. The session does every other part of the command: each try of a step in a dry-run copy, sending each step that
   fails there back to the planner to correct, every commit, post to GitHub and board move, its reply and the
   Problems and Lessons From This Run section.
4. A session on Fable, or one whose system prompt names no model, plans itself, as ADR-0908 says.
5. When the Agent tool refuses `model: fable`, or the subagent fails for want of the model, the session stops and says
   so: it never plans on another model instead.
6. Only a person starts either command, as ADR-0908 decision 3 says: no coordinating command runs them.

## Options considered

- Keep the stop (ADR-0908 decision 4). Rejected: in a cloud session, where a command's model never applies, the
  command did nothing but ask the person to switch.
- Have the session on another model plan itself. Rejected: the person asked for Fable, and a plan on a weaker model
  is the wrong answer to that request.
- Have the subagent on Fable run the whole command. Rejected: the dry run, the posts and the commits are legwork that
  costs Fable's allowance and needs no judgement, and the subagent can't start the Sonnet subagents the legwork
  paragraph names or ask the person a question.
- A coordinating session that does the legwork and the mechanics, and one subagent on Fable that designs (chosen).

## Consequences

- `/plan-fable` and `/replan-fable` work from a session on any model, in Claude Code locally and in the cloud.
- A Fable run started this way reads less than one in a session on Fable, since the session gathers the facts first.
- The planner's questions and the dry run's failures travel through the session, so a question costs a message to
  the planner and back.
- A session whose Agent tool can't name `fable` stops, as one without Fable did under ADR-0908.

## References

- [ADR-0908](0908-a-person-starts-plan-fable-and-replan-fable-to-plan-on-fable.md): a person starts `/plan-fable` and
  `/replan-fable` to plan on Fable.
- [ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md): planning runs on Opus and every other
  stage on Sonnet.
- Claude Code documentation: [subagents](https://code.claude.com/docs/en/sub-agents).
