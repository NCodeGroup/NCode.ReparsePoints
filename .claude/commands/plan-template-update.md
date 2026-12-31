---
description: "Plan this project's update to a newer version of its project template, from a trial run of the update"
argument-hint: "[Optional template version, such as v0.14.0, and any answers to change]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-template-update/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-template-update/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-template-update/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/template-update-trial.md`: every run
- `.claude/command-parts/plan-template-update/template-update-steps.md`: every run
- `.claude/command-parts/plan-template-update/template-update-gaps.md`: every run
- `.claude/command-parts/plan-template-update/dependent-issues.md`: when the plan takes a release for a blocker its issue waits on, and when you file a template gap
- `.claude/command-parts/plan-template-update/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-template-update/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-template-update/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-template-update/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-template-update/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-template-update/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Plan this project's update to a newer version of the project template it was made from:

$ARGUMENTS

The text of this section is in `.claude/command-parts/plan-template-update/template-update-trial.md`: read that part every run.
The text of this section is in `.claude/command-parts/plan-template-update/template-update-steps.md`: read that part every run.
The text of this section is in `.claude/command-parts/plan-template-update/template-update-gaps.md`: read that part every run.

## Dependent Issues

The text of this section is in `.claude/command-parts/plan-template-update/dependent-issues.md`: read that part when the plan takes a release for a blocker its issue waits on, and when you file a template gap.

The text of this section is in `.claude/command-parts/plan-template-update/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-template-update/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-template-update/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-template-update/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-template-update/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-template-update/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-template-update/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-template-update/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-template-update/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-template-update/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-template-update/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-template-update/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-template-update/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-template-update/template-feedback.md`: read that part before your final reply.
