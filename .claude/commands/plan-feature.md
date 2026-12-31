---
description: "Plan a new feature for the executor model to build"
argument-hint: "[Feature to build and how it should behave]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-feature/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-feature/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-feature/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-feature/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-feature/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-feature/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-feature/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-feature/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Plan this feature for a smaller model to implement:

$ARGUMENTS

Research first, then design:

1. Read the code paths the feature touches, end to end. Find the closest existing feature and use it as the template.
2. List the inputs, outputs, error cases and edge cases. Check how similar code handles validation, errors, logging and configuration.
3. Choose the design. Where real alternatives exist, pick one and record why under Decisions. A web frontend, such as an application, a page a release ships or a documentation site, is built on the stack ADR-0095 in `docs/decisions/project-template/` names for its kind, never one chosen for this plan.
4. Identify what could break: callers of changed functions, stored or serialized formats, public APIs, migrations, performance.
5. Decide how each part is verified — unit tests first, then an integration or end-to-end check if the project has them. Tooling the later steps use is a part too: plan it as an early step of its own, with tests of its own, before the first step that uses it.
6. If a requirement is ambiguous in a way that changes the design, ask me before writing the plan.
7. Sweep once for what the change makes stale, and plan the edit of each place found: For each file or behavior the change removes or alters, search the accepted decision records, and every table, row and paragraph of the repository's documents that describes it, such as with `git grep` for its name and for the words the documents use for it. A change that contradicts an accepted record amends it: a new record with its `Amends:` line and the sentence of its decision that says what changes, `amended by` on the old record's status line, and the index row of both. A change that vendors a third-party file brings the license statement and each list of what is vendored up to date.

The text of this section is in `.claude/command-parts/plan-feature/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-feature/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-feature/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-feature/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-feature/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-feature/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-feature/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-feature/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-feature/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-feature/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-feature/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-feature/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-feature/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-feature/template-feedback.md`: read that part before your final reply.
