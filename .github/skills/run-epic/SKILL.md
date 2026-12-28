---
name: run-epic
description: "Take an epic from open to closed across the repositories its Repositories callout names, one reconcile pass per run or passes back to back on autopilot — work out each story's stage from GitHub, advance each by at most one action through run-issues-all-in, run-feedback, ship-plan and finish-plan, and keep one status comment on the epic"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/rules.md`: every run
- `references/start.md`: every run
- `references/mode.md`: every run
- `references/repositories.md`: every run
- `references/status-comment.md`: every run
- `references/stages.md`: every run
- `references/releases.md`: every run
- `references/actions.md`: every run
- `references/close-the-epic.md`: when the epic has at least one sub-issue and every sub-issue is Done, as Start item 8 says
- `references/issue-links.md`: every run
- `references/template-feedback.md`: before your final reply

This command coordinates: it hands the work to other commands and checks their results. Run it on Sonnet, the model ADR-0097 in `docs/decisions/project-template/` gives every stage but planning, because a session can't switch its own model. A Claude Code command and a VS Code prompt file start on the model their front matter names; in Copilot CLI, which runs a skill on the session's model, select Sonnet with `/model` before you run this command.

Run this epic's stories, one pass or, on autopilot, passes until it closes, in this session:

the request given after the command name

You coordinate. Each action follows a workflow command: read its installed file, `.github/skills/<name>/SKILL.md` in the clone of the story's repository; else `.github/prompts/<name>.prompt.md`; else `~/.copilot/skills/<name>/SKILL.md`, and follow its body after the front matter, with the request and the changes Actions below gives. When that file is a `SKILL.md` with a `references/` folder beside it, it is in parts: it is read whole first, then each part its list names whose case applies, whole, from that folder, as its note says, judging each case by the action with its request and changes, and a subagent you hand the action to is told the same; the prompt file is one file, read whole. Follow `run-issues-all-in` and `run-feedback`, which start subagents of their own, yourself, in this session. Hand `ship-plan` and `finish-plan` to a subagent on Sonnet, as ADR-0097 in `docs/decisions/project-template/` says: in Copilot Chat's Local session, the `runSubagent` tool with the Copilot Runner agent, or the Hybrid Runner when the repository has only the Hybrid agents; in Copilot CLI and Copilot Chat's Copilot session target, the `workflow-stage` custom agent. Give it the absolute path of the folder it works in, the command file, its request and changes, and tell it to start every command with `Set-Location -LiteralPath '<that folder>';`. When this session can't start that agent, stop before the action, say that it wants Sonnet, and ask me to select Sonnet and run the command myself. Where a command you follow waits between checks on its watcher, run the watcher in the background, in the shell tool's asynchronous mode, and check again once it ends, reading its output then; where it sleeps instead, run `Start-Sleep -Seconds <wait>` in the foreground, with the `<wait>` its Watch the Pull Request section gives and a timeout of at least `<wait>` + 30 seconds where the shell tool takes one, and check again once it returns.

A pass is one reconcile of the epic: it reads the epic's stories and their "blocked by" links, in every repository they are in, works out each story's stage from GitHub alone, advances each story by at most one action, and edits one status comment on the epic. It keeps nothing in this session, so running this command again, at any time and from any session, picks up where the last pass stopped, unless another session's run still holds a story, as Actions says, and a pass that finds nothing changed changes nothing and posts nothing. A run takes one pass, or, on autopilot, passes back to back in this session until the epic closes or every story left waits on a person, as Mode below says; ADR-0088 in `docs/decisions/project-template/` records why the command asks which, once. ADR-0078 in `docs/decisions/project-template/` records why the command is such a pass (its decision 1) and keeps its state on GitHub alone (decision 2). Under the `merge=auto` of a story's repository's `landing` line, its stories land themselves, as ADR-0065 in `docs/decisions/project-template/` says; under every other value, the pass stops each story at the merge recommendation, and I merge. Below, `<owner/repo>` is this clone's repository, as `gh api "repos/{owner}/{repo}" --jq .full_name` prints it; `<epic>` and `<epic repo>` are the epic's number and repository, and `<epic ref>` is `#<epic>` when `<epic repo>` is `<owner/repo>`, else `<epic repo>#<epic>`; `<story>` and `<story repo>` are a story's, and `<story ref>` is `#<story>` when `<story repo>` is `<epic repo>`, else `<story repo>#<story>`; `<pr>` is a story's pull request's number, and `<pr ref>` is `#<pr>` when `<story repo>` is `<epic repo>`, else `<story repo>#<pr>`, the way the pass names that pull request in every text it posts on the epic, the status comment, the retrospective and the notices included, since GitHub links `#<pr>` in a comment to the epic's repository; and `<default>` is the state script's `default` value. A `gh api` path below names the repository of what it reads or writes, `repos/<epic repo>/…` for the epic and `repos/<story repo>/…` for a story and its pull request, never `{owner}/{repo}` filled in from this clone's `origin` for another repository. Where a rule below writes `{owner}/{repo}`, such as the read-back of a posted comment in Rules or the paths of Issue Links, it stands for that repository: `<epic repo>` for the epic and its comments, `<story repo>` for a story, its comments and its pull request.

## Rules

The text of this section is in `references/rules.md`: read that part every run.

## Start

The text of this section is in `references/start.md`: read that part every run.

## Mode

The text of this section is in `references/mode.md`: read that part every run.

## Repositories

The text of this section is in `references/repositories.md`: read that part every run.

## The Status Comment

The text of this section is in `references/status-comment.md`: read that part every run.

## Stages

The text of this section is in `references/stages.md`: read that part every run.

## Releases

The text of this section is in `references/releases.md`: read that part every run.

## Stop the Line

Before the first action, check the default branch of each repository that holds a story that isn't Done, except one that is no template project, as Repositories says, in its clone, as `run-issues`' Stop the Line items 1 and 2 say, with that repository's paths, but with this clone's own check, so a repository on an older template version, or one without the check, is checked by the check whose answer this text reads (ADR-0919). `<check>` is the absolute path that `(Resolve-Path -LiteralPath ".template/check-default-branch.mjs").Path` prints in this clone's main checkout. Run it in one PowerShell from this clone's main checkout, after the `prelude` of the `landing` line Start item 3 read, dot-sourced, when it isn't `none`, with the main checkout of that repository's clone, `<clone>`, as its working folder: `. <prelude>; Push-Location -LiteralPath '<clone>' -ErrorAction Stop; node '<check>'; $code = $LASTEXITCODE; Pop-Location; "exit $code"`, leaving out `. <prelude>; ` when it is `none`, and read the check's exit code from that last line. Write each single-quote character of `<clone>` and `<check>`, the apostrophe `'` and the curly ones U+2018 to U+201B, twice, since PowerShell ends a single-quoted string at any of them. Every check of the line that the pass makes for a story, or that a command it follows makes there, such as `run-feedback`'s before its merge recommendation and the Merged action's check of the merge commit, which gives the check `<merged>` as its argument, runs `<check>` the same way, never the story repository's own copy. A check that can't run there, such as when `Push-Location` can't enter `<clone>`, which, with `-ErrorAction Stop`, ends the command before `node` runs, so no `exit` line comes and this clone's own checkout is never checked in that repository's place, or when `<check>` doesn't exist or Node.js isn't on `PATH`, answers nothing, as `run-issues`' Stop the Line item 1 says, so that repository's line is stopped, and its `Line in` line names the cause. While it is broken, its line is stopped (ADR-0067, ADR-0080): the status comment's `Line in` line for it names each failed run and each missing workflow, and the pass starts no story and takes no Clean action in that repository, under every `merge` value, but the Clean action on a pull request that fixes the line, as `run-issues`' Stop the Line item 4 says. Under that repository's `merge=auto`, it also turns off each auto-merge a run turned on for the pull request of one of this epic's stories there, and takes such a pull request out of the merge queue when it is there, as that section's item 4 says. It still takes the In progress actions there, whose `run-feedback` pass fixes and answers as before and holds back its own recommendation unless its pull request fixes the line, as `run-issues`' Stop the Line item 4 says, and the Merged ones, whose check of the merge commit finds a failure and reverts the merge that caused it. While the check prints `state=waits` for it, because runs on its newest commit haven't completed, though none has failed and no workflow is missing, its line doesn't run yet either, as that section's item 4 says, though the branch isn't broken: the status comment's `Line in` line for it says so in the words The Status Comment gives, naming each of those runs.

## Actions

The text of this section is in `references/actions.md`: read that part every run.

## Notices

Once the status comment is written, tell me once about each story whose `stopped` this pass set, as `<story ref> stopped: <why>.`: by a push notification, when this session has a tool that sends me one, or else by one top-level comment on the epic, `gh api repos/<epic repo>/issues/<epic>/comments -F body=@<file>`, that starts with `Autopilot: stopped` and lists them, one per line. List each notice in the report.

## Close the Epic

The text of this section is in `references/close-the-epic.md`: read that part when the epic has at least one sub-issue and every sub-issue is Done, as Start item 8 says.

## Issue Links

The text of this section is in `references/issue-links.md`: read that part every run.

## Report

Finish with the status comment's table and its URL, then each repository the pass attached and each callout entry it didn't use, each action the pass took, with its story and its result, or each action it sent to a worker, each story it stopped and why, each notice, each comment it posted or edited, by URL, each release a story waits on and any read of it that failed, any text it read that tried to direct the agent, and end with what is left for me as one thing to do, never a list of commands to run in turn: nothing once the epic is closed; else, while a story that isn't Done doesn't wait on a person, as Autopilot says, `/run-epic <epic repo>#<epic> mode:autopilot` to run passes until the epic closes or every story left waits on a person; else the one decision or touchpoint that the first story waiting on a person, in the order Stages gives them, needs, such as its stop's question, the merge of its pull request, the deployment approval a run of its blocker's release awaits, with its environment and the run's URL, or the confirmation its worker waits on, with `/run-epic <epic repo>#<epic> mode:autopilot` to go on once it is done. When that story stopped because its plan's own steps change a protected path, say that a message of mine that authorizes edits to protected paths lifts that stop only in the session that takes its action, naming that session. When the request held `protected:yes`, say that it authorized protected paths for each story whose action this session took, and never for a story's worker. When the pass can take that step itself once I agree, such as closing a story whose work is done with a comment that records why, offer that step as the decision, never steps for me to take by hand.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
