---
description: "Land a reviewed plan as AGENTS.md's Landing section says: push it or open its pull request, tag and publish its release, close its issues"
argument-hint: "[Optional extra instructions, such as draft, or push-branch:<name> for a session's designated branch; the plan's worktree name when several are open]"
model: sonnet
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/ship-plan/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/ship-plan/task-1.md`: every run
- `.claude/command-parts/ship-plan/task-2.md`: every run
- `.claude/command-parts/ship-plan/task-3-1.md`: every run
- `.claude/command-parts/ship-plan/task-3-2.md`: every run
- `.claude/command-parts/ship-plan/task-4.md`: every run
- `.claude/command-parts/ship-plan/task-5.md`: every run
- `.claude/command-parts/ship-plan/task-6.md`: every run
- `.claude/command-parts/ship-plan/task-7.md`: every run
- `.claude/command-parts/ship-plan/task-8.md`: every run
- `.claude/command-parts/ship-plan/push-branch.md`: every run
- `.claude/command-parts/ship-plan/protected-paths.md`: when the extra instructions say `protected-paths`
- `.claude/command-parts/ship-plan/outside-plan.md`: when item 1 finds an outside plan
- `.claude/command-parts/ship-plan/second-pull-request.md`: when item 1 finds that the plan's pull request merged without the plan's last commits
- `.claude/command-parts/ship-plan/renumber-step.md`: when item 2 appends this section's step to the plan
- `.claude/command-parts/ship-plan/version-file-step.md`: when item 2 appends this section's step to the plan
- `.claude/command-parts/ship-plan/decision-number-step.md`: when item 2 appends this section's step to the plan
- `.claude/command-parts/ship-plan/merge-step.md`: when item 2 or 3 appends this section's step to the plan, and when you fill in The Renumber Step's `<resolutions>`
- `.claude/command-parts/ship-plan/catch-up-step.md`: when item 3 appends this section's step to the plan
- `.claude/command-parts/ship-plan/plan-length.md`: whenever an item appends a step to the plan
- `.claude/command-parts/ship-plan/answers-step.md`: when `rerender` names a version
- `.claude/command-parts/ship-plan/changelog-1.md`: whenever the text you follow refers you to The Changelog
- `.claude/command-parts/ship-plan/changelog-2.md`: whenever the text you follow refers you to The Changelog
- `.claude/command-parts/ship-plan/dependent-issues.md`: when item 9 files a follow-up, and whenever the text you follow refers you to Repositories Needed
- `.claude/command-parts/ship-plan/issue-links.md`: when item 9 files a follow-up or brings a filed one up to date, and when item 12 reads the epic of the plan's first issue
- `.claude/command-parts/ship-plan/board.md`: when item 6 moves an issue on the board
- `.claude/command-parts/ship-plan/template-feedback.md`: before your final reply

## Work in the plan's worktree

Each plan lives in its own git worktree, so several Claude Code sessions can work on different plans on this machine at once. Before anything else, move this session to the plan:

1. Run `git rev-parse --show-toplevel`. If the path contains `/.claude/worktrees/` and has a `PLAN.md`, this session is in the plan's worktree: go on with the task.
2. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
3. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. Switch into a chosen worktree with the `EnterWorktree` tool and its `path`. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, the plan's folder is the repository root: run every command there, Done-when commands included. In a worktree, never edit files or run git in the main checkout. When you delegate to a subagent, give it the folder's absolute path and tell it to work only there.

## Task

Land the plan in `PLAN.md` the way this repository's Landing policy says: push its commits to the default branch or open its pull request, tag and publish its release, comment on and close its issue, and file its follow-ups as issues. Run it again at any time: each stage checks whether it is done and skips it, so a run that stopped partway, or a pull request that has merged since, carries on where it left off. Never force-push, rebase onto a moved default branch, move a tag, delete a tag `origin` has, delete a release, or delete a branch on `origin`, except a push branch that holds only landed work, as item 6 says.

Extra instructions (may be empty): $ARGUMENTS

The text of this section is in `.claude/command-parts/ship-plan/task-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-2.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-3-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-3-2.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-4.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-5.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-6.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-7.md`: read that part every run.
The text of this section is in `.claude/command-parts/ship-plan/task-8.md`: read that part every run.

## The Push Branch

The text of this section is in `.claude/command-parts/ship-plan/push-branch.md`: read that part every run.

## Protected Paths

The text of this section is in `.claude/command-parts/ship-plan/protected-paths.md`: read that part when the extra instructions say `protected-paths`.

## An Outside Plan

The text of this section is in `.claude/command-parts/ship-plan/outside-plan.md`: read that part when item 1 finds an outside plan.

## A Second Pull Request

The text of this section is in `.claude/command-parts/ship-plan/second-pull-request.md`: read that part when item 1 finds that the plan's pull request merged without the plan's last commits.

## The Renumber Step

The text of this section is in `.claude/command-parts/ship-plan/renumber-step.md`: read that part when item 2 appends this section's step to the plan.

## The Version File Step

The text of this section is in `.claude/command-parts/ship-plan/version-file-step.md`: read that part when item 2 appends this section's step to the plan.

## The Decision Number Step

The text of this section is in `.claude/command-parts/ship-plan/decision-number-step.md`: read that part when item 2 appends this section's step to the plan.

## The Merge Step

The text of this section is in `.claude/command-parts/ship-plan/merge-step.md`: read that part when item 2 or 3 appends this section's step to the plan, and when you fill in The Renumber Step's `<resolutions>`.

## The Catch-Up Step

The text of this section is in `.claude/command-parts/ship-plan/catch-up-step.md`: read that part when item 3 appends this section's step to the plan.

## The Plan's Length

The text of this section is in `.claude/command-parts/ship-plan/plan-length.md`: read that part whenever an item appends a step to the plan.

## The Answers Step

The text of this section is in `.claude/command-parts/ship-plan/answers-step.md`: read that part when `rerender` names a version.

The text of this section is in `.claude/command-parts/ship-plan/changelog-1.md`: read that part whenever the text you follow refers you to The Changelog.

The text of this section is in `.claude/command-parts/ship-plan/changelog-2.md`: read that part whenever the text you follow refers you to The Changelog.

## Dependent Issues

The text of this section is in `.claude/command-parts/ship-plan/dependent-issues.md`: read that part when item 9 files a follow-up, and whenever the text you follow refers you to Repositories Needed.

## Issue Links

The text of this section is in `.claude/command-parts/ship-plan/issue-links.md`: read that part when item 9 files a follow-up or brings a filed one up to date, and when item 12 reads the epic of the plan's first issue.

## The Board

The text of this section is in `.claude/command-parts/ship-plan/board.md`: read that part when item 6 moves an issue on the board.

The text of this section is in `.claude/command-parts/ship-plan/template-feedback.md`: read that part before your final reply.
