# 0097. Planning runs on Opus and every other stage on Sonnet

- **Status:** Accepted (amended by 0908 and 0947)
- **Date:** 2026-12-06
- **Amends:** 0003

## Context

The workflow commands name a model for each stage: in Claude Code, a command's front matter says `model: opus` or
`model: sonnet`, and the `plan-executor` subagent is pinned to Sonnet; in Copilot, each prompt file and agent names
its model. That choice holds only where the tool reads it. A command that another command follows in the same
session runs on that session's model, whatever its own front matter says. A Claude Code cloud session that
`create_session` starts without a `model` takes the model of the session that started it. Copilot Chat's
`runSubagent` tool runs a subagent on the session's model unless it names an agent whose file names another, and a
Copilot CLI skill runs on the session's model and can't switch it. So a stage can run on a model nobody chose for
it, such as a coordinating run that lands a plan on Opus, or one that plans on Sonnet.

Planning and re-planning decide the design, which a step's executor can't, and gain the most from the strongest
model. Executing steps, reviewing a diff against its plan, landing, finishing, answering feedback and coordinating
the other stages follow written instructions and checks, and Sonnet does them well at a lower cost.

## Decision

1. Planning and re-planning run on Opus: `plan-issue`, the `plan-*` commands, `replan-step`, `handoff-plan` and
   `triage-issues`, and the analyst commands a person runs, such as `decompose-issue` and `analyze-decision`.
2. Every other stage runs on Sonnet: executing steps, `review-plan-diff`, `review-code`, `ship-plan`, `finish-plan`,
   `continue-plan`, `address-feedback`, and the coordinating commands `orchestrate-plan`, `run-issues`,
   `run-issues-all-in`, `run-feedback` and `run-epic`, whose front matter and prompt files name Sonnet.
3. A coordinating command hands each stage to a subagent that names the stage's model: in Claude Code, the Agent
   tool with the `model` the stage's command names; in Copilot Chat's Local session, `runSubagent` with the Planner,
   Reviewer or Runner agent; in Copilot CLI and Copilot Chat's Copilot session target, the `planning-stage` or
   `workflow-stage` custom agent. `orchestrate-plan` hands each re-plan to a planning subagent the same way.
4. A command that starts subagents of its own, `orchestrate-plan`, `address-feedback`, `run-feedback`, `run-issues`
   and `run-issues-all-in`, runs in the coordinating session, because a subagent can't start subagents. That session
   runs on Sonnet, which is the model these commands want.
5. Each coordinating command opens by saying to run it on Sonnet, because a session can't switch its own model.
   `run-epic` starts each cloud worker with `model` `sonnet`.
6. Where a session can't hand a stage to the agent that names its model, the command stops before the stage and
   says which model it wants, rather than running it on the session's model.
7. Copilot's cloud agent works on an issue in a session on Sonnet, and hands a planning stage to the
   `planning-stage` agent where it can hand work to a custom agent.

## Options considered

- Everything on Opus. Rejected: the stages that follow written instructions cost several times as much and gain
  little, and the executors already run on Sonnet.
- Everything on the session's model. Rejected: the model then depends on whichever session started the run, which
  nobody chose for the stage.
- A person switches the model before each stage. Rejected: an autopilot run such as `run-issues` asks nothing after
  its start.
- Each stage in a subagent or agent that names its model, and the coordinating session on Sonnet (chosen): every
  stage runs on its model in every tool, and a stage that can't stops and says so.

## Consequences

- A Copilot CLI session selects Sonnet with `/model` before it runs a coordinating command, since a skill can't
  name a model.
- Each re-plan in `orchestrate-plan` starts a subagent, which reads `PLAN.md` again.
- A session whose subagent tool is off stops at the first stage that needs another model.
- The installer writes the Copilot Runner and Hybrid Runner agents and the `planning-stage` and `workflow-stage`
  agents; `-CliPlanningModel` and `-CliStageModel` choose the latter two's models.
- A run that meets a stage on a model this record doesn't give it files that as a problem with the shipped text, as
  [ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md) says.

## References

- [ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md): every command files the
  problems and lessons of its run as issues, such as a stage that ran on a model the text didn't name.
