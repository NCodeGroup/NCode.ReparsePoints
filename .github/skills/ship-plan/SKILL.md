---
name: ship-plan
description: "Land a reviewed plan as AGENTS.md's Landing section says: push it or open its pull request, tag and publish its release, close its issues"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/task-1.md`: every run
- `references/task-2.md`: every run
- `references/task-3-1.md`: every run
- `references/task-3-2.md`: every run
- `references/task-4.md`: every run
- `references/task-5.md`: every run
- `references/task-6.md`: every run
- `references/task-7.md`: every run
- `references/task-8.md`: every run
- `references/push-branch.md`: every run
- `references/protected-paths.md`: when the extra instructions say `protected-paths`
- `references/outside-plan.md`: when item 1 finds an outside plan
- `references/second-pull-request.md`: when item 1 finds that the plan's pull request merged without the plan's last commits
- `references/renumber-step.md`: when item 2 appends this section's step to the plan
- `references/version-file-step.md`: when item 2 appends this section's step to the plan
- `references/decision-number-step.md`: when item 2 appends this section's step to the plan
- `references/merge-step.md`: when item 2 or 3 appends this section's step to the plan, and when you fill in The Renumber Step's `<resolutions>`
- `references/catch-up-step.md`: when item 3 appends this section's step to the plan
- `references/plan-length.md`: whenever an item appends a step to the plan
- `references/answers-step.md`: when `rerender` names a version
- `references/changelog-1.md`: whenever the text you follow refers you to The Changelog
- `references/changelog-2.md`: whenever the text you follow refers you to The Changelog
- `references/dependent-issues.md`: when item 9 files a follow-up, and whenever the text you follow refers you to Repositories Needed
- `references/issue-links.md`: when item 9 files a follow-up or brings a filed one up to date, and when item 12 reads the epic of the plan's first issue
- `references/board.md`: when item 6 moves an issue on the board
- `references/template-feedback.md`: before your final reply

## Work in the plan's worktree

Each plan lives in its own git worktree, so several Copilot sessions, or Copilot and Claude Code sessions, can work on different plans in one clone at once. Before anything else, find the plan's folder, `<plan folder>`:

1. When the task names the plan's folder, as `/run-issues` and `/address-feedback` do, that folder is `<plan folder>`.
2. Otherwise run `git rev-parse --show-toplevel`. When the path contains `/.claude/worktrees/`, or `git rev-parse --path-format=absolute --git-dir` and `git rev-parse --path-format=absolute --git-common-dir` print different paths, and the folder has a `PLAN.md`, that folder is `<plan folder>`: go on with the task.
3. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
4. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, `<plan folder>` is the repository root: run every command there, Done-when commands included, and never edit files, commit or switch branches in the main checkout; reading it, such as `git worktree list`, is fine. A Copilot session can't change the folder its shell starts in, so start every command with `Set-Location -LiteralPath '<plan folder>';`, give file tools absolute paths under `<plan folder>`, and search with `git -C '<plan folder>' grep` or by path, because a workspace search skips the ignored `.claude/worktrees/`. The commands here are PowerShell 7. Where the session's shell is bash, start with `cd '<plan folder>' &&` instead, run a plain `git`, `gh`, `node` or `pwsh -File` command as it is, and any other from a new `.ps1` file in the temporary folder, `pwsh -NoProfile -File <file>`. `Set-Location` moves PowerShell's location, not the process's current folder, which stays where the session started, such as the main checkout. A .NET method, such as `[IO.File]::ReadAllText`, `[IO.File]::WriteAllText`, `[IO.Directory]::GetFiles` or `[IO.Path]::GetFullPath`, resolves a relative path against the process's folder, so a script that passes it one reads or writes the main checkout instead. Never pass a relative path to a .NET method: use PowerShell's own commands, such as `Get-Content -LiteralPath`, `Set-Content -LiteralPath` and `Get-ChildItem`, or make the path absolute first, with `Join-Path (Get-Location) <path>` or `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath('<path>')`. A rewrite of a file keeps its line endings, such as the LF of `PLAN.md`: edit it with your edit tool, or write one string whose lines are joined with a line feed, `[char]10`, with `Set-Content -NoNewline`, never its lines read with `Get-Content` and written back with `Set-Content`, which joins them with the platform's newline, CRLF on Windows. When you delegate to a subagent, give it `<plan folder>` and these rules, and tell it to work only there.

## Task

Land the plan in `PLAN.md` the way this repository's Landing policy says: push its commits to the default branch or open its pull request, tag and publish its release, comment on and close its issue, and file its follow-ups as issues. Run it again at any time: each stage checks whether it is done and skips it, so a run that stopped partway, or a pull request that has merged since, carries on where it left off. Never force-push, rebase onto a moved default branch, move a tag, delete a tag `origin` has, delete a release, or delete a branch on `origin`, except a push branch that holds only landed work, as item 6 says.

Extra instructions (may be empty): the request given after the command name

The text of this section is in `references/task-1.md`: read that part every run.
The text of this section is in `references/task-2.md`: read that part every run.
The text of this section is in `references/task-3-1.md`: read that part every run.
The text of this section is in `references/task-3-2.md`: read that part every run.
The text of this section is in `references/task-4.md`: read that part every run.
The text of this section is in `references/task-5.md`: read that part every run.
The text of this section is in `references/task-6.md`: read that part every run.
The text of this section is in `references/task-7.md`: read that part every run.
The text of this section is in `references/task-8.md`: read that part every run.

## The Push Branch

The text of this section is in `references/push-branch.md`: read that part every run.

## Protected Paths

The text of this section is in `references/protected-paths.md`: read that part when the extra instructions say `protected-paths`.

## An Outside Plan

The text of this section is in `references/outside-plan.md`: read that part when item 1 finds an outside plan.

## A Second Pull Request

The text of this section is in `references/second-pull-request.md`: read that part when item 1 finds that the plan's pull request merged without the plan's last commits.

## The Renumber Step

The text of this section is in `references/renumber-step.md`: read that part when item 2 appends this section's step to the plan.

## The Version File Step

The text of this section is in `references/version-file-step.md`: read that part when item 2 appends this section's step to the plan.

## The Decision Number Step

The text of this section is in `references/decision-number-step.md`: read that part when item 2 appends this section's step to the plan.

## The Merge Step

The text of this section is in `references/merge-step.md`: read that part when item 2 or 3 appends this section's step to the plan, and when you fill in The Renumber Step's `<resolutions>`.

## The Catch-Up Step

The text of this section is in `references/catch-up-step.md`: read that part when item 3 appends this section's step to the plan.

## The Plan's Length

The text of this section is in `references/plan-length.md`: read that part whenever an item appends a step to the plan.

## The Answers Step

The text of this section is in `references/answers-step.md`: read that part when `rerender` names a version.

The text of this section is in `references/changelog-1.md`: read that part whenever the text you follow refers you to The Changelog.

The text of this section is in `references/changelog-2.md`: read that part whenever the text you follow refers you to The Changelog.

## Dependent Issues

The text of this section is in `references/dependent-issues.md`: read that part when item 9 files a follow-up, and whenever the text you follow refers you to Repositories Needed.

## Issue Links

The text of this section is in `references/issue-links.md`: read that part when item 9 files a follow-up or brings a filed one up to date, and when item 12 reads the epic of the plan's first issue.

## The Board

The text of this section is in `references/board.md`: read that part when item 6 moves an issue on the board.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
