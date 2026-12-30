---
name: run-issues
description: "Take open issues from plan to landing in one Copilot session — plan, execute, review and open a draft pull request for each, independent ones side by side, answer my review threads and comments, and land it once I merge"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/rules.md`: every run
- `references/start-1.md`: every run
- `references/start-2.md`: every run
- `references/run-each-issue.md`: every run
- `references/fix-follow-ups.md`: when I answered at the start to fix the follow-ups in the same pull request before merge
- `references/fix-steps.md`: when you add a fix step to a plan, and when a plan has an `## After the first CI run` section
- `references/run-follow-ups.md`: when I answered at the start to file the follow-ups and run each as a new entry of this run
- `references/side-by-side.md`: every run
- `references/review-pull-request-1.md`: once an entry's draft pull request is open
- `references/review-pull-request-2.md`: once an entry's draft pull request is open, and when you add a fix step to a plan
- `references/review-pull-request-3.md`: once an entry's draft pull request is open
- `references/review-pull-request-4.md`: once an entry's draft pull request is open
- `references/watch-pull-request.md`: once an entry's draft pull request is open
- `references/ncode-review-findings.md`: once an entry's draft pull request is open, and whenever you judge whether a fix would edit a protected path
- `references/checks-on-the-head.md`: before you recommend a merge
- `references/required-approval.md`: before you recommend a merge
- `references/land-pull-request-1.md`: under the `landing` line's `merge=auto`, `merge=invalid` or `merge=unenforceable`, and before you recommend a merge where the project runs NCode Review
- `references/land-pull-request-2.md`: under the `landing` line's `merge=auto`
- `references/stop-the-line-1.md`: before you recommend a merge, and under the `landing` line's `merge=auto`
- `references/stop-the-line-2.md`: before you recommend a merge, and under the `landing` line's `merge=auto`
- `references/session-check.md`: when an issue's only work is a check that changes no file
- `references/push-branch.md`: every run
- `references/report.md`: before your final reply
- `references/template-feedback.md`: before your final reply

This command coordinates: it hands the work to other commands and checks their results. Run it on Sonnet, the model ADR-0097 in `docs/decisions/project-template/` gives every stage but planning, because a session can't switch its own model. A Claude Code command and a VS Code prompt file start on the model their front matter names; in Copilot CLI, which runs a skill on the session's model, select Sonnet with `/model` before you run this command.

Take these issues from plan to landing in this session, running entries that don't depend on each other side by side:

the request given after the command name

An entry is one issue, or a group of up to three related issues that triage-issues printed on one `/plan-issue` line, which gets one plan, worktree, pull request and release. Below, `<number>` is the number of an entry's first issue, which names its worktree `.claude/worktrees/issue-<number>` and its branch `worktree-issue-<number>`, and `<issues>` is the entry's references, such as `#25 #24 #26`.

Each entry works in its own worktree. `<worktree path>` is the worktree's absolute path. The session stays in the main checkout, which it never switches or edits. Start each command for an entry with `Set-Location -LiteralPath '<worktree path>';`, and give file tools absolute paths. `Set-Location` moves PowerShell's location, not the process's current folder, which stays where the session started, such as the main checkout. A .NET method, such as `[IO.File]::ReadAllText`, `[IO.File]::WriteAllText`, `[IO.Directory]::GetFiles` or `[IO.Path]::GetFullPath`, resolves a relative path against the process's folder, so a script that passes it one reads or writes the main checkout instead. Never pass a relative path to a .NET method: use PowerShell's own commands, such as `Get-Content -LiteralPath`, `Set-Content -LiteralPath` and `Get-ChildItem`, or make the path absolute first, with `Join-Path (Get-Location) <path>` or `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath('<path>')`. A rewrite of a file keeps its line endings, such as the LF of `PLAN.md`: edit it with your edit tool, or write one string whose lines are joined with a line feed, `[char]10`, with `Set-Content -NoNewline`, never its lines read with `Get-Content` and written back with `Set-Content`, which joins them with the platform's newline, CRLF on Windows. Give every stage it follows or delegates `<worktree path>` as the plan's folder. Up to `<parallel>` entries run at once, each in its own worktree with its own `<worktree path>`, as Run Entries Side by Side says.

You coordinate. Each stage runs as the workflow's own command does: read that command's installed file and follow its body after the front matter, using the arguments named below wherever the body refers to its request or extra instructions. The file is `.github/skills/<name>/SKILL.md` in the repository; else `.github/prompts/<name>.prompt.md`; else `~/.copilot/skills/<name>/SKILL.md`. When that file is a `SKILL.md` with a `references/` folder beside it, it is in parts: it is read whole first, then each part its list names whose case applies, whole, from that folder, as its note says, judging each case by the stage with its arguments, and a subagent you hand the stage to is told the same; the prompt file is one file, read whole. A stage runs on the model its work calls for, as ADR-0097 in `docs/decisions/project-template/` says: a planning stage, which is `plan-issue`, a `plan-*` command, `replan-step`, `handoff-plan` or `triage-issues`, on Opus, and `review-plan-diff`, `review-code`, `ship-plan`, `finish-plan` and `continue-plan` on Sonnet. Hand each such stage to a subagent through an agent that names its model:

- Copilot Chat, in a Local session: the `runSubagent` tool with the agent's name. A planning stage runs on the Copilot Planner agent, `review-plan-diff` on the Copilot Reviewer agent, and every other stage on the Copilot Runner agent; when the repository has only the Hybrid agents, on the Hybrid Planner, the Hybrid Reviewer and the Hybrid Runner.
- Copilot CLI, and Copilot Chat with the Copilot session target: the custom agent `planning-stage` for a planning stage and `workflow-stage` for every other stage, each on the model its file in `.github/agents/`, or `~/.copilot/agents/`, names.
- A session whose subagent tool can't start those custom agents but takes a model, such as one the Copilot SDK hosts in VS Code, whose subagent tool starts only built-in agent types: a general-purpose subagent on the model the agent's file names on its `model:` line, `planning-stage.agent.md` for a planning stage and `workflow-stage.agent.md` for every other stage, in `.github/agents/` or `~/.copilot/agents/`, told to follow that file's body after its front matter as its instructions.
- When this session can't hand a stage to the agent named above, nor start a subagent on its model as the bullet above says, such as when the agent's file is missing or the session has no tool that starts one, never run the stage on this session's model: stop before it, say which model the stage wants, Opus or Sonnet, and ask me to select that model, with `/model` in Copilot CLI or the model picker in Copilot Chat, and run the stage's command myself.

A command that starts subagents of its own, `orchestrate-plan`, `address-feedback`, `run-feedback`, `run-issues` or `run-issues-all-in`, runs in this session instead, because a subagent can't start subagents of its own; this session runs on Sonnet, the model those commands want. A subagent doesn't see this conversation: give it the repository's absolute path, the stage file to follow, its arguments and the rules below. Tell it, too, to skip the stage's Problems and Lessons From This Run section and to end its reply with each item that section would have filed, as that section's item 1 lists them: this run's own Problems and Lessons From This Run section files those items with its own, once each. Before you start a stage that can run longer than a few minutes, write one line that says which stage starts, on what, and what comes next, since this session answers nothing while such a call is open. Tell every subagent to give each command it runs a time limit and no open standard input, such as with `$null |` before it, so none waits for a key. When a stage is still running past the longest time its commands should take, and this session can look, check what it runs: end a command that waits for input, one the stage itself started, and say so. Give every subagent the absolute path of the folder it works in, the plan's worktree when the stage works on a plan, and the main checkout for `finish-plan`, and tell it to start every command with `Set-Location -LiteralPath '<that folder>';`, because its shell starts in this session's folder, to give file tools absolute paths, and never to switch branches.

## Rules

The text of this section is in `references/rules.md`: read that part every run.

## Start

The text of this section is in `references/start-1.md`: read that part every run.
The text of this section is in `references/start-2.md`: read that part every run.

## Run Each Issue

The text of this section is in `references/run-each-issue.md`: read that part every run.

## Fix Follow-ups in the Pull Request

The text of this section is in `references/fix-follow-ups.md`: read that part when I answered at the start to fix the follow-ups in the same pull request before merge.

## Fix Steps

The text of this section is in `references/fix-steps.md`: read that part when you add a fix step to a plan, and when a plan has an `## After the first CI run` section.

## Run Follow-ups as Entries

The text of this section is in `references/run-follow-ups.md`: read that part when I answered at the start to file the follow-ups and run each as a new entry of this run.

## Run Entries Side by Side

The text of this section is in `references/side-by-side.md`: read that part every run.

## Review the Pull Request

The text of this section is in `references/review-pull-request-1.md`: read that part once an entry's draft pull request is open.
The text of this section is in `references/review-pull-request-2.md`: read that part once an entry's draft pull request is open, and when you add a fix step to a plan.
The text of this section is in `references/review-pull-request-3.md`: read that part once an entry's draft pull request is open.
The text of this section is in `references/review-pull-request-4.md`: read that part once an entry's draft pull request is open.

## Watch the Pull Request

The text of this section is in `references/watch-pull-request.md`: read that part once an entry's draft pull request is open.

## NCode Review Findings

The text of this section is in `references/ncode-review-findings.md`: read that part once an entry's draft pull request is open, and whenever you judge whether a fix would edit a protected path.

## Checks on the Head

The text of this section is in `references/checks-on-the-head.md`: read that part before you recommend a merge.

## The Required Approval

The text of this section is in `references/required-approval.md`: read that part before you recommend a merge.

## Land the Pull Request

The text of this section is in `references/land-pull-request-1.md`: read that part under the `landing` line's `merge=auto`, `merge=invalid` or `merge=unenforceable`, and before you recommend a merge where the project runs NCode Review.
The text of this section is in `references/land-pull-request-2.md`: read that part under the `landing` line's `merge=auto`.

## Stop the Line

The text of this section is in `references/stop-the-line-1.md`: read that part before you recommend a merge, and under the `landing` line's `merge=auto`.
The text of this section is in `references/stop-the-line-2.md`: read that part before you recommend a merge, and under the `landing` line's `merge=auto`.

## Stop an Issue

1. When the entry stopped before its `PLAN.md` was written and `git -C '<worktree path>' status --porcelain` prints nothing, run `git worktree remove '<worktree path>'` and `git branch -D worktree-issue-<number>` from the main checkout. Otherwise keep the worktree for `/continue-plan issue-<number>`. Record the stage it reached, the reason and the question for me, then the next entry of the queue takes its place in flight, as Run Entries Side by Side item 4 says.
2. A stop in `ship-plan` ends the whole run, and every other entry in flight keeps its worktree, with its `/continue-plan issue-<number>` command in the report: a rejected push, or a tag or release that went wrong, would stop the next issue's landing too.
3. A group stops together: stopping an entry stops all its issues, and they keep the one worktree.

## Checks That Change No File

The text of this section is in `references/session-check.md`: read that part when an issue's only work is a check that changes no file.

## The Push Branch

The text of this section is in `references/push-branch.md`: read that part every run.

## Report

The text of this section is in `references/report.md`: read that part before your final reply.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
