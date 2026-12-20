# 0908. A person starts /plan-fable and /replan-fable to plan on Fable, and every other stage stays where ADR-0097 puts it

- **Status:** Accepted (amended by 0909 and 0922)
- **Date:** 2026-12-12
- **Amends:** 0097

## Context

[ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md) runs planning and re-planning on Opus and
every other stage on Sonnet, as
[ADR-0003](0003-agent-work-is-planned-on-a-frontier-model-and-executed-on-a-cheaper-one.md) has a frontier model plan
and a cheaper one execute. Claude Code also offers Fable, a model above Opus for the hardest and longest-running
tasks, selected with the alias `fable`, at a higher price per token and from a usage allowance that it uses up faster
than the other models (Claude Code's model configuration page and Anthropic's article on Fable models, read
2026-12-12). Most plans don't need it, and a person who wants it for the rare plan that does needs one way to ask for it
and no more than one.

A command's front matter names its model in Claude Code, so `model: fable` starts a local session on Fable. A cloud
session, or a session whose model a person changed, keeps its own, as ADR-0097 says of a command another command
follows. Fable is a Claude model, so Copilot's prompt files, skills and agents don't offer it.

## Decision

1. `/plan-fable` is a Claude Code command that plans any kind of work, a feature, a bug, a refactor, tests, a migration,
   performance work, security hardening or documentation, on Fable with `effort: high`, Fable's default, and writes
   `PLAN.md` in the plan format every planning command writes, in a worktree of its own.
2. `/replan-fable` is the same for one step: it re-plans a step marked `[?]` or `[!]` as `/replan-step` does, on Fable,
   for a step that `/orchestrate-plan` re-planned twice on Opus and that still comes back, or that needs a design Opus
   can't settle. It re-plans a step twice at most, and stops and asks after that, as `/replan-step` does after two on
   Opus.
3. Only a person starts them. No coordinating command runs either, `plan-issue` never chooses `/plan-fable` as a kind,
   and none of `run-issues`, `run-issues-all-in`, `address-feedback`, `run-feedback` and `run-epic` hands a stage to
   them.
4. Each opens by checking that the session runs on a Fable model, before it creates or enters a worktree: when the model
   ID the session's system prompt names doesn't contain `fable`, it stops and says to run `/model fable` and then the
   command again, and it goes on when the prompt names no model.
5. Fable judges and decides, and Sonnet does the legwork: a Fable run hands the reading that only gathers facts to
   Sonnet subagents, which answer with each fact's source and write what the work keeps to an untracked
   `PLAN-CONTEXT.md`. One run has one purpose, and a request of several pieces of work that stand alone is split, not
   planned whole.
6. The plan goes to the commands that already execute it: `/orchestrate-plan` executes each step on a Sonnet subagent
   and hands each re-plan to an Opus subagent, as ADR-0097 says, and `/review-plan-diff`, `/ship-plan` and
   `/finish-plan` run on Sonnet. No other command runs on Fable.
7. Copilot has neither command: they go to the Claude Code target alone.

## Options considered

- A `/plan-fable-<kind>` command for each kind of work, as `/plan-feature` and the others are. Rejected: the kinds
  differ in a paragraph of rules each, which one command holds, and a person who pays for Fable asks for deep thinking,
  not for a kind.
- A `model` argument on each `plan-*` command. Rejected: a command's front matter names one model, and a session can't
  switch its own.
- Fable for every planning command. Rejected: the cost of Fable falls on every plan, most of which Opus plans as well.
- Fable for every re-plan, inside `/orchestrate-plan`. Rejected: a re-plan changes one step of a plan that already
  holds the design, and most are settled on Opus, so Fable takes only the steps Opus didn't settle, started by a person.
- An agent on Fable that a Sonnet session starts and a runbook directs. Rejected as the only way: it takes a
  coordinating session for what a person can ask in one command, and the reading Sonnet does for a Fable run is
  the part of it that `/plan-fable` keeps, as subagents.
- Two commands on Fable, a person starting each, that reuse the executing, reviewing and landing commands (chosen).

## Consequences

- The command's size budget in `tests/command-size-budgets.json` holds the rules of every kind, which makes it about
  as large as the `plan-*` commands.
- A person who runs either from a session on another model is told to switch, instead of getting a plan from that
  model.
- A kind's rule lives twice, in the `plan-*` command of that kind and in `/plan-fable`, so a change to a rule is made in
  both. `/replan-fable` includes `/replan-step`'s text and has no second copy.
- A model alias moves to a newer model when Claude Code updates, so the commands follow the alias `fable`.
- A Fable run starts Sonnet subagents, so a session whose subagent tool is off does that reading itself, on Fable.

## References

- [ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md): planning runs on Opus and every other
  stage on Sonnet.
- [ADR-0003](0003-agent-work-is-planned-on-a-frontier-model-and-executed-on-a-cheaper-one.md): agent work is planned
  on a frontier model and executed on a cheaper one.
- Claude Code documentation: [model configuration](https://code.claude.com/docs/en/model-config).
