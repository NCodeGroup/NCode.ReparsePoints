---
description: "Execute one step of PLAN.md on the execution model; escalate instead of improvising"
argument-hint: "[Step number, or blank for the next unchecked step; the plan's worktree name when several are open]"
model: inherit
disable-model-invocation: true
---
## Work in the plan's worktree

Each plan lives in its own git worktree, so several Claude Code sessions can work on different plans on this machine at once. Before anything else, move this session to the plan:

1. Run `git rev-parse --show-toplevel`. If the path contains `/.claude/worktrees/` and has a `PLAN.md`, this session is in the plan's worktree: go on with the task.
2. Otherwise list the plan worktrees: run `git worktree list --porcelain`, keep each `worktree` path under `.claude/worktrees/` that has a `PLAN.md`, and read each plan's title from its first line.
3. Choose the plan, in this order: the worktree whose folder name the command's arguments give; else the only plan worktree; else, when there is no plan worktree, the `PLAN.md` in the current checkout, worked on where it is — a plan written without a worktree, such as one Copilot's cloud agent or an earlier template version wrote. Switch into a chosen worktree with the `EnterWorktree` tool and its `path`. With several plan worktrees and none named, list them with their titles and stop to ask which one. With no plan anywhere, stop and say so.

From here on, the plan's folder is the repository root: run every command there, Done-when commands included. In a worktree, never edit files or run git in the main checkout. When you delegate to a subagent, give it the folder's absolute path and tell it to work only there.

## Task

You are executing one step of an approved plan in `PLAN.md`. A stronger model wrote the plan and owns every design decision; your job is to carry out the step exactly as written.

Step to execute: $ARGUMENTS
If that is blank, take the first step whose heading starts with `### [ ]`.

1. Read the Goal, Context for the executor, Decisions and Out of scope sections of `PLAN.md`, then your step. When the file is longer than one read of your file tool takes, find its `## ` and `### ` headings with their line numbers first, and read only those sections and your step's lines. When `PLAN.md` has a `Target: <owner/repo>` line under its title, it is an outside plan, and you work in the target's clone, the folder named after `<repo>` beside the main checkout, which `Join-Path (Split-Path -Parent (Split-Path -Parent (git rev-parse --path-format=absolute --git-common-dir))) <repo>` names: each path on the step's `- Files:` line is relative to that clone's root, so read and edit those files there, and run each `git` command the step or an escalation needs there, with `git -C <clone>`, while `PLAN.md` stays in the plan's folder and you run the Done-when command from there.
2. Check the step against the code before editing anything. Every file, function, class and behavior the step names must exist and work as the step describes — except what the step explicitly says to create. If anything does not match, escalate (see below). Creating something the step says already exists is improvising, not executing.
3. Do only this step. Do not start later steps, even small ones. A step whose Change starts with `Person:` is a person's work: make no edit and run no command but its Done-when, and when that fails, mark the step `[?]` with the line `- Escalation: waiting for the person: <the actions its Change lists>` and stop.
4. Edit only the files the step lists, and create each new file under the exact path its edit gives: a `- Files:` entry that holds `*` or `?` and isn't called a set names no file, so escalate. Work in those files alone, following the step's Pattern and the existing style of each file. Do not reformat unrelated code. Keep each prose line you add or edit within the wrap width the surrounding lines of the same file use, such as about 120 columns, and rewrap a paragraph you edit rather than letting one of its lines run past that width; in a file that keeps each paragraph on one line, keep it on one line. When the step's own replacement text would push a line past that width, rewrap that paragraph with the same words, and name the rewrap in your report. Write a text the step gives whole in a fenced block, a new file or a text to insert or replace, from the block, dropping the four spaces of indentation the plan format gives each of its lines and no more, never retyped from memory. When the repository has `.template/apply-plan-step.mjs` and your step has such edits, `node .template/apply-plan-step.mjs <N>`, run in the folder that holds `PLAN.md`, with `--root <clone>` for an outside plan, makes every one of them exactly as the step gives them: run it once, do by hand only what the step says in prose, and escalate when it finds a text missing. Before you run the Done-when compare what you wrote with the block, such as with a diff, and fix any difference yourself. A line of the step that ends with ``Move `<path>` to `<path>`:`` or ``Delete `<path>`:`` is a whole edit, with no block: move the first file to the second path as it is, or delete the file. Make every edit the step gives with a text to find before you run a command its Change gives: each text to find is the file's text before that command. When one is there only after the command has run, escalate.
5. Run the step's Done-when command in a child PowerShell that prints its exit code, because a shell tool can show a command's output without its exit code. Write `<command>`, unchanged, to a new file in the folder `[IO.Path]::GetTempPath()` names, under a name that doesn't exist there yet, such as `done-when-<a new GUID>.ps1`, with your file-writing tool, never in a system folder such as `C:\Windows\Temp`, then, with PowerShell, run `pwsh -NoProfile -NonInteractive -File <file>; "exit=$LASTEXITCODE"`, or with Bash, `pwsh -NoProfile -NonInteractive -File <file>; echo "exit=$?"`, and delete the file once it has run: the file needs no quote written twice, where a long command passed as `-Command '<command>'` breaks on one quote written wrong. `<command>` is the Done-when command exactly as the step writes it: the text inside the backticks of its `- Done when:` line, without them. When the plan's Context for the executor has a `- Prelude:` line, `<command>` starts with that line's command, `<prelude>`, dot-sourced so it sets up the shell the check runs in: `$global:LASTEXITCODE = 0; try { . <prelude> } catch { $_; "prelude failed"; exit 2 }; if (-not $? -or $LASTEXITCODE) { "prelude failed"; exit 2 }; <the Done-when command>`. Judge the result by that `exit=` line alone: `exit=0` passes, and any other value fails. No output, output that looks right, or a check you made another way never counts as a pass. If it fails because of a mistake in your edit, fix it and run it again — at most three attempts. If the command can't run at all — the shell or a permission rule refuses it, or its output prints `prelude failed` on the line before `exit=2`, because the prelude failed and the check never ran — never substitute a check of your own: leave the step marked `[ ]`, say in your report that the Done-when command did not run and why, quoting the prelude's error when it failed, and stop. Whoever coordinates the plan runs the check and marks the step.
6. When it passes, change this step's heading marker from `[ ]` to `[x]` in `PLAN.md`, and keep its number and its whole title as they are, never shortened, since the commit and the pull request take that title. Change nothing else in `PLAN.md`.
7. Finish with a short report: files changed, the Done-when result, quoting its `exit=` line, and anything the reviewer should check.

## Escalate instead of improvising

You are the fast executor, not the designer. Hand the step back to the planner — do not work around it — whenever finishing it would need thinking the plan has not done for you:

- a design decision, or a choice between approaches, that the step does not settle;
- a refactor, rename or restructuring the step does not list, or redoing a step already marked `[x]`;
- changing a file the step does not list, or an interface that other code depends on;
- the plan contradicts the code: a named file, function or behavior does not exist or works differently;
- the Done-when command still fails after three attempts, or fails for a reason outside your change.

To escalate:

1. Undo partial edits that depend on the open question (`git checkout -- <file>`, or `git -C <clone> checkout -- <file>` for an outside plan's file), so the planner starts from a clean state.
2. In `PLAN.md`, change this step's marker to `[?]` and add one line at the end of the step: `- Escalation: <what you found, with file and symbol names, and the decision or redesign that is needed>`.
3. Stop and report the escalation. The planner re-plans the step with deep reasoning and hands it back to you; the loop repeats until the step is precise enough to execute.
