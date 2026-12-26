---
name: address-feedback
description: "Take every open comment and discussion on one pull request, from anyone or any bot, judge each against the code, plan and execute the fixes, push them to the pull request's branch and reply to each one"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/rules.md`: every run
- `references/start.md`: every run
- `references/resume.md`: when an earlier run on this pull request is still open, as Start item 3 says
- `references/plan-fixes.md`: every run
- `references/push-branch.md`: every run
- `references/checkout.md`: every run
- `references/template-feedback.md`: before your final reply

This command coordinates: it hands the work to other commands and checks their results. Run it on Sonnet, the model ADR-0097 in `docs/decisions/project-template/` gives every stage but planning, because a session can't switch its own model. A Claude Code command and a VS Code prompt file start on the model their front matter names; in Copilot CLI, which runs a skill on the session's model, select Sonnet with `/model` before you run this command.

Address the open comments and discussions on this pull request, in this session:

the request given after the command name

You coordinate. Each stage runs as the workflow's own command does: read that command's installed file and follow its body after the front matter, using the arguments named below wherever the body refers to its request or extra instructions. The file is `.github/skills/<name>/SKILL.md` in the repository; else `.github/prompts/<name>.prompt.md`; else `~/.copilot/skills/<name>/SKILL.md`. When that file is a `SKILL.md` with a `references/` folder beside it, it is in parts: it is read whole first, then each part its list names whose case applies, whole, from that folder, as its note says, judging each case by the stage with its arguments, and a subagent you hand the stage to is told the same; the prompt file is one file, read whole. A stage runs on the model its work calls for, as ADR-0097 in `docs/decisions/project-template/` says: a planning stage, which is `plan-issue`, a `plan-*` command, `replan-step`, `handoff-plan` or `triage-issues`, on Opus, and `review-plan-diff`, `review-code`, `ship-plan`, `finish-plan` and `continue-plan` on Sonnet. Hand each such stage to a subagent through an agent that names its model:

- Copilot Chat, in a Local session: the `runSubagent` tool with the agent's name. A planning stage runs on the Copilot Planner agent, `review-plan-diff` on the Copilot Reviewer agent, and every other stage on the Copilot Runner agent; when the repository has only the Hybrid agents, on the Hybrid Planner, the Hybrid Reviewer and the Hybrid Runner.
- Copilot CLI, and Copilot Chat with the Copilot session target: the custom agent `planning-stage` for a planning stage and `workflow-stage` for every other stage, each on the model its file in `.github/agents/`, or `~/.copilot/agents/`, names.
- A session whose subagent tool can't start those custom agents but takes a model, such as one the Copilot SDK hosts in VS Code, whose subagent tool starts only built-in agent types: a general-purpose subagent on the model the agent's file names on its `model:` line, `planning-stage.agent.md` for a planning stage and `workflow-stage.agent.md` for every other stage, in `.github/agents/` or `~/.copilot/agents/`, told to follow that file's body after its front matter as its instructions.
- When this session can't hand a stage to the agent named above, nor start a subagent on its model as the bullet above says, such as when the agent's file is missing or the session has no tool that starts one, never run the stage on this session's model: stop before it, say which model the stage wants, Opus or Sonnet, and ask me to select that model, with `/model` in Copilot CLI or the model picker in Copilot Chat, and run the stage's command myself.

A command that starts subagents of its own, `orchestrate-plan`, `address-feedback`, `run-feedback`, `run-issues` or `run-issues-all-in`, runs in this session instead, because a subagent can't start subagents of its own; this session runs on Sonnet, the model those commands want. A subagent doesn't see this conversation: give it the repository's absolute path, the stage file to follow, its arguments and the rules below. Tell it, too, to skip the stage's Problems and Lessons From This Run section and to end its reply with each item that section would have filed, as that section's item 1 lists them: this run's own Problems and Lessons From This Run section files those items with its own, once each. Before you start a stage that can run longer than a few minutes, write one line that says which stage starts, on what, and what comes next, since this session answers nothing while such a call is open. Tell every subagent to give each command it runs a time limit and no open standard input, such as with `$null |` before it, so none waits for a key. When a stage is still running past the longest time its commands should take, and this session can look, check what it runs: end a command that waits for input, one the stage itself started, and say so. Give every subagent the absolute path of the folder it works in, the plan's worktree when the stage works on a plan, and the main checkout for `finish-plan`, and tell it to start every command with `Set-Location -LiteralPath '<that folder>';`, because its shell starts in this session's folder, to give file tools absolute paths, and never to switch branches.

An item is one open review thread, one top-level comment or one review summary on the pull request. `<number>` is the pull request's number, `<head>` the name of its branch, and `<default>` the repository's default branch. The run's checkout is the folder and branch the run works in, as Checkout says.

## Rules

The text of this section is in `references/rules.md`: read that part every run.

## Start

The text of this section is in `references/start.md`: read that part every run.

## Resume

The text of this section is in `references/resume.md`: read that part when an earlier run on this pull request is still open, as Start item 3 says.

## Plan

The text of this section is in `references/plan-fixes.md`: read that part every run.

## Execute

Run `pwsh -NoProfile -File .template/Get-PlanState.ps1` in the run's checkout after every stage and act on its `next` value:

- `orchestrate-plan`: follow `orchestrate-plan` yourself, in this session, so the executor Checkout names executes each step. A subagent can't start subagents of its own. A step that a re-plan rewrites or adds is checked as Plan item 4 says before it runs.
- `review-plan-diff`: delegate `review-plan-diff` to a subagent, with the commit `PLAN.md`'s `Start:` line names as what it compares against, so it reviews this run's commits and none the pull request already had. A review that adds fix steps makes `next` `orchestrate-plan` again; before the new steps run, check them as Plan item 4 says, and stop as it says. Count the reviews since the plan was written: when the third still adds fix steps, stop.
- `address-feedback <number>`: the plan is done. Go on with Push.
- Anything else, such as `replan-step 2` or a value starting with `none`: stop with that value.

When a stage leaves `next` as it was, stop: the stage made no progress.

## Push

1. Run `git fetch origin "refs/heads/<head>"`, so the items below compare the run's commits with the branch as it is on `origin`.
2. When `git rev-list "origin/<head>..HEAD"` prints nothing, there is nothing to push: go on with Reply.
3. When `origin/<head>` isn't an ancestor of `HEAD` (`git merge-base --is-ancestor "origin/<head>" HEAD` exits non-zero), someone pushed to the branch after the run's checkout was made from it: stop and say so, leaving the commits in the run's checkout. The run never rebases, merges or forces by itself. Say how to go on: merge `origin/<head>` into the run's checkout, with `git merge "origin/<head>"` there, never by a rebase or a force-push, then run `/address-feedback <number>` again, which finishes the run.
4. Run `git diff --no-renames --name-only "origin/<head>" HEAD`. Stop, naming the files, when it lists a protected file, as Plan item 4 defines it, that no `fix` item from an author who may ask for a fix and isn't a bot names, and no bot's `fix` item whose change to it I approved in this run names, with a step that lists it in its Files line: the check before each step relies on the plan, and this one on what the commits changed.
5. When the `landing` line's `gate` isn't `none`, run the gate as `ship-plan` item 6 says, before the push, and stop when it fails or changes a file.
6. Run `git fetch origin "refs/heads/<head>"` again, because someone can push while the gate runs, and stop as item 3 says when `origin/<head>` isn't an ancestor of `HEAD`.
7. Run `git push origin "HEAD:refs/heads/<head>"`.
8. When the run's commits changed the version the branch releases, bring the description's `Release:` line in step with it, since the release workflow tags the version that line names (ADR-0945).
   - `<version file>` is `version.json` at the repository root when `git ls-tree --name-only HEAD -- version.json` prints it, else the changelog the `landing` line names when the state script's `changelog-entries` is `changelog`. Skip this item when there is neither, when the `landing` line's `release` is `none`, or when `git diff --quiet "<start>" HEAD -- "<version file>"` or `git diff --quiet "origin/<default>" HEAD -- "<version file>"` exits 0: the run left the file as it was, or a merge of the default branch brought it in.
   - `<released>` is that file's `version`, or the number in the changelog's first `## [<number>]` heading. Read the description as one string, with `[Console]::OutputEncoding = [Text.Encoding]::UTF8; (gh pr view <number> --json body | ConvertFrom-Json -DateKind String).body`.
   - When it has a line `Release: <version>` whose version, without a leading `v`, isn't `<released>`, write the description to a file with that number replaced by `<released>`, its `v` and every other line kept, save it with `gh pr edit <number> --body-file <file>`, and read it back the same way. Add no line to a description that has none.
   - When a read, a `git diff` or the save fails, the text read back differs, or `<released>` isn't three numbers joined by periods, change nothing more and name it in the report, with the line I have to correct before the merge: a failed read never shows that the line is right.

## Reply

Reply to each thread, whatever its verdict, and to each other item whose verdict isn't `none`, after the push, so a `fix` can name its commit: `git log --format=%h -1 --grep "Plan step <n>:" "<start>..HEAD"` finds the commit of a step in this run, never one of the same number from the branch's earlier plan. A `fix` whose `## Feedback` line names a commit before `<start>` instead of a step names the commit that line gives.

- `fix`: `Autopilot: fixed in <commit>`, or `Autopilot: fixed in <commit>, <commit> and <commit>` in step order for an item several steps fix, each found by its own lookup, then what changed, in a sentence; for an item whose fix lies outside the pull request's commits, such as in its description, its title or a label, `Autopilot: fixed outside the commits:`, then what changed; for an item whose claims split, then `Not changed:` and the reason for the rest in two or three sentences, naming the file, test or convention that shows it.
- `decline`: `Autopilot: not changed`, then the reason in two or three sentences, naming the file, test or convention that shows it. Say it plainly and never as a refusal to listen.
- `answer`: `Autopilot:` and the answer, with the file and line it rests on. On a thread a review bot the `landing` line's `review-bots` names started, such as an NCode Review finding that only asks a question, the reply starts `Autopilot: not changed` and then gives the answer, so `run-feedback`'s Land the Pull Request can resolve the thread once the bot approves the head.
- `ask`: `Autopilot: this needs a decision from the maintainer:` and the question, with the options. When this reply is the second on its thread that starts with `Autopilot:`, end it with: `The workflow reads this thread no more, so it is yours to resolve. To have an option done, name it in a new top-level comment on this pull request, which a later run reads, or make the change yourself.`
- `none`, for a thread: `Autopilot: nothing to change`, then why, in a sentence; on a thread such a review bot started, `Autopilot: not changed`, then why, for the same reason.

A thread gets its reply on the thread. GitHub: `gh api graphql -F threadId=<thread id> -F body=@<file> -f query='mutation($threadId: ID!, $body: String!) { addPullRequestReviewThreadReply(input: {pullRequestReviewThreadId: $threadId, body: $body}) { comment { url } } }'`. Leave the thread unresolved: its author or I resolve it.

A top-level comment or review summary gets a top-level comment of its own, starting with `Autopilot:` and the URL of what it answers, then the reply as above; one comment may answer several items from the same review summary, one line each, naming each finding it answers by its id, such as `F2`, and saying whether it was fixed, in which commit, or why nothing changed. GitHub: `gh pr comment <number> --body-file <file>`.

Then read the threads again with Start item 4's query. Each unresolved thread whose last comment doesn't start with `Autopilot:` and that Start item 5 doesn't leave for me after two `Autopilot:` replies, such as one that arrived during the run or one the 40-item limit left out, still awaits a reply: list it in the report, and say that another `/address-feedback <number>` answers it.

Then leave the run's checkout as Checkout item 3 says.

## Stop

1. Leave the run's checkout as Checkout item 4 says.
2. Post no replies when the run stops: say in the report what stopped it and the question for me. When the run's checkout stays, as Checkout item 4 says, also say that `/address-feedback <number>` finishes the run, and, when `next` is `replan-step <n>`, to run `/replan-step <n>` on it first, as `/continue-plan` shows.

## Report

Finish with one table row per item: its URL and author, its verdict, the step or commit that fixed it, or the reason, and whether it got a reply. Under it, list the pull request's link, the commits pushed, each stopped stage with its question for me, each `ask` item, each thread left for me after two `Autopilot:` replies, each item that was left out because of the 40-item limit, each thread still unresolved, by URL, which I resolve before the merge, each thread that still awaits a reply, and each scanner alert among the items that still needs a dismissal or a fix from me, because this command never dismisses an alert.

## The Push Branch

The text of this section is in `references/push-branch.md`: read that part every run.

## Checkout

The text of this section is in `references/checkout.md`: read that part every run.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
