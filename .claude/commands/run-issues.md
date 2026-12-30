---
description: "Take open issues from plan to landing in one session — plan, execute, review and open a draft pull request for each, independent ones side by side, answer my review threads and comments, and land it once I merge"
argument-hint: "[Issues to run, such as #42 #43, or a filter such as label:bug, epic:#12 or epic:<owner/repo>#12, a milestone or search words, wait:<hours> to change the 24-hour wait for each merge, parallel:<n> to run up to that many entries at once, 1 to 5, two by default, and push-branch:<name> to push through a session's designated branch]"
model: sonnet
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/run-issues/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/run-issues/rules.md`: every run
- `.claude/command-parts/run-issues/start-1.md`: every run
- `.claude/command-parts/run-issues/start-2.md`: every run
- `.claude/command-parts/run-issues/run-each-issue.md`: every run
- `.claude/command-parts/run-issues/fix-follow-ups.md`: when I answered at the start to fix the follow-ups in the same pull request before merge
- `.claude/command-parts/run-issues/fix-steps.md`: when you add a fix step to a plan, and when a plan has an `## After the first CI run` section
- `.claude/command-parts/run-issues/run-follow-ups.md`: when I answered at the start to file the follow-ups and run each as a new entry of this run
- `.claude/command-parts/run-issues/side-by-side.md`: every run
- `.claude/command-parts/run-issues/review-pull-request-1.md`: once an entry's draft pull request is open
- `.claude/command-parts/run-issues/review-pull-request-2.md`: once an entry's draft pull request is open, and when you add a fix step to a plan
- `.claude/command-parts/run-issues/review-pull-request-3.md`: once an entry's draft pull request is open
- `.claude/command-parts/run-issues/review-pull-request-4.md`: once an entry's draft pull request is open
- `.claude/command-parts/run-issues/watch-pull-request.md`: once an entry's draft pull request is open
- `.claude/command-parts/run-issues/ncode-review-findings.md`: once an entry's draft pull request is open, and whenever you judge whether a fix would edit a protected path
- `.claude/command-parts/run-issues/checks-on-the-head.md`: before you recommend a merge
- `.claude/command-parts/run-issues/required-approval.md`: before you recommend a merge
- `.claude/command-parts/run-issues/land-pull-request-1.md`: under the `landing` line's `merge=auto`, `merge=invalid` or `merge=unenforceable`, and before you recommend a merge where the project runs NCode Review
- `.claude/command-parts/run-issues/land-pull-request-2.md`: under the `landing` line's `merge=auto`
- `.claude/command-parts/run-issues/stop-the-line-1.md`: before you recommend a merge, and under the `landing` line's `merge=auto`
- `.claude/command-parts/run-issues/stop-the-line-2.md`: before you recommend a merge, and under the `landing` line's `merge=auto`
- `.claude/command-parts/run-issues/session-check.md`: when an issue's only work is a check that changes no file
- `.claude/command-parts/run-issues/push-branch.md`: every run
- `.claude/command-parts/run-issues/report.md`: before your final reply
- `.claude/command-parts/run-issues/template-feedback.md`: before your final reply

This command coordinates: it hands the work to other commands and checks their results. Run it on Sonnet, the model ADR-0097 in `docs/decisions/project-template/` gives every stage but planning, because a session can't switch its own model. A Claude Code command and a VS Code prompt file start on the model their front matter names; in Copilot CLI, which runs a skill on the session's model, select Sonnet with `/model` before you run this command.

Take these issues from plan to landing in this session, running entries that don't depend on each other side by side:

$ARGUMENTS

An entry is one issue, or a group of up to three related issues that triage-issues printed on one `/plan-issue` line, which gets one plan, worktree, pull request and release. Below, `<number>` is the number of an entry's first issue, which names its worktree `issue-<number>` and branch `worktree-issue-<number>`, and `<issues>` is the entry's references, such as `#25 #24 #26`.

You coordinate. Each stage runs as the workflow's own command does: read that command's installed file, `.claude/commands/<name>.md` in the repository, or `~/.claude/commands/<name>.md` when the repository has none, and follow its body after the front matter, using the arguments named below wherever the body refers to its request or extra instructions. When that file opens with a list of parts, it is read whole first, then each part its list names whose case applies, whole, from the folder its note names, as its note says, judging each case by the stage with its arguments, and a subagent you hand the stage to is told the same; a file with no such list is one file, read whole. A stage runs on the model its command's front matter names, as ADR-0097 in `docs/decisions/project-template/` says, so hand it to a subagent with the Agent tool, `subagent_type: general-purpose` and that `model`: `model: opus` for a planning stage, which is `plan-issue`, a `plan-*` command, `replan-step`, `handoff-plan` or `triage-issues`, and `model: sonnet` for `review-plan-diff`, `review-code`, `ship-plan`, `finish-plan` and `continue-plan`. Never start a subagent without a `model`, and never follow such a stage's body in this session. A command that starts subagents of its own, `orchestrate-plan`, `address-feedback`, `run-feedback`, `run-issues` or `run-issues-all-in`, runs in this session instead, because a subagent can't start subagents of its own; this session runs on Sonnet, the model those commands want. A subagent doesn't see this conversation: give it the absolute path of the folder it works in, the plan's worktree when the stage works on a plan, the command file to follow, its arguments and the rules below, and tell it to work only in that folder. Tell it, too, to skip the stage's Problems and Lessons From This Run section and to end its reply with each item that section would have filed, as that section's item 1 lists them: this run's own Problems and Lessons From This Run section files those items with its own, once each. Before you start a stage that can run longer than a few minutes, write one line that says which stage starts, on what, and what comes next, since this session answers nothing while such a call is open. Tell every subagent to give each command it runs a time limit and no open standard input, such as with `$null |` before it, so none waits for a key. When a stage is still running past the longest time its commands should take, and this session can look, check what it runs: end a command that waits for input, one the stage itself started, and say so. Tell a subagent whose command opens with a `## Work in the plan's worktree` section that the section is done, because the plan's folder is the path you gave it, and never to call `EnterWorktree`. Give `finish-plan`'s subagent the main checkout as its folder, and tell it never to call `ExitWorktree`: it removes the plan's worktree from the main checkout, as its first section says.

## Rules

The text of this section is in `.claude/command-parts/run-issues/rules.md`: read that part every run.

## Start

The text of this section is in `.claude/command-parts/run-issues/start-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/run-issues/start-2.md`: read that part every run.

## Run Each Issue

The text of this section is in `.claude/command-parts/run-issues/run-each-issue.md`: read that part every run.

## Fix Follow-ups in the Pull Request

The text of this section is in `.claude/command-parts/run-issues/fix-follow-ups.md`: read that part when I answered at the start to fix the follow-ups in the same pull request before merge.

## Fix Steps

The text of this section is in `.claude/command-parts/run-issues/fix-steps.md`: read that part when you add a fix step to a plan, and when a plan has an `## After the first CI run` section.

## Run Follow-ups as Entries

The text of this section is in `.claude/command-parts/run-issues/run-follow-ups.md`: read that part when I answered at the start to file the follow-ups and run each as a new entry of this run.

## Run Entries Side by Side

The text of this section is in `.claude/command-parts/run-issues/side-by-side.md`: read that part every run.

## Review the Pull Request

The text of this section is in `.claude/command-parts/run-issues/review-pull-request-1.md`: read that part once an entry's draft pull request is open.
The text of this section is in `.claude/command-parts/run-issues/review-pull-request-2.md`: read that part once an entry's draft pull request is open, and when you add a fix step to a plan.
The text of this section is in `.claude/command-parts/run-issues/review-pull-request-3.md`: read that part once an entry's draft pull request is open.
The text of this section is in `.claude/command-parts/run-issues/review-pull-request-4.md`: read that part once an entry's draft pull request is open.

## Watch the Pull Request

The text of this section is in `.claude/command-parts/run-issues/watch-pull-request.md`: read that part once an entry's draft pull request is open.

## NCode Review Findings

The text of this section is in `.claude/command-parts/run-issues/ncode-review-findings.md`: read that part once an entry's draft pull request is open, and whenever you judge whether a fix would edit a protected path.

## Checks on the Head

The text of this section is in `.claude/command-parts/run-issues/checks-on-the-head.md`: read that part before you recommend a merge.

## The Required Approval

The text of this section is in `.claude/command-parts/run-issues/required-approval.md`: read that part before you recommend a merge.

## Land the Pull Request

The text of this section is in `.claude/command-parts/run-issues/land-pull-request-1.md`: read that part under the `landing` line's `merge=auto`, `merge=invalid` or `merge=unenforceable`, and before you recommend a merge where the project runs NCode Review.
The text of this section is in `.claude/command-parts/run-issues/land-pull-request-2.md`: read that part under the `landing` line's `merge=auto`.

## Stop the Line

The text of this section is in `.claude/command-parts/run-issues/stop-the-line-1.md`: read that part before you recommend a merge, and under the `landing` line's `merge=auto`.
The text of this section is in `.claude/command-parts/run-issues/stop-the-line-2.md`: read that part before you recommend a merge, and under the `landing` line's `merge=auto`.

## Stop an Issue

1. Return to the main checkout with the `ExitWorktree` tool and `action: "keep"`.
2. When the entry stopped before its `PLAN.md` was written and `git -C <worktree path> status --porcelain` prints nothing, remove its worktree: `git worktree remove <worktree path>`, then `git branch -D worktree-issue-<number>`, which holds no commits of its own. Otherwise leave the worktree as it is, with its commits and `PLAN.md`, so `/continue-plan issue-<number>` in a new session picks it up.
3. Record the stage it reached, the reason and the question for me; the next entry of the queue takes its place in flight, as Run Entries Side by Side item 4 says.
4. A stop in `ship-plan` ends the whole run instead, after items 1 and 3, and every other entry in flight keeps its worktree, with its `/continue-plan issue-<number>` command in the report: a rejected push, or a tag or release that went wrong, would stop the next issue's landing too.
5. A group stops together: stopping an entry stops all its issues, and they keep the one worktree.

## Checks That Change No File

The text of this section is in `.claude/command-parts/run-issues/session-check.md`: read that part when an issue's only work is a check that changes no file.

## The Push Branch

The text of this section is in `.claude/command-parts/run-issues/push-branch.md`: read that part every run.

## Report

The text of this section is in `.claude/command-parts/run-issues/report.md`: read that part before your final reply.

The text of this section is in `.claude/command-parts/run-issues/template-feedback.md`: read that part before your final reply.
