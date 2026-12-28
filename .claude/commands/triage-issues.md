---
description: "List a set of GitHub issues, judge which are ready to plan, and suggest the plans to make"
argument-hint: "[Which open issues, such as a label, a milestone, an assignee, search words, epic:#12 for an epic's stories, or epic:<owner/repo>#12 for the stories here of an epic in another repository]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/triage-issues/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/triage-issues/steps-1.md`: every run
- `.claude/command-parts/triage-issues/steps-2.md`: every run
- `.claude/command-parts/triage-issues/steps-3.md`: every run
- `.claude/command-parts/triage-issues/definition-of-ready.md`: when step 4 judges an issue's readiness
- `.claude/command-parts/triage-issues/issue-links.md`: every run
- `.claude/command-parts/triage-issues/open-pull-requests.md`: before step 4 judges any issue
- `.claude/command-parts/triage-issues/board.md`: when you reach step 6
- `.claude/command-parts/triage-issues/community-labels.md`: when step 3 reads the contribution policy
- `.claude/command-parts/triage-issues/issue-kinds.md`: when step 4 judges an issue's kind
- `.claude/command-parts/triage-issues/template-feedback.md`: before your final reply

Triage these issues so I can choose which to plan:

$ARGUMENTS

Change no files, write no `PLAN.md` and post nothing to any issue: each plan comes later, from its own plan-issue run, and each issue offered to the community from an offer-issues run, which labels it and posts its brief once I confirm. The one change triage makes is on the board, in step 6.

The text of this section is in `.claude/command-parts/triage-issues/steps-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/triage-issues/steps-2.md`: read that part every run.
The text of this section is in `.claude/command-parts/triage-issues/steps-3.md`: read that part every run.

## The Definition of Ready

The text of this section is in `.claude/command-parts/triage-issues/definition-of-ready.md`: read that part when step 4 judges an issue's readiness.

## Issue Links

The text of this section is in `.claude/command-parts/triage-issues/issue-links.md`: read that part every run.

## Open Pull Requests

The text of this section is in `.claude/command-parts/triage-issues/open-pull-requests.md`: read that part before step 4 judges any issue.

## The Board

The text of this section is in `.claude/command-parts/triage-issues/board.md`: read that part when you reach step 6.

## Community Labels

The text of this section is in `.claude/command-parts/triage-issues/community-labels.md`: read that part when step 3 reads the contribution policy.

## Choosing the Kind of Plan

The text of this section is in `.claude/command-parts/triage-issues/issue-kinds.md`: read that part when step 4 judges an issue's kind.

The text of this section is in `.claude/command-parts/triage-issues/template-feedback.md`: read that part before your final reply.
