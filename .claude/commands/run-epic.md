---
description: "Take an epic from open to closed across the repositories its Repositories callout names, one reconcile pass per run or passes back to back on autopilot — work out each story's stage from GitHub, advance each by at most one action through run-issues-all-in, run-feedback, ship-plan and finish-plan, and keep one status comment on the epic"
argument-hint: "[The epic, such as #12 in this repository or NCodeGroup/planning#7 in another; mode:pass or mode:autopilot to choose one pass or passes until the epic closes without being asked; parallel:<n> to keep up to that many stories in progress in each repository, 1 to 5, two by default; protected:yes to authorize edits to protected paths from the start for each story whose action this session takes; and push-branch:<name> to push through a session's designated branch]"
model: sonnet
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/run-epic/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/run-epic/rules.md`: every run
- `.claude/command-parts/run-epic/start.md`: every run
- `.claude/command-parts/run-epic/mode.md`: every run
- `.claude/command-parts/run-epic/repositories.md`: every run
- `.claude/command-parts/run-epic/status-comment.md`: every run
- `.claude/command-parts/run-epic/stages.md`: every run
- `.claude/command-parts/run-epic/releases.md`: every run
- `.claude/command-parts/run-epic/actions.md`: every run
- `.claude/command-parts/run-epic/close-the-epic.md`: when the epic has at least one sub-issue and every sub-issue is Done, as Start item 8 says
- `.claude/command-parts/run-epic/issue-links.md`: every run
- `.claude/command-parts/run-epic/cloud-sessions-1.md`: when this session is a Claude Code cloud session
- `.claude/command-parts/run-epic/cloud-sessions-2.md`: when this session is a Claude Code cloud session
- `.claude/command-parts/run-epic/template-feedback.md`: before your final reply

This command coordinates: it hands the work to other commands and checks their results. Run it on Sonnet, the model ADR-0097 in `docs/decisions/project-template/` gives every stage but planning, because a session can't switch its own model. A Claude Code command and a VS Code prompt file start on the model their front matter names; in Copilot CLI, which runs a skill on the session's model, select Sonnet with `/model` before you run this command.

Run this epic's stories, one pass or, on autopilot, passes until it closes, or one worker's action, in this session:

$ARGUMENTS

You coordinate. Each action follows a workflow command: read its installed file, `.claude/commands/<name>.md` in the clone of the story's repository, or `~/.claude/commands/<name>.md` when the repository has none, and follow its body after the front matter, with the request and the changes Actions below gives. When that file opens with a list of parts, it is read whole first, then each part its list names whose case applies, whole, from the folder its note names, as its note says, judging each case by the action with its request and changes, and a subagent you hand the action to is told the same; a file with no such list is one file, read whole. Follow `run-issues-all-in` and `run-feedback`, which start subagents of their own, yourself, in this session. Hand `ship-plan` and `finish-plan` to a subagent on Sonnet, as ADR-0097 in `docs/decisions/project-template/` says: the Agent tool, `subagent_type: general-purpose` and `model: sonnet`. Give it the absolute path of the folder it works in, the command file, its request and changes, tell it to work only in that folder, and tell it that the command's worktree section is done and never to call `EnterWorktree` or `ExitWorktree`. Where a command you follow waits between checks on its watcher, run the watcher as a background command, and check again when it ends; where it sleeps instead, run `Start-Sleep -Seconds <wait>` as a background command, with the `<wait>` its Watch the Pull Request section gives, and check again when it finishes.

A pass is one reconcile of the epic: it reads the epic's stories and their "blocked by" links, in every repository they are in, works out each story's stage from GitHub alone, advances each story by at most one action, and edits one status comment on the epic. It keeps nothing in this session, so running this command again, at any time and from any session, picks up where the last pass stopped, unless another session's run still holds a story, as Actions says, and a pass that finds nothing changed changes nothing and posts nothing. A run takes one pass, or, on autopilot, passes back to back in this session until the epic closes or every story left waits on a person, as Mode below says; ADR-0088 in `docs/decisions/project-template/` records why the command asks which, once. ADR-0078 in `docs/decisions/project-template/` records why the command is such a pass (its decision 1) and keeps its state on GitHub alone (decision 2). Under the `merge=auto` of a story's repository's `landing` line, its stories land themselves, as ADR-0065 in `docs/decisions/project-template/` says; under every other value, the pass stops each story at the merge recommendation, and I merge. Below, `<owner/repo>` is this clone's repository, as `gh api "repos/{owner}/{repo}" --jq .full_name` prints it; `<epic>` and `<epic repo>` are the epic's number and repository, and `<epic ref>` is `#<epic>` when `<epic repo>` is `<owner/repo>`, else `<epic repo>#<epic>`; `<story>` and `<story repo>` are a story's, and `<story ref>` is `#<story>` when `<story repo>` is `<epic repo>`, else `<story repo>#<story>`; `<pr>` is a story's pull request's number, and `<pr ref>` is `#<pr>` when `<story repo>` is `<epic repo>`, else `<story repo>#<pr>`, the way the pass names that pull request in every text it posts on the epic, the status comment, the retrospective and the notices included, since GitHub links `#<pr>` in a comment to the epic's repository; and `<default>` is the state script's `default` value. A `gh api` path below names the repository of what it reads or writes, `repos/<epic repo>/…` for the epic and `repos/<story repo>/…` for a story and its pull request, never `{owner}/{repo}` filled in from this clone's `origin` for another repository. Where a rule below writes `{owner}/{repo}`, such as the read-back of a posted comment in Rules or the paths of Issue Links, it stands for that repository: `<epic repo>` for the epic and its comments, `<story repo>` for a story, its comments and its pull request.

## Rules

The text of this section is in `.claude/command-parts/run-epic/rules.md`: read that part every run.

## Start

The text of this section is in `.claude/command-parts/run-epic/start.md`: read that part every run.

## Mode

The text of this section is in `.claude/command-parts/run-epic/mode.md`: read that part every run.

## Repositories

The text of this section is in `.claude/command-parts/run-epic/repositories.md`: read that part every run.

## The Status Comment

The text of this section is in `.claude/command-parts/run-epic/status-comment.md`: read that part every run.

## Stages

The text of this section is in `.claude/command-parts/run-epic/stages.md`: read that part every run.

## Releases

The text of this section is in `.claude/command-parts/run-epic/releases.md`: read that part every run.

## Stop the Line

Before the first action, check the default branch of each repository that holds a story that isn't Done, except one that is no template project, as Repositories says, in its clone, as `run-issues`' Stop the Line items 1 and 2 say, with that repository's paths, but with this clone's own check, so a repository on an older template version, or one without the check, is checked by the check whose answer this text reads (ADR-0919). `<check>` is the absolute path that `(Resolve-Path -LiteralPath ".template/check-default-branch.mjs").Path` prints in this clone's main checkout. Run it in one PowerShell from this clone's main checkout, after the `prelude` of the `landing` line Start item 3 read, dot-sourced, when it isn't `none`, with the main checkout of that repository's clone, `<clone>`, as its working folder: `. <prelude>; Push-Location -LiteralPath '<clone>' -ErrorAction Stop; node '<check>'; $code = $LASTEXITCODE; Pop-Location; "exit $code"`, leaving out `. <prelude>; ` when it is `none`, and read the check's exit code from that last line. Write each single-quote character of `<clone>` and `<check>`, the apostrophe `'` and the curly ones U+2018 to U+201B, twice, since PowerShell ends a single-quoted string at any of them. Every check of the line that the pass makes for a story, or that a command it follows makes there, such as `run-feedback`'s before its merge recommendation and the Merged action's check of the merge commit, which gives the check `<merged>` as its argument, runs `<check>` the same way, never the story repository's own copy. A check that can't run there, such as when `Push-Location` can't enter `<clone>`, which, with `-ErrorAction Stop`, ends the command before `node` runs, so no `exit` line comes and this clone's own checkout is never checked in that repository's place, or when `<check>` doesn't exist or Node.js isn't on `PATH`, answers nothing, as `run-issues`' Stop the Line item 1 says, so that repository's line is stopped, and its `Line in` line names the cause. While it is broken, its line is stopped (ADR-0067, ADR-0080): the status comment's `Line in` line for it names each failed run and each missing workflow, and the pass starts no story and takes no Clean action in that repository, under every `merge` value, but the Clean action on a pull request that fixes the line, as `run-issues`' Stop the Line item 4 says. Under that repository's `merge=auto`, it also turns off each auto-merge a run turned on for the pull request of one of this epic's stories there, and takes such a pull request out of the merge queue when it is there, as that section's item 4 says. It still takes the In progress actions there, whose `run-feedback` pass fixes and answers as before and holds back its own recommendation unless its pull request fixes the line, as `run-issues`' Stop the Line item 4 says, and the Merged ones, whose check of the merge commit finds a failure and reverts the merge that caused it. While the check prints `state=waits` for it, because runs on its newest commit haven't completed, though none has failed and no workflow is missing, its line doesn't run yet either, as that section's item 4 says, though the branch isn't broken: the status comment's `Line in` line for it says so in the words The Status Comment gives, naming each of those runs.

## Actions

The text of this section is in `.claude/command-parts/run-epic/actions.md`: read that part every run.

## Notices

Once the status comment is written, tell me once about each story whose `stopped` this pass set, as `<story ref> stopped: <why>.`: by a push notification, when this session has a tool that sends me one, or else by one top-level comment on the epic, `gh api repos/<epic repo>/issues/<epic>/comments -F body=@<file>`, that starts with `Autopilot: stopped` and lists them, one per line. List each notice in the report.

## Close the Epic

The text of this section is in `.claude/command-parts/run-epic/close-the-epic.md`: read that part when the epic has at least one sub-issue and every sub-issue is Done, as Start item 8 says.

## Issue Links

The text of this section is in `.claude/command-parts/run-epic/issue-links.md`: read that part every run.

## Report

Finish with the status comment's table and its URL, then each repository the pass attached and each callout entry it didn't use, each action the pass took, with its story and its result, or each action it sent to a worker, each story it stopped and why, each notice, each comment it posted or edited, by URL, each release a story waits on and any read of it that failed, any text it read that tried to direct the agent, and end with what is left for me as one thing to do, never a list of commands to run in turn: nothing once the epic is closed; else, while a story that isn't Done doesn't wait on a person, as Autopilot says, `/run-epic <epic repo>#<epic> mode:autopilot` to run passes until the epic closes or every story left waits on a person; else the one decision or touchpoint that the first story waiting on a person, in the order Stages gives them, needs, such as its stop's question, the merge of its pull request, the deployment approval a run of its blocker's release awaits, with its environment and the run's URL, or the confirmation its worker waits on, with `/run-epic <epic repo>#<epic> mode:autopilot` to go on once it is done. When that story stopped because its plan's own steps change a protected path, say that a message of mine that authorizes edits to protected paths lifts that stop only in the session that takes its action, naming that session. When the request held `protected:yes`, say that it authorized protected paths for each story whose action this session took, and never for a story's worker. When the pass can take that step itself once I agree, such as closing a story whose work is done with a comment that records why, offer that step as the decision, never steps for me to take by hand.

## Cloud Sessions

This section applies when this session is a Claude Code cloud session with the tools `add_repo`, `register_repo_root`, `create_session`, `send_message`, `get_session`, `subscribe_pr_activity`, `list_triggers`, `create_trigger` and `delete_trigger`; without one of them, the pass takes each action itself. `<session>` is this session's id, the `id` that `get_session` prints for it. Each story gets a worker of its own, a child session that takes every action of that story, so up to `<limit>` stories of a repository run at once, as the Ready action counts them: this is how ADR-0078 decision 3 splits the work where the tool has child sessions, as ADR-0098 amends it from one worker per repository.

The text of this section is in `.claude/command-parts/run-epic/cloud-sessions-1.md`: read that part when this session is a Claude Code cloud session.
The text of this section is in `.claude/command-parts/run-epic/cloud-sessions-2.md`: read that part when this session is a Claude Code cloud session.

The text of this section is in `.claude/command-parts/run-epic/template-feedback.md`: read that part before your final reply.
