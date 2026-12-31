---
description: "Plan documentation that the executor model can write"
argument-hint: "[What to document and for whom]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-docs/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-docs/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-docs/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-docs/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-docs/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-docs/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-docs/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-docs/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Plan documentation for:

$ARGUMENTS

1. Identify the audience and what they need to accomplish with the documentation.
2. Read the code being documented, so every fact in the plan is accurate: names, defaults, options, error behavior, examples that run.
3. List each document or section to write or update, and give the facts it must contain under `## Facts`, in a block of its own, as the plan format says. The executor writes the prose; you supply the facts. For a decision record, and for a text whose wording carries a decision or whose every statement the request asks to be checked, give the text whole in its step instead, as the plan format says of a text the plan fixes, and keep under `## Facts` each fact it rests on, with its source and the date you read it, so the review checks the text against them; each step's check then looks for every fact's names and numbers.
4. Estimate the plan's length now, before you write or run any sample or step text: the number of documents, the facts each needs and each text the plan would give whole. When the estimate's low end passes the limit the plan format sets on `PLAN.md`, 65,000 characters, stop as it says for a plan that would be longer, naming the split. Point at an existing document whose structure and tone to follow.
5. Make each Done-when objective: the file exists, it contains the required headings (`Select-String`), links resolve, or the docs build passes.
6. When the plan changes how pages present their text and not what they say, such as a documentation site's layout, components or Markdown structure, give every step that changes pages a Done-when that proves their words are unchanged from the plan's base commit: the commit `git rev-parse HEAD` prints while you plan, written into the command as a literal hash. The command reads each page the step changes, at that commit with `git show <base>:<path>` and in the working tree, removes from both what the step may change, such as labels, Markdown emphasis, list markers, whitespace and case, and compares what is left; it compares component tags, such as each evidence mark, separately, as sorted lists. A step that drops, adds or moves a word then fails. When several steps need the comparison, the first step adds it to the repository as a script, written in the first language ADR-0021 in `docs/decisions/project-template/` lists that fits, and each Done-when runs it with that step's pages.
7. When the documents are decision records whose options need research, do that research while you plan, and any experiment the choice needs, such as running the programs under each candidate: write each fact under `## Facts`, with its source and the date you read it, and each experiment's method, setup and result there too, so each record, which you give whole, rests on those facts and adds no claim of its own.
8. When the plan's records link each other forward, such as a record that cites one a later step writes, each step's check leaves out the links to records the plan writes later, and a last check-only step, `- Files: none`, follows every link once all the records exist.
9. Sweep once for what the change makes stale, and plan the edit of each place found: For each file or behavior the change removes or alters, search the accepted decision records, and every table, row and paragraph of the repository's documents that describes it, such as with `git grep` for its name and for the words the documents use for it. A change that contradicts an accepted record amends it: a new record with its `Amends:` line and the sentence of its decision that says what changes, `amended by` on the old record's status line, and the index row of both. A change that vendors a third-party file brings the license statement and each list of what is vendored up to date.

The text of this section is in `.claude/command-parts/plan-docs/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-docs/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-docs/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-docs/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-docs/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-docs/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-docs/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-docs/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-docs/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-docs/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-docs/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-docs/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-docs/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-docs/template-feedback.md`: read that part before your final reply.
