---
description: "Re-plan a PLAN.md step the executor escalated ([?]) or failed ([!]), then hand it back"
argument-hint: "[Step number, plus the error or escalation note if you have it; the plan's worktree name when several are open]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/replan-step/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/replan-step/steps-1.md`: every run
- `.claude/command-parts/replan-step/dry-run.md`: every run
- `.claude/command-parts/replan-step/steps-2.md`: every run
- `.claude/command-parts/replan-step/protected-paths.md`: when a step's brief says its step edits no protected path
- `.claude/command-parts/replan-step/template-feedback.md`: before your final reply

## Work in the plan's worktree

Each plan lives in its own git worktree, so several Claude Code sessions can work on different plans on this machine at once. Before anything else, move this session to the plan:

1. Run `git rev-parse --show-toplevel`. If the path contains `/.claude/worktrees/` and has a `PLAN.md`, this session is in the plan's worktree: go on with the task.
2. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
3. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. Switch into a chosen worktree with the `EnterWorktree` tool and its `path`. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, the plan's folder is the repository root: run every command there, Done-when commands included. In a worktree, never edit files or run git in the main checkout. When you delegate to a subagent, give it the folder's absolute path and tell it to work only there.

## Task

A step of `PLAN.md` came back from the executor: it escalated the step (marked `[?]` with an `- Escalation:` note) or failed it (marked `[!]`), or it passed its check but the coordinator found an edit in its diff that its Change doesn't ask for, or texts, in its Files or outside them, that its work makes stale and its Change misses, which the details below name.

Step and details (may be empty): $ARGUMENTS
If that is empty, take the first step marked `[?]` or `[!]`.

You are the planner. Do the deep reasoning the executor must not do, then hand the step back for execution. Before anything below changes a file or posts a comment, make item 8's count of this step's earlier re-plans, and when it calls for a stop, stop there, as item 8 says, before you rewrite anything. The plan format, whose rules for a step's size, files, Done-when and time and for the dry run this command applies, is in plan-issue's text: its `## Output: PLAN.md for the executor model` section, in the `plan-format-*.md` parts under `.claude/command-parts/plan-issue/`, or the `references/plan-format-*.md` parts beside `.github/skills/plan-issue/SKILL.md`.

The text of this section is in `.claude/command-parts/replan-step/steps-1.md`: read that part every run.

The text of this section is in `.claude/command-parts/replan-step/dry-run.md`: read that part every run.

The text of this section is in `.claude/command-parts/replan-step/steps-2.md`: read that part every run.

## Protected Paths

The text of this section is in `.claude/command-parts/replan-step/protected-paths.md`: read that part when a step's brief says its step edits no protected path.

The text of this section is in `.claude/command-parts/replan-step/template-feedback.md`: read that part before your final reply.
