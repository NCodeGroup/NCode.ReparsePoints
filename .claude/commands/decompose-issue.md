---
description: "Split an epic, or an issue too large for one plan, into ready stories filed with their types, as sub-issues of the epic, with their blocked-by links; an epic in the planning repository gets public stories that stand on their own"
argument-hint: "[The epic or large issue to split, such as #12, or an epic in the planning repository, such as NCodeGroup/planning#7]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/decompose-issue/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/decompose-issue/steps-1.md`: every run
- `.claude/command-parts/decompose-issue/steps-2.md`: every run
- `.claude/command-parts/decompose-issue/definition-of-ready.md`: when step 3 splits the work into stories
- `.claude/command-parts/decompose-issue/story-bodies.md`: when step 3 splits the work into stories
- `.claude/command-parts/decompose-issue/dependent-issues.md`: when step 3 splits the work into stories
- `.claude/command-parts/decompose-issue/issue-links.md`: every run
- `.claude/command-parts/decompose-issue/github-rest.md`: whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/decompose-issue/template-feedback.md`: before your final reply

Split this epic, or this issue too large for one plan, into stories that each fit one plan:

$ARGUMENTS

This command files issues and edits the epic's body; it changes no file, writes no `PLAN.md` and plans nothing: each story is planned later, by its own plan-issue run.

The text of this section is in `.claude/command-parts/decompose-issue/steps-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/decompose-issue/steps-2.md`: read that part every run.

## The Definition of Ready

The text of this section is in `.claude/command-parts/decompose-issue/definition-of-ready.md`: read that part when step 3 splits the work into stories.

## Story Bodies

The text of this section is in `.claude/command-parts/decompose-issue/story-bodies.md`: read that part when step 3 splits the work into stories.

## Dependent Issues

The text of this section is in `.claude/command-parts/decompose-issue/dependent-issues.md`: read that part when step 3 splits the work into stories.

## Issue Links

The text of this section is in `.claude/command-parts/decompose-issue/issue-links.md`: read that part every run.

The text of this section is in `.claude/command-parts/decompose-issue/github-rest.md`: read that part whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/decompose-issue/template-feedback.md`: read that part before your final reply.
