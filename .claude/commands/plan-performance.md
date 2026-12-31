---
description: "Measure a performance problem and plan verified fixes"
argument-hint: "[What is slow, how slow, and the target]"
model: opus
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/plan-performance/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/plan-performance/new-worktree.md`: when you set up the worktree
- `.claude/command-parts/plan-performance/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-1.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-2-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-3.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-3-2.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-4.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-5.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-6.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-7.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-8.md`: before you write `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-9.md`: when the request names an issue
- `.claude/command-parts/plan-performance/plan-format-10.md`: once you have written `PLAN.md`
- `.claude/command-parts/plan-performance/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `.claude/command-parts/plan-performance/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Claude Code sessions can plan and execute different plans on this machine at once. Executing, re-planning and reviewing this plan later happen in the same worktree. When the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `.claude/command-parts/plan-performance/new-worktree.md`: read that part when you set up the worktree.

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `.claude/command-parts/plan-performance/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

## Task

Investigate and plan performance work for:

$ARGUMENTS

1. Measure before theorizing. Find or write a repeatable benchmark or timing command and record the baseline numbers.
2. Profile or instrument to find where the time or memory goes. Name the top costs with evidence.
3. For each candidate fix, estimate the gain and the risk. Choose fixes that address measured costs; skip micro-optimizations.
4. Step 1 adds the benchmark or timing script to the repository. Each optimization step's Done-when runs the tests and the benchmark, and fails if the result is worse than a threshold you set from the baseline. A timing threshold belongs only where the command that checks it runs uninstrumented: when the project's own test command runs the code under coverage or other instrumentation, such as V8's precise coverage, which can slow it tenfold, no threshold set from an uninstrumented baseline can pass there, so the Done-when runs a fast test of the measured cause instead, such as one that checks the code no longer takes the costly path, and Decisions record the baseline and each step's timings, measured uninstrumented. When the cost is one only a CI run can measure, such as a job's time on CI's runners, no executor can measure it: record the CI baseline under Decisions, naming the runs it comes from, have each step's Done-when check the fix's mechanism instead, such as that the job no longer runs the costly part, and put the timing check in the Review checklist, read from the pull request's own CI run.
5. Under Decisions, record the baseline, the target, and why each fix was chosen.

The text of this section is in `.claude/command-parts/plan-performance/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-performance/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-performance/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-performance/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-performance/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-performance/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-performance/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `.claude/command-parts/plan-performance/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-performance/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-performance/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-performance/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `.claude/command-parts/plan-performance/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `.claude/command-parts/plan-performance/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `.claude/command-parts/plan-performance/template-feedback.md`: read that part before your final reply.
