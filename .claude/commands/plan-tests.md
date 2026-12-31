---
description: "Plan tests for risky or untested code"
argument-hint: "[Module, feature or folder to cover]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-tests/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-tests/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-tests/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-tests/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-tests/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-tests/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-tests/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-tests/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Plan tests for:

$ARGUMENTS

1. Map the public behavior of the area: entry points, inputs, outputs, side effects and error paths.
2. Find what existing tests cover and what they miss. Rank the gaps by risk: complex logic, past bugs (check `git log` for fixes in these files), data-loss or security paths, boundary values.
3. Choose the test level for each gap (unit or integration), using the project's existing framework, fixtures, helpers and naming.
4. For each test, state the scenario and the exact expected result, precisely enough to write without seeing this conversation.
5. Group the tests into steps of one test file each; each step's Done-when runs that file.
6. If a test would fail because the code is wrong, don't plan a fix — list it under Review checklist as a suspected bug. A new fuzz target is the exception where the project's CI runs it, since CI stays red while a defect it finds is there: run the target while you plan, for as long as one CI run does. When it finds a defect, plan the fix in this plan, in steps before the one that adds the target, with the failing input kept as a regression test that fails without the fix. When the fix doesn't fit this plan, such as one that needs a design of its own, leave the target out, and list under `## Follow-ups` the defect with its failing input, and the target, which waits for that fix. Record under Decisions which you chose and why. When you can't run the target here, say so under Decisions, and have the step that adds it run it for as long as CI does and escalate with the failing input when it finds a defect.

The text of this section is in `.claude/command-parts/plan-tests/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-tests/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-tests/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-tests/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-tests/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-tests/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-tests/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-tests/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-tests/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-tests/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-tests/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-tests/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-tests/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-tests/template-feedback.md`: read that part before your final reply.
