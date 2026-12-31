---
description: "Plan any work on the Fable model for the Sonnet executor to build (Claude Code only)"
argument-hint: "[What to build, fix, change or investigate, or an issue number]"
model: fable
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-fable/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-fable/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-fable/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-fable/fable-legwork.md`: every run
- `.claude/command-parts/plan-fable/plan-size.md`: every run
- `.claude/command-parts/plan-fable/research.md`: every run
- `.claude/command-parts/plan-fable/kind-feature.md`: when the work is a feature, alone or in a mix
- `.claude/command-parts/plan-fable/kind-bugfix.md`: when the work is a bug, alone or in a mix
- `.claude/command-parts/plan-fable/kind-refactor.md`: when the work is a refactor, alone or in a mix
- `.claude/command-parts/plan-fable/kind-tests.md`: when the work is tests, alone or in a mix
- `.claude/command-parts/plan-fable/kind-migration.md`: when the work is a migration, alone or in a mix
- `.claude/command-parts/plan-fable/kind-performance.md`: when the work is performance work, alone or in a mix
- `.claude/command-parts/plan-fable/kind-security.md`: when the work is security hardening, alone or in a mix
- `.claude/command-parts/plan-fable/kind-docs.md`: when the work is documentation, alone or in a mix
- `.claude/command-parts/plan-fable/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-fable/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-fable/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-fable/template-feedback.md`: before your final reply

This command plans on Fable, the model for the hardest planning, which a person starts on purpose because it costs the most, from a session on any model. Planning is the only stage that runs on Fable: executing, reviewing and landing stay on Sonnet, as ADR-0097 in `docs/decisions/project-template/` and ADR-0908 say. When your system prompt names more than one model ID, such as one the session is configured for and one that serves it, the one that decides below is the model serving this session, read through the harness's own call for it where the prompt names one, never the one it is only configured for. An answer of that call that names no serving model is no answer yet, and neither is one the turn's first tool call gives, whatever it names, since the harness can still hold the model of the turn before: make one other tool call, such as `git rev-parse --show-toplevel`, then read that call once more. When your system prompt names one model alone, or says which of several serves you, and that isn't the one this second answer names, the two disagree and you can't tell (ADR-0954). When you still can't tell which serves you, coordinate, as the third case below says, since a subagent on Fable plans either way. Before anything else, before the section below sets up a worktree, find which of these three you are, in this order, and act as it says, as ADR-0909 says:

- **The Fable planner a session started.** When the task that started you says you are this command's Fable planner, a session on another model started you as a subagent: skip the worktree section below, which that session ran, and work only in the plan's folder the task names, starting every command with `Set-Location -LiteralPath '<that folder>';` and giving file tools absolute paths. Read `PLAN-CONTEXT.md` there first. When you follow `replan-fable`, skip each sync this paragraph names: the branch of a plan being re-planned holds commits of its own, that command's worktree section has no sync, and `ship-plan` merges the default branch in when it must. Otherwise bring the plan's branch up to the default branch, as the worktree section's first sync says, before you design or build any prototype, and when that moves it, check again each fact of that file that rests on a file `git diff --name-only "HEAD@{1}" HEAD` lists, and the next free decision-record number, which a remote branch, an open pull request or the plan snapshot on another issue can claim too; where this command has a size check, that session made its Sonnet estimate already, so size the plan yourself first, as that check says for the Fable planner. Then do the planning the `## Task` section asks for, bring the plan's branch up to the default branch again right before you write `PLAN.md`, as the worktree section's last sync says, with `git fetch origin`, its `<default>` lookup and `git merge --ff-only <default>` run in the plan's folder, and write `PLAN.md`, opening other files only when `PLAN-CONTEXT.md` isn't enough. You can't start subagents of your own, so do yourself the reading the legwork paragraph hands to subagents, and only what `PLAN-CONTEXT.md` lacks. Where this command says to ask me, stop and return the question in your report instead. To get a text right that the plan fixes, you may write and run code and apply your steps in a scratch clone of your own outside the repository, deleted afterwards. Leave to that session the dry run that counts, every commit of the plan's branch, every post to GitHub, every board move and the Problems and Lessons From This Run section, and end your report with what you changed in `PLAN.md`, its step list, the open risks and each item that section would file.
- **A session on Fable.** Otherwise, when the model ID your system prompt names contains `fable`, or your system prompt names no model, you are the planner: go on as below, and hand the legwork to Sonnet subagents as it says.
- **A session on another model.** Otherwise, when the model ID your system prompt names doesn't contain `fable`, as in a cloud session or a session whose `/model` was changed, which keeps its own model whatever this command's front matter names, don't stop, and don't plan on your own model: you coordinate, and one subagent on Fable plans. Run the worktree section below, then the legwork paragraph, having Sonnet subagents write `PLAN-CONTEXT.md` as it says, with the request's issue text when it names an issue, then the Sonnet estimate of the size check, where this command has one, and when the work doesn't fit, stop as that check says, starting no planner. Then start the planner with the Agent tool, `subagent_type: general-purpose`, `model: fable` and `effort: high`, and give it in its task: that it is this command's Fable planner; the absolute path of the plan's folder; this command's installed file to read and follow as the first case above says, `.claude/commands/plan-fable.md` or `.claude/commands/replan-fable.md` in the repository, whichever you follow, or the same file under `~/.claude/commands/` when the repository has none, with each part its list names whose case applies, whole, from the folder its note names; the request this command was given, word for word; and, where this command has a size check, that it sizes the plan first and reports the split when the plan won't fit, as that check says. When it returns a question, ask me, and send my answer to the same subagent with SendMessage. When it reports that the plan doesn't fit, make no dry run, commit or snapshot: post what it produced and remove the worktree, as the size check says. When it reports, do yourself each part this command gives that it left to you, as the command says: try each step it wrote or changed in a dry-run copy, and send each that fails there to the planner with SendMessage, with the failing output, for it to correct `PLAN.md` before you try the step again, then make the commits, posts and board moves, give your reply and file the Problems and Lessons From This Run items, the planner's with your own. When the Agent tool refuses `model: fable`, or the subagent fails because the model isn't available, stop and say that Fable isn't available to this session: never plan on another model instead.

**The case holds for one turn.** The front matter's `model: fable` serves the turn this command starts in, and a later turn of a local session, such as one that a subagent's completion notice or my answer starts, can be served by the session's own model. So a session that took the second case reads the serving model again, as above, right before it designs and once more right before it writes `PLAN.md`. When the model is no longer Fable, or you can't tell which it is although your system prompt names one, take the third case from there: write each decision already reached, with its reasons, into `PLAN-CONTEXT.md`, then start the planner, and design and write nothing yourself.

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-fable/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-fable/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Plan this work for a smaller model to implement. It can be a feature, a bug, a refactor, tests, a migration, performance work, security hardening or documentation:

$ARGUMENTS

Spend the thinking on what the executor can't do: the design, what could break, and the order of the steps. `/orchestrate-plan` runs each step on a Sonnet subagent that decides nothing the plan leaves open.

The text of this section is in `.claude/command-parts/plan-fable/fable-legwork.md`: read that part every run.

The text of this section is in `.claude/command-parts/plan-fable/plan-size.md`: read that part every run.

Research first, then design:

The text of this section is in `.claude/command-parts/plan-fable/research.md`: read that part every run.

## Kind Rules

### A Feature

The text of this section is in `.claude/command-parts/plan-fable/kind-feature.md`: read that part when the work is a feature, alone or in a mix.

### A Bug

The text of this section is in `.claude/command-parts/plan-fable/kind-bugfix.md`: read that part when the work is a bug, alone or in a mix.

### A Refactor

The text of this section is in `.claude/command-parts/plan-fable/kind-refactor.md`: read that part when the work is a refactor, alone or in a mix.

### Tests

The text of this section is in `.claude/command-parts/plan-fable/kind-tests.md`: read that part when the work is tests, alone or in a mix.

### A Migration

The text of this section is in `.claude/command-parts/plan-fable/kind-migration.md`: read that part when the work is a migration, alone or in a mix.

### Performance

The text of this section is in `.claude/command-parts/plan-fable/kind-performance.md`: read that part when the work is performance work, alone or in a mix.

### Security Hardening

The text of this section is in `.claude/command-parts/plan-fable/kind-security.md`: read that part when the work is security hardening, alone or in a mix.

### Documentation

The text of this section is in `.claude/command-parts/plan-fable/kind-docs.md`: read that part when the work is documentation, alone or in a mix.

The text of this section is in `.claude/command-parts/plan-fable/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-fable/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-fable/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-fable/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-fable/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-fable/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-fable/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-fable/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-fable/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-fable/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-fable/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-fable/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-fable/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-fable/template-feedback.md`: read that part before your final reply.
