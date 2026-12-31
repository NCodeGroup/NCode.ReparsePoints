---
description: "Re-plan a failed or escalated PLAN.md step on Fable (Claude Code only)"
argument-hint: "[Step number, plus the error or escalation note if you have it; the plan's worktree name when several are open]"
model: fable
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/replan-fable/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/replan-fable/fable-legwork.md`: every run
- `.claude/command-parts/replan-fable/steps-1.md`: every run
- `.claude/command-parts/replan-fable/dry-run.md`: every run
- `.claude/command-parts/replan-fable/steps-2.md`: every run
- `.claude/command-parts/replan-fable/protected-paths.md`: when a step's brief says its step edits no protected path
- `.claude/command-parts/replan-fable/template-feedback.md`: before your final reply

This command plans on Fable, the model for the hardest planning, which a person starts on purpose because it costs the most, from a session on any model. Planning is the only stage that runs on Fable: executing, reviewing and landing stay on Sonnet, as ADR-0097 in `docs/decisions/project-template/` and ADR-0908 say. When your system prompt names more than one model ID, such as one the session is configured for and one that serves it, the one that decides below is the model serving this session, read through the harness's own call for it where the prompt names one, never the one it is only configured for. An answer of that call that names no serving model is no answer yet, and neither is one the turn's first tool call gives, whatever it names, since the harness can still hold the model of the turn before: make one other tool call, such as `git rev-parse --show-toplevel`, then read that call once more. When your system prompt names one model alone, or says which of several serves you, and that isn't the one this second answer names, the two disagree and you can't tell (ADR-0954). When you still can't tell which serves you, coordinate, as the third case below says, since a subagent on Fable plans either way. Before anything else, before the section below sets up a worktree, find which of these three you are, in this order, and act as it says, as ADR-0909 says:

- **The Fable planner a session started.** When the task that started you says you are this command's Fable planner, a session on another model started you as a subagent: skip the worktree section below, which that session ran, and work only in the plan's folder the task names, starting every command with `Set-Location -LiteralPath '<that folder>';` and giving file tools absolute paths. Read `PLAN-CONTEXT.md` there first. When you follow `replan-fable`, skip each sync this paragraph names: the branch of a plan being re-planned holds commits of its own, that command's worktree section has no sync, and `ship-plan` merges the default branch in when it must. Otherwise bring the plan's branch up to the default branch, as the worktree section's first sync says, before you design or build any prototype, and when that moves it, check again each fact of that file that rests on a file `git diff --name-only "HEAD@{1}" HEAD` lists, and the next free decision-record number, which a remote branch, an open pull request or the plan snapshot on another issue can claim too; where this command has a size check, that session made its Sonnet estimate already, so size the plan yourself first, as that check says for the Fable planner. Then do the planning the `## Task` section asks for, bring the plan's branch up to the default branch again right before you write `PLAN.md`, as the worktree section's last sync says, with `git fetch origin`, its `<default>` lookup and `git merge --ff-only <default>` run in the plan's folder, and write `PLAN.md`, opening other files only when `PLAN-CONTEXT.md` isn't enough. You can't start subagents of your own, so do yourself the reading the legwork paragraph hands to subagents, and only what `PLAN-CONTEXT.md` lacks. Where this command says to ask me, stop and return the question in your report instead. To get a text right that the plan fixes, you may write and run code and apply your steps in a scratch clone of your own outside the repository, deleted afterwards. Leave to that session the dry run that counts, every commit of the plan's branch, every post to GitHub, every board move and the Problems and Lessons From This Run section, and end your report with what you changed in `PLAN.md`, its step list, the open risks and each item that section would file.
- **A session on Fable.** Otherwise, when the model ID your system prompt names contains `fable`, or your system prompt names no model, you are the planner: go on as below, and hand the legwork to Sonnet subagents as it says.
- **A session on another model.** Otherwise, when the model ID your system prompt names doesn't contain `fable`, as in a cloud session or a session whose `/model` was changed, which keeps its own model whatever this command's front matter names, don't stop, and don't plan on your own model: you coordinate, and one subagent on Fable plans. Run the worktree section below, then the legwork paragraph, having Sonnet subagents write `PLAN-CONTEXT.md` as it says, with the request's issue text when it names an issue, then the Sonnet estimate of the size check, where this command has one, and when the work doesn't fit, stop as that check says, starting no planner. Then start the planner with the Agent tool, `subagent_type: general-purpose`, `model: fable` and `effort: high`, and give it in its task: that it is this command's Fable planner; the absolute path of the plan's folder; this command's installed file to read and follow as the first case above says, `.claude/commands/plan-fable.md` or `.claude/commands/replan-fable.md` in the repository, whichever you follow, or the same file under `~/.claude/commands/` when the repository has none, with each part its list names whose case applies, whole, from the folder its note names; the request this command was given, word for word; and, where this command has a size check, that it sizes the plan first and reports the split when the plan won't fit, as that check says. When it returns a question, ask me, and send my answer to the same subagent with SendMessage. When it reports that the plan doesn't fit, make no dry run, commit or snapshot: post what it produced and remove the worktree, as the size check says. When it reports, do yourself each part this command gives that it left to you, as the command says: try each step it wrote or changed in a dry-run copy, and send each that fails there to the planner with SendMessage, with the failing output, for it to correct `PLAN.md` before you try the step again, then make the commits, posts and board moves, give your reply and file the Problems and Lessons From This Run items, the planner's with your own. When the Agent tool refuses `model: fable`, or the subagent fails because the model isn't available, stop and say that Fable isn't available to this session: never plan on another model instead.

**The case holds for one turn.** The front matter's `model: fable` serves the turn this command starts in, and a later turn of a local session, such as one that a subagent's completion notice or my answer starts, can be served by the session's own model. So a session that took the second case reads the serving model again, as above, right before it designs and once more right before it writes `PLAN.md`. When the model is no longer Fable, or you can't tell which it is although your system prompt names one, take the third case from there: write each decision already reached, with its reasons, into `PLAN-CONTEXT.md`, then start the planner, and design and write nothing yourself.

## Work in the plan's worktree

Each plan lives in its own git worktree, so several Claude Code sessions can work on different plans on this machine at once. Before anything else, move this session to the plan:

1. Run `git rev-parse --show-toplevel`. If the path contains `/.claude/worktrees/` and has a `PLAN.md`, this session is in the plan's worktree: go on with the task.
2. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
3. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. Switch into a chosen worktree with the `EnterWorktree` tool and its `path`. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, the plan's folder is the repository root: run every command there, Done-when commands included. In a worktree, never edit files or run git in the main checkout. When you delegate to a subagent, give it the folder's absolute path and tell it to work only there.

## Task

Use this when `/orchestrate-plan` re-planned a step on Opus twice and it still comes back marked `[?]` or `[!]`, or when the step needs a design Opus can't settle. It re-plans that one step on Fable, as `/replan-step` does.

This is the re-plan a step goes to after two on Opus, so the limit in the last item below, the one that stops and asks instead of re-planning a third time, reads four, not two: stop and ask me when the plan's branch holds four `Re-plan step N` commits or Decisions lines for this step, counted as that item counts them, the two on Opus and two on Fable.

The text of this section is in `.claude/command-parts/replan-fable/fable-legwork.md`: read that part every run.

For a step, the legwork is its evidence: the failing output of its Done-when command, the escalation note, and what each earlier `Re-plan step <N>` commit changed, from `git log --grep "Re-plan step <N>" "origin/<default>..HEAD"`, where `<default>` is the `default` value `pwsh -NoProfile -File .template/Get-PlanState.ps1` prints.

A step of `PLAN.md` came back from the executor: it escalated the step (marked `[?]` with an `- Escalation:` note) or failed it (marked `[!]`), or it passed its check but the coordinator found an edit in its diff that its Change doesn't ask for, or texts, in its Files or outside them, that its work makes stale and its Change misses, which the details below name.

Step and details (may be empty): $ARGUMENTS
If that is empty, take the first step marked `[?]` or `[!]`.

You are the planner. Do the deep reasoning the executor must not do, then hand the step back for execution. Before anything below changes a file or posts a comment, make item 8's count of this step's earlier re-plans, and when it calls for a stop, stop there, as item 8 says, before you rewrite anything. The plan format, whose rules for a step's size, files, Done-when and time and for the dry run this command applies, is in plan-issue's text: its `## Output: PLAN.md for the executor model` section, in the `plan-format-*.md` parts under `.claude/command-parts/plan-issue/`, or the `references/plan-format-*.md` parts beside `.github/skills/plan-issue/SKILL.md`.

The text of this section is in `.claude/command-parts/replan-fable/steps-1.md`: read that part every run.

The text of this section is in `.claude/command-parts/replan-fable/dry-run.md`: read that part every run.

The text of this section is in `.claude/command-parts/replan-fable/steps-2.md`: read that part every run.

## Protected Paths

The text of this section is in `.claude/command-parts/replan-fable/protected-paths.md`: read that part when a step's brief says its step edits no protected path.

The text of this section is in `.claude/command-parts/replan-fable/template-feedback.md`: read that part before your final reply.
