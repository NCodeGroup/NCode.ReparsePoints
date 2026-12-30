---
description: "Run address-feedback on one pull request round after round until it merges or closes — fix, push, comment /review so NCode Review reviews the new commits, wait for its review and new comments, and recommend the merge"
argument-hint: "[The pull request, such as #42, owner/repo#42 or its URL, optionally only:<login> or exclude:<login>, wait:<hours> to change the 24-hour wait with nothing to answer, and push-branch:<name> for a session's designated branch]"
model: sonnet
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/run-feedback/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/run-feedback/rules.md`: every run
- `.claude/command-parts/run-feedback/each-pass-1.md`: every run
- `.claude/command-parts/run-feedback/each-pass-2.md`: every run
- `.claude/command-parts/run-feedback/watch-pull-request.md`: every run
- `.claude/command-parts/run-feedback/recommend-the-merge.md`: every run
- `.claude/command-parts/run-feedback/ncode-review-findings.md`: every run
- `.claude/command-parts/run-feedback/checks-on-the-head.md`: every run
- `.claude/command-parts/run-feedback/required-approval.md`: before you recommend a merge
- `.claude/command-parts/run-feedback/land-pull-request-1.md`: under the `landing` line's `merge=auto`, `merge=invalid` or `merge=unenforceable`, and before you recommend a merge where the project runs NCode Review
- `.claude/command-parts/run-feedback/land-pull-request-2.md`: under the `landing` line's `merge=auto`
- `.claude/command-parts/run-feedback/stop-the-line-1.md`: before you recommend a merge, and under the `landing` line's `merge=auto`
- `.claude/command-parts/run-feedback/stop-the-line-2.md`: before you recommend a merge, and under the `landing` line's `merge=auto`
- `.claude/command-parts/run-feedback/template-feedback.md`: before your final reply

This command coordinates: it hands the work to other commands and checks their results. Run it on Sonnet, the model ADR-0097 in `docs/decisions/project-template/` gives every stage but planning, because a session can't switch its own model. A Claude Code command and a VS Code prompt file start on the model their front matter names; in Copilot CLI, which runs a skill on the session's model, select Sonnet with `/model` before you run this command.

Handle every open comment and discussion on this pull request, round after round, in this session, until it merges or closes:

$ARGUMENTS

You coordinate. Each round is one pass of `address-feedback`: read its installed file, `.claude/commands/address-feedback.md` in the repository, or `~/.claude/commands/address-feedback.md` when the repository has none, and follow its body after the front matter yourself, in this session, with the request above less its `wait:<hours>` word, and with the changes listed under Each Pass below. When that file opens with a list of parts, read it whole first, then each part its list names whose case applies, whole, from the folder its note names, as its note says, judging each case by this pass with the changes under Each Pass; a file with no such list is one file, read whole. Between passes, run the watcher that Watch the Pull Request below gives as a background command, and run the next pass when it ends; where that section says to sleep instead, run `Start-Sleep -Seconds <wait>` as a background command, with the `<wait>` that Watch the Pull Request below gives, and run the next pass when it finishes.

`<number>`, `<head>`, `<default>`, an item, its verdicts and the run's checkout are as `address-feedback` defines them.

## Rules

The text of this section is in `.claude/command-parts/run-feedback/rules.md`: read that part every run.

## Start

1. Take a `wait:<hours>` word, such as `wait:72`, out of the request. It sets the wait limit: how long the run waits with nothing to answer, 24 hours when the request has no such word.
2. Run the first pass now, as Each Pass says. In the run summary its Start item 6 shows, also say: that the run watches the pull request until it merges or closes, as Watch the Pull Request says, checking it about every minute while a check run or a review is pending and backing off to every five minutes while nothing moves, and stops once it has waited the wait limit, in hours, with nothing to answer; that besides the comments, each pass fixes what holds the pull request back in the order Watch the Pull Request gives: a conflict or an out-of-date branch, failing checks and code scanning alerts on its changes, and lists a secret scanning alert on its commits for me; that each pass that pushes fixes is a round, and costs about one plan run on Opus, one orchestrate-plan run and up to three reviews; that it recommends the merge in a comment after a pass that leaves every item fixed, declined, answered or put to me, once NCode Review's review of the last push it asked for is in, or, before any round, after a pass that finds no item once NCode Review's review of the pull request's head commit is in, and still judges, fixes and answers every item that comes after; and, when the project runs NCode Review, as NCode Review Findings below says, that it comments `/review` after each push of its first `max-review-rounds` rounds, the `landing` line's value, so the bot reviews the new commits, and waits for that review, and after each push that only merges the default branch in, whatever the rounds, because the ruleset's approval must be of the last push, and after those rounds asks for no further review but still fixes and replies; and that it judges every one of the bot's findings, nits included, fixes each that holds and replies at most twice on each of its threads. Say too that, unless the `landing` line says `follow-ups=none`, after each push it adds a `Closes` line to the pull request's description for each open follow-up issue the pull request's work completes, and that once the pull request merges, each one it only partly completes gets a comment and its body rewritten to describe what remains. When the `landing` line says `merge=auto`, say too that the run lands the pull request itself once it is clean, as Land the Pull Request says, never pressing merge, and that once it merges it finishes its plan, when one of this clone's worktrees holds it, and waits for every Actions run on the merge commit, as Stop the Line says; but first try the alert reads as Watch the Pull Request item 4 says of the run summary. When it says `merge=invalid` or `merge=unenforceable`, say that the run lands as under `merge=person`, and why. Under every `merge` value, say too that the run recommends no merge while an Actions run on the default branch's newest commit has failed, re-running it once, as Stop the Line says, apart from a pull request whose plan names each failed run as a run it fixes, which it recommends, and lands under `merge=auto`, without re-running those runs.

## Each Pass

The text of this section is in `.claude/command-parts/run-feedback/each-pass-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/run-feedback/each-pass-2.md`: read that part every run.

## Wait

Check the pull request as Watch the Pull Request says: wait between passes on its watcher, or sleep `<wait>` seconds where it says to, as the introduction says. Note the time with `Get-Date` at the first pass, and again at each pass that finds an item.

NCode Review's review of `<pushed>` is awaited after each pass that posted a `/review` comment, as Push says, because that review is the one this run waits for before it recommends the merge. At each later check, before its pass, run `gh api "repos/{owner}/{repo}/commits/<pushed>/check-runs?check_name=Code%20review" --jq '[.check_runs[] | select(.app.slug == "ncode-review" and .status == "completed" and .started_at > "<requested>")] | length'`: NCode Review completes its `Code review` check run on the commit it reviewed once it has posted the review, or once the review failed. `<requested>` is the `created_at` of the `/review` comment that asked for it, which `gh api "repos/{owner}/{repo}/issues/comments/<comment id>" --jq .created_at` prints, with the id at the end of the URL that posting it printed: a head whose finding this run declined or answered already has the completed review that raised it, which came before the request. When that read fails, the review hasn't arrived at this check. When it prints a number above 0, the review has arrived: the pass reads its findings. While that review hasn't arrived, also read the review workflow's runs started since it was asked for: `gh api "repos/{owner}/{repo}/actions/workflows/code-review.yml/runs?created=%3E%3D<requested>&per_page=100&page=<n>"`, one page at a time until a page holds fewer than 100, where `<requested>` is the `created_at` of the `/review` comment that asked for the review, which `gh api "repos/{owner}/{repo}/issues/comments/<comment id>" --jq .created_at` prints, with `<comment id>` from the URL the post printed, or, for the review that opening the pull request started, the pull request's `created_at`. A run that a comment started is filed under the default branch's commit, so it shows among no check runs of the head (ADR-0938 in `docs/decisions/project-template/`). Keep each run whose `event` is `issue_comment` or `pull_request_target`, whose `display_title` is the pull request's title and whose `conclusion` isn't `skipped`, as the run of any comment that asks for no review is. When the newest of them has completed with the `conclusion` `failure`, `timed_out` or `startup_failure`, the review failed: stop awaiting it, post no further `/review` request for that push, and say so, with the run's `html_url`, at this check, in the merge recommendation when one is posted, and in the report. When that read fails, it answers nothing: go on awaiting the review. A completed review can have reviewed nothing although its check run is `neutral` and titled `No findings` (ADR-0957 in `docs/decisions/project-template/`): before you count a head as reviewed, read NCode Review's own summaries of it, its pull request reviews and top-level comments on that head, whose author is `ncode-review[bot]`, or `ncode-review` where the read leaves the suffix out, never anyone else's. The head is reviewed once any one of them, not only the newest, shows that every reviewer that review started ran (ADR-0965): a later review of the same head whose reviewer failed doesn't take that back, though each finding it raised is answered as any other. Otherwise, when the newest summary says that a reviewer failed or that nothing was reviewed, such as `hygiene failed (Response is below its minimum.), so nothing was reviewed`, the head isn't reviewed, whatever its check run says: post one more `/review` comment for that head and await it as after a push, unless this run already did so for that head. When that review says the same, ask no more for that head, recommend no merge of it, and name the failure, with the summary's URL, at this check and in the report. When the read fails, the head isn't reviewed yet: read again at the next check. When an hour has passed since the time Push noted, stop awaiting it, and say in the report that NCode Review didn't review `<pushed>` within an hour.

With no item and no review awaited, end the run once the wait limit has passed since the time you noted: say that the pull request waited the wait limit with nothing to answer, and go on with Report. The pull request stays open as it is.

## Watch the Pull Request

The text of this section is in `.claude/command-parts/run-feedback/watch-pull-request.md`: read that part every run.

## Recommend the Merge

The text of this section is in `.claude/command-parts/run-feedback/recommend-the-merge.md`: read that part every run.

## NCode Review Findings

The text of this section is in `.claude/command-parts/run-feedback/ncode-review-findings.md`: read that part every run.

## Checks on the Head

The text of this section is in `.claude/command-parts/run-feedback/checks-on-the-head.md`: read that part every run.

## The Required Approval

The text of this section is in `.claude/command-parts/run-feedback/required-approval.md`: read that part before you recommend a merge.

## Land the Pull Request

The text of this section is in `.claude/command-parts/run-feedback/land-pull-request-1.md`: read that part under the `landing` line's `merge=auto`, `merge=invalid` or `merge=unenforceable`, and before you recommend a merge where the project runs NCode Review.
The text of this section is in `.claude/command-parts/run-feedback/land-pull-request-2.md`: read that part under the `landing` line's `merge=auto`.

## Stop the Line

The text of this section is in `.claude/command-parts/run-feedback/stop-the-line-1.md`: read that part before you recommend a merge, and under the `landing` line's `merge=auto`.
The text of this section is in `.claude/command-parts/run-feedback/stop-the-line-2.md`: read that part before you recommend a merge, and under the `landing` line's `merge=auto`.

## Stop

1. When a pass stopped in `address-feedback`, its Stop has run: post nothing more.
2. Say in the report what stopped the run and the question for me. The pull request stays open as it is.

## Report

Finish with one table row per item across every pass: its URL and author, its verdict, the step or commit that fixed it, or the reason, whether it got a reply, and the pass it was in. Under it, list the pull request's link; how the run ended (merged, closed, the wait limit, or a stop and its question for me); the rounds and the commits each pushed; each `/review` comment and whether NCode Review answered it; the merge recommendation's link; each thread still unresolved when the run ended; each NCode Review finding the run listed for me instead of acting on, with its severity; each item on a protected path, with whether I approved its change; each `ask` item; each item left out because of the 40-item limit; each scanner alert that still needs a dismissal or a fix from me; each code scanning alert the run left for me and each secret scanning alert it named, by URL; and each read of the security alerts that failed, naming the call. Also list each `Closes` line Push added to the description, and each issue the work partly completes, with whether it got its comment. Under `merge=auto`, also list whether the run turned auto-merge on, with its method, each notice it posted, by URL, the plan it finished, and the merge commit, with whether its runs passed and the revert pull request when one failed. Under every `merge` value, also list each merge recommendation the line held back, with its notice's URL and whether the run posted the recommendation later. End the report with what is left for me as one thing to do, never a list of commands to run in turn, naming only the touchpoints the workflow requires, such as my merge: nothing when the pull request closed, or merged and no worktree of this clone still holds its plan, as Each Pass item 1 finds it; `/finish-plan <name>` when it merged and the worktree `.claude/worktrees/<name>` still holds its plan; the decision a stop's question asks for, with `/run-feedback <number>` to go on once I have answered; my merge when the run recommended it and then waited the wait limit, with `/finish-plan <name>` after it when such a worktree holds the plan; otherwise `/run-feedback <number>`, which goes on where this run ended.

The text of this section is in `.claude/command-parts/run-feedback/template-feedback.md`: read that part before your final reply.
