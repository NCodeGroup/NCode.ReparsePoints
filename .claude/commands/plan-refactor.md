---
description: "Plan a behavior-preserving refactor in small, always-green steps"
argument-hint: "[What to restructure and the target shape]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-refactor/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-refactor/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-refactor/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-refactor/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-refactor/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-refactor/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-refactor/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-refactor/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Plan this refactor so that behavior does not change:

$ARGUMENTS

When the request asks for a change its users or readers can see, such as other output or other text on a built page, it is no refactor: plan that change as a feature is planned, say so in one line under Decisions, apply items 2, 4 and 5 to the whole plan, and items 3, 6 and 7 only to the parts that must keep their behavior.

1. Describe the current structure, the target structure, and the problem the refactor solves.
2. Find every caller and dependent of the code being moved or renamed — search the whole repository, including tests, scripts, configuration and reflection-style string references.
3. Check test coverage of the affected behavior. If it is thin, the first steps add characterization tests that pin the current behavior.
4. Sequence the change so the build and tests stay green after every step: add the new structure, move callers over in small groups, then delete the old structure.
5. Every step's Done-when runs the full relevant test suite, not only new tests.
6. Under Out of scope, forbid behavior changes, renames beyond the plan, and formatting-only churn.
7. When the plan changes how pages present their text and not what they say, such as a documentation site's layout, components or Markdown structure, give every step that changes pages a Done-when that proves their words are unchanged from the plan's base commit: the commit `git rev-parse HEAD` prints while you plan, written into the command as a literal hash. The command reads each page the step changes, at that commit with `git show <base>:<path>` and in the working tree, removes from both what the step may change, such as labels, Markdown emphasis, list markers, whitespace and case, and compares what is left; it compares component tags, such as each evidence mark, separately, as sorted lists. A step that drops, adds or moves a word then fails. When several steps need the comparison, the first step adds it to the repository as a script, written in the first language ADR-0021 in `docs/decisions/project-template/` lists that fits, and each Done-when runs it with that step's pages.

The text of this section is in `.claude/command-parts/plan-refactor/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-refactor/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-refactor/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-refactor/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-refactor/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-refactor/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-refactor/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-refactor/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-refactor/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-refactor/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-refactor/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-refactor/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-refactor/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-refactor/template-feedback.md`: read that part before your final reply.
