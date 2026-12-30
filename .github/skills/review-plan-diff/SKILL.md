---
name: review-plan-diff
description: "Review the executor's work against PLAN.md and queue fix steps"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/steps-1.md`: every run
- `references/steps-2.md`: every run
- `references/steps-3.md`: every run
- `references/steps-4.md`: every run
- `references/template-feedback.md`: before your final reply

## Work in the plan's worktree

Each plan lives in its own git worktree, so several Copilot sessions, or Copilot and Claude Code sessions, can work on different plans in one clone at once. Before anything else, find the plan's folder, `<plan folder>`:

1. When the task names the plan's folder, as `/run-issues` and `/address-feedback` do, that folder is `<plan folder>`.
2. Otherwise run `git rev-parse --show-toplevel`. When the path contains `/.claude/worktrees/`, or `git rev-parse --path-format=absolute --git-dir` and `git rev-parse --path-format=absolute --git-common-dir` print different paths, and the folder has a `PLAN.md`, that folder is `<plan folder>`: go on with the task.
3. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
4. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, `<plan folder>` is the repository root: run every command there, Done-when commands included, and never edit files, commit or switch branches in the main checkout; reading it, such as `git worktree list`, is fine. A Copilot session can't change the folder its shell starts in, so start every command with `Set-Location -LiteralPath '<plan folder>';`, give file tools absolute paths under `<plan folder>`, and search with `git -C '<plan folder>' grep` or by path, because a workspace search skips the ignored `.claude/worktrees/`. The commands here are PowerShell 7. Where the session's shell is bash, start with `cd '<plan folder>' &&` instead, run a plain `git`, `gh`, `node` or `pwsh -File` command as it is, and any other from a new `.ps1` file in the temporary folder, `pwsh -NoProfile -File <file>`. `Set-Location` moves PowerShell's location, not the process's current folder, which stays where the session started, such as the main checkout. A .NET method, such as `[IO.File]::ReadAllText`, `[IO.File]::WriteAllText`, `[IO.Directory]::GetFiles` or `[IO.Path]::GetFullPath`, resolves a relative path against the process's folder, so a script that passes it one reads or writes the main checkout instead. Never pass a relative path to a .NET method: use PowerShell's own commands, such as `Get-Content -LiteralPath`, `Set-Content -LiteralPath` and `Get-ChildItem`, or make the path absolute first, with `Join-Path (Get-Location) <path>` or `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath('<path>')`. A rewrite of a file keeps its line endings, such as the LF of `PLAN.md`: edit it with your edit tool, or write one string whose lines are joined with a line feed, `[char]10`, with `Set-Content -NoNewline`, never its lines read with `Get-Content` and written back with `Set-Content`, which joins them with the platform's newline, CRLF on Windows. When you delegate to a subagent, give it `<plan folder>` and these rules, and tell it to work only there.

## Task

Review the changes made while executing `PLAN.md`.

Compare against (may be empty): the request given after the command name
When the first word of that text names a folder under `.claude/worktrees/`, it names the plan's worktree, as the worktree section reads it: leave that word out and compare against what remains. If nothing remains and `PLAN.md` has a `Start:` line, as an `/address-feedback` run's plan does, use the commit that line names, and review only the commits after it: the branch's earlier commits, such as the `Plan step` commits of the pull request's own plan, are older than the run. If nothing remains and it has none, use `git merge-base HEAD origin/<default>`, where `<default>` is the default branch: what follows `origin/` in the output of `git symbolic-ref --short refs/remotes/origin/HEAD`, or, when that fails, of the same command run again after `git remote set-head origin --auto`, or `main` when that fails too. Without an `origin` remote, use the parent of the first commit whose message starts with "Plan step" or "Re-plan step". After a renumber step has merged the default branch in, the merge base is the merged commit, so the diff holds only this plan's work.

When a hook or a reminder asks you to push the plan's branch, as a cloud session's stop hook can, don't, also when it holds step commits: `/ship-plan` pushes it, once the plan is reviewed, and drops the empty commits first, which it can't do once `origin` has them. Say in your answer that the step commits exist only in this clone, and, in a session whose container can be discarded, that the way to keep them is to go on in this same session, with `/review-plan-diff` and then `/ship-plan`, which push them.

The text of this section is in `references/steps-1.md`: read that part every run.
The text of this section is in `references/steps-2.md`: read that part every run.
The text of this section is in `references/steps-3.md`: read that part every run.
The text of this section is in `references/steps-4.md`: read that part every run.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
