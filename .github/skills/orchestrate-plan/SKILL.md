---
name: orchestrate-plan
description: "Run PLAN.md in one session — you verify, an Opus subagent re-plans and a cheaper subagent executes each step"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/steps-1.md`: every run
- `references/steps-2.md`: every run
- `references/template-feedback.md`: before your final reply

## Work in the plan's worktree

Each plan lives in its own git worktree, so several Copilot sessions, or Copilot and Claude Code sessions, can work on different plans in one clone at once. Before anything else, find the plan's folder, `<plan folder>`:

1. When the task names the plan's folder, as `/run-issues` and `/address-feedback` do, that folder is `<plan folder>`.
2. Otherwise run `git rev-parse --show-toplevel`. When the path contains `/.claude/worktrees/`, or `git rev-parse --path-format=absolute --git-dir` and `git rev-parse --path-format=absolute --git-common-dir` print different paths, and the folder has a `PLAN.md`, that folder is `<plan folder>`: go on with the task.
3. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
4. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, `<plan folder>` is the repository root: run every command there, Done-when commands included, and never edit files, commit or switch branches in the main checkout; reading it, such as `git worktree list`, is fine. A Copilot session can't change the folder its shell starts in, so start every command with `Set-Location -LiteralPath '<plan folder>';`, give file tools absolute paths under `<plan folder>`, and search with `git -C '<plan folder>' grep` or by path, because a workspace search skips the ignored `.claude/worktrees/`. The commands here are PowerShell 7. Where the session's shell is bash, start with `cd '<plan folder>' &&` instead, run a plain `git`, `gh`, `node` or `pwsh -File` command as it is, and any other from a new `.ps1` file in the temporary folder, `pwsh -NoProfile -File <file>`. `Set-Location` moves PowerShell's location, not the process's current folder, which stays where the session started, such as the main checkout. A .NET method, such as `[IO.File]::ReadAllText`, `[IO.File]::WriteAllText`, `[IO.Directory]::GetFiles` or `[IO.Path]::GetFullPath`, resolves a relative path against the process's folder, so a script that passes it one reads or writes the main checkout instead. Never pass a relative path to a .NET method: use PowerShell's own commands, such as `Get-Content -LiteralPath`, `Set-Content -LiteralPath` and `Get-ChildItem`, or make the path absolute first, with `Join-Path (Get-Location) <path>` or `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath('<path>')`. A rewrite of a file keeps its line endings, such as the LF of `PLAN.md`: edit it with your edit tool, or write one string whose lines are joined with a line feed, `[char]10`, with `Set-Content -NoNewline`, never its lines read with `Get-Content` and written back with `Set-Content`, which joins them with the platform's newline, CRLF on Windows. When you delegate to a subagent, give it `<plan folder>` and these rules, and tell it to work only there.

## Task

This command coordinates: it hands the work to other commands and checks their results. Run it on Sonnet, the model ADR-0097 in `docs/decisions/project-template/` gives every stage but planning, because a session can't switch its own model. A Claude Code command and a VS Code prompt file start on the model their front matter names; in Copilot CLI, which runs a skill on the session's model, select Sonnet with `/model` before you run this command.

Execute `PLAN.md` as its coordinator. You verify every result; a subagent on the planning model re-plans each step that comes back, and a cheaper, faster subagent makes every edit.

Extra instructions (may be empty): the request given after the command name
When the first word of that text names a folder under `.claude/worktrees/`, it names the plan's worktree, as the worktree section reads it: leave that word out of the extra instructions.

Delegate execution to:

- Claude Code: the `plan-executor` subagent.
- Copilot CLI: the `plan-executor` custom agent (or the general-purpose subagent, with its model set through `/subagents`). A session whose subagent tool can't start custom agents but takes a model, such as one the Copilot SDK hosts in VS Code, starts a general-purpose subagent on the model `.github/agents/plan-executor.agent.md` names on its `model:` line, told to follow that file's body after its front matter.
- VS Code: the Implementer agent for your setup.

Hand each re-plan to a subagent on the planning model, Opus, as ADR-0097 in `docs/decisions/project-template/` says:

- Claude Code: the Agent tool, `subagent_type: general-purpose` and `model: opus`, told to follow the body of the installed `replan-step` command after its front matter, and that its worktree section is done, because the plan's folder is the absolute path you give it, so it works only there.
- Copilot CLI: the `planning-stage` custom agent, told to follow the installed `replan-step` command, or, in a session whose subagent tool can't start custom agents but takes a model, a general-purpose subagent on the model `.github/agents/planning-stage.agent.md` names, told the same.
- VS Code: the Planner agent for your setup, the Copilot Planner or the Hybrid Planner, through the `runSubagent` tool.

When this session can't start that subagent, stop before the re-plan, say that it wants Opus, and ask me to select Opus and run `/replan-step <step number>` myself.

Check that Git runs the repository's hooks in the clone you work in, so `.githooks/pre-push` refuses a push to the default branch when `AGENTS.md`'s Landing section says `protect: hook`: run `git config core.hooksPath`. When it names a folder called `.githooks` that holds `pre-push`, they run, a relative path being read from the root of the working tree. When it names a `.githooks` folder that doesn't exist, or one that holds no `pre-push`, Git runs no `pre-push` hook from it: never change it, and when the Landing section says `protect: hook`, say in your reply that `.githooks/pre-push` doesn't run because `core.hooksPath` names a folder that doesn't exist, or that holds no `pre-push`, and that `git config core.hooksPath .githooks` fixes it. When it prints nothing, the repository has a `.githooks` folder and no `.pre-commit-config.yaml`, and the folder `git rev-parse --git-path hooks` prints holds no hook of its own (a file whose name doesn't end in `.sample`), run `git config core.hooksPath .githooks`. Otherwise never change it: when the Landing section says `protect: hook`, say in your reply that `.githooks/pre-push` doesn't run in this clone, and that `.template/Update-Project.ps1` prints how to run it alongside the clone's own hooks. When Git refuses `git config core.hooksPath .githooks`, as Claude Code refuses any change to the clone's shared Git config from a session isolated in a worktree, go on without it; when the Landing section says `protect: hook`, say in your reply that `.githooks/pre-push` doesn't run in this clone until `git config core.hooksPath .githooks` runs in its main checkout. Say nothing else about the hooks in your reply: under any other `protect`, nothing depends on them.

When a hook or a reminder asks you to push the plan's branch, as a cloud session's stop hook can, don't, also when it holds step commits: `/ship-plan` pushes it, once the plan is reviewed, and drops the empty commits first, which it can't do once `origin` has them. Say in your answer that the step commits exist only in this clone, and, in a session whose container can be discarded, that the way to keep them is to go on in this same session, with `/review-plan-diff` and then `/ship-plan`, which push them.

For each step whose heading starts with `### [ ]`, in order:

The text of this section is in `references/steps-1.md`: read that part every run.
The text of this section is in `references/steps-2.md`: read that part every run.

Make code changes yourself only as a last resort, after a step has been re-planned twice, and say so in the summary. Finish with a table of step, result, delegations, re-plans and notes, then give the next command: `/review-plan-diff`, or `/review-plan-diff <worktree name>` from another session.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
