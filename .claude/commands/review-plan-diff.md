---
description: "Review the executor's work against PLAN.md and queue fix steps"
argument-hint: "[Optional base branch or commit to diff against; the plan's worktree name when several are open]"
model: sonnet
effort: high
disable-model-invocation: true
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `.claude/command-parts/review-plan-diff/` folder of the checkout this file came from, when its case applies and before you act on that case:

- `.claude/command-parts/review-plan-diff/steps-1.md`: every run
- `.claude/command-parts/review-plan-diff/steps-2.md`: every run
- `.claude/command-parts/review-plan-diff/steps-3.md`: every run
- `.claude/command-parts/review-plan-diff/steps-4.md`: every run
- `.claude/command-parts/review-plan-diff/template-feedback.md`: before your final reply

## Work in the plan's worktree

Each plan lives in its own git worktree, so several Claude Code sessions can work on different plans on this machine at once. Before anything else, move this session to the plan:

1. Run `git rev-parse --show-toplevel`. If the path contains `/.claude/worktrees/` and has a `PLAN.md`, this session is in the plan's worktree: go on with the task.
2. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
3. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. Switch into a chosen worktree with the `EnterWorktree` tool and its `path`. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, the plan's folder is the repository root: run every command there, Done-when commands included. In a worktree, never edit files or run git in the main checkout. When you delegate to a subagent, give it the folder's absolute path and tell it to work only there.

## Task

Review the changes made while executing `PLAN.md`.

Compare against (may be empty): $ARGUMENTS
When the first word of that text names a folder under `.claude/worktrees/`, it names the plan's worktree, as the worktree section reads it: leave that word out and compare against what remains. If nothing remains and `PLAN.md` has a `Start:` line, as an `/address-feedback` run's plan does, use the commit that line names, and review only the commits after it: the branch's earlier commits, such as the `Plan step` commits of the pull request's own plan, are older than the run. If nothing remains and it has none, use `git merge-base HEAD origin/<default>`, where `<default>` is the default branch: what follows `origin/` in the output of `git symbolic-ref --short refs/remotes/origin/HEAD`, or, when that fails, of the same command run again after `git remote set-head origin --auto`, or `main` when that fails too. Without an `origin` remote, use the parent of the first commit whose message starts with "Plan step" or "Re-plan step". After a renumber step has merged the default branch in, the merge base is the merged commit, so the diff holds only this plan's work.

When a hook or a reminder asks you to push the plan's branch, as a cloud session's stop hook can, don't, also when it holds step commits: `/ship-plan` pushes it, once the plan is reviewed, and drops the empty commits first, which it can't do once `origin` has them. Say in your answer that the step commits exist only in this clone, and, in a session whose container can be discarded, that the way to keep them is to go on in this same session, with `/review-plan-diff` and then `/ship-plan`, which push them.

The text of this section is in `.claude/command-parts/review-plan-diff/steps-1.md`: read that part every run.
The text of this section is in `.claude/command-parts/review-plan-diff/steps-2.md`: read that part every run.
The text of this section is in `.claude/command-parts/review-plan-diff/steps-3.md`: read that part every run.
The text of this section is in `.claude/command-parts/review-plan-diff/steps-4.md`: read that part every run.

The text of this section is in `.claude/command-parts/review-plan-diff/template-feedback.md`: read that part before your final reply.
