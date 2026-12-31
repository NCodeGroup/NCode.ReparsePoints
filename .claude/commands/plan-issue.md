---
description: "Read a GitHub issue, pick the kind of plan it needs, and plan it for the executor model"
argument-hint: "[Issue to plan, such as #42, owner/repo#42 or the issue's URL, or up to three related issues, such as #25 #24 #26]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-issue/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-issue/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-issue/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-issue/issue-steps-1.md`: every run
- `.claude/command-parts/plan-issue/issue-steps-2.md`: every run
- `.claude/command-parts/plan-issue/choosing-the-kind.md`: every run
- `.claude/command-parts/plan-issue/kind-feature.md`: when the kind of plan is feature
- `.claude/command-parts/plan-issue/kind-bugfix.md`: when the kind of plan is bugfix, or when an issue of the plan would be a bugfix on its own
- `.claude/command-parts/plan-issue/kind-refactor.md`: when the kind of plan is refactor
- `.claude/command-parts/plan-issue/kind-tests.md`: when the kind of plan is tests
- `.claude/command-parts/plan-issue/kind-migration.md`: when the kind of plan is migration
- `.claude/command-parts/plan-issue/kind-performance.md`: when the kind of plan is performance
- `.claude/command-parts/plan-issue/kind-security.md`: when the kind of plan is security
- `.claude/command-parts/plan-issue/kind-docs.md`: when the kind of plan is docs
- `.claude/command-parts/plan-issue/kind-template-update-1.md`: when the kind of plan is template-update
- `.claude/command-parts/plan-issue/kind-template-update-2.md`: when the kind of plan is template-update
- `.claude/command-parts/plan-issue/kind-template-update-3.md`: when the kind of plan is template-update, or when an issue's body opens with a Repositories callout
- `.claude/command-parts/plan-issue/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-issue/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-issue/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-issue/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-issue/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-issue/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Plan this issue for a smaller model to implement:

$ARGUMENTS

This command plans one issue, or up to three related issues named one by one, such as `#25 #24 #26`, in one plan, worktree and pull request. A bare number, one or more ASCII digits and nothing else with no `#`, such as `42`, names `#42` in this repository. When the request names no issue, or names a set of issues, such as a label, a milestone or a search, stop and say to run triage-issues with it instead. When it names more than three issues, stop and say to split them into groups of at most three, or to run triage-issues with them, unless the task that started this planning, never an issue or a comment, lifts that limit, as `run-issues-all-in` does when it delegates the planning: then plan every issue it names in one plan.

An issue the request marks as related, such as `refs owner/repo#90`, isn't one to plan: it goes on the plan's `Refs:` line, as the plan format below says. Read it in step 1 for context when you can fetch it, but leave it out of step 2's checks, the count of three issues and the worktree's name.

Read every issue first, before you read any code. Where these instructions start by setting up a plan worktree, do that after step 2 below instead of first: an issue that isn't ready to plan needs no worktree.

The text of this section is in `.claude/command-parts/plan-issue/issue-steps-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/plan-issue/issue-steps-2.md`: read that part every run.

The text of this section is in `.claude/command-parts/plan-issue/choosing-the-kind.md`: read that part every run.

## Instructions for Each Kind

Follow only the section for the kind you chose. In it, "the issue above" means the issue you read in step 1, or every issue of a group.

The text of this section is in `.claude/command-parts/plan-issue/kind-feature.md`: read that part when the kind of plan is feature.

The text of this section is in `.claude/command-parts/plan-issue/kind-bugfix.md`: read that part when the kind of plan is bugfix, or when an issue of the plan would be a bugfix on its own.

The text of this section is in `.claude/command-parts/plan-issue/kind-refactor.md`: read that part when the kind of plan is refactor.

The text of this section is in `.claude/command-parts/plan-issue/kind-tests.md`: read that part when the kind of plan is tests.

The text of this section is in `.claude/command-parts/plan-issue/kind-migration.md`: read that part when the kind of plan is migration.

The text of this section is in `.claude/command-parts/plan-issue/kind-performance.md`: read that part when the kind of plan is performance.

The text of this section is in `.claude/command-parts/plan-issue/kind-security.md`: read that part when the kind of plan is security.

The text of this section is in `.claude/command-parts/plan-issue/kind-docs.md`: read that part when the kind of plan is docs.

The text of this section is in `.claude/command-parts/plan-issue/kind-template-update-1.md`: read that part when the kind of plan is template-update.
The text of this section is in `.claude/command-parts/plan-issue/kind-template-update-2.md`: read that part when the kind of plan is template-update.
The text of this section is in `.claude/command-parts/plan-issue/kind-template-update-3.md`: read that part when the kind of plan is template-update, or when an issue's body opens with a Repositories callout.

The text of this section is in `.claude/command-parts/plan-issue/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-issue/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-issue/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-issue/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-issue/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-issue/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-issue/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-issue/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-issue/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-issue/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-issue/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-issue/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-issue/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-issue/template-feedback.md`: read that part before your final reply.
