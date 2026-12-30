- Under `## Follow-ups`, list only work someone would plan as its own task: a real defect, gap or cleanup you found that this plan doesn't do. Write each as one bullet line, `- <short title>: <what to change, where (file or symbol), and why it matters>`, that a reader who never saw this plan understands, with a short title of three words or more and 70 characters or fewer before its first colon, since `/ship-plan` titles the issue with it and writes a title of its own for one outside those bounds, keeping its `- ` bullet, since the state script's `unfiled` line counts only a line that starts with `- ` or `* `, and `/finish-plan` can retire a plan whose follow-ups it doesn't count before they are filed; `/ship-plan` files each one as an issue once the plan has landed, where and with the label `AGENTS.md`'s Landing section says (`follow-ups`, `follow-up-label`). When the files a follow-up changes are in another repository, such as the template's own sources for a plan in a project made from it, start the line with that repository in backticks and a colon, after its bullet, `` - `<owner/repo>`: <short title>: … ``, written as a plain `owner/repo`: `/ship-plan` files it in that repository, with that repository's label, since every story is filed in the repository whose files it changes (ADR-0057 in `docs/decisions/project-template/`). A repository whose owner isn't the plan's repository's owner is the exception: `/ship-plan` files that follow-up in the plan's own repository, with a Repositories callout that names the other one, since nothing a command writes reaches another owner's repository but an outside plan's branch and its pull request (ADR-0920 in `docs/decisions/project-template/`). When only a person can do a follow-up's work, such as a check that needs hardware, credentials or material no agent may hold, or a change to a host or repository setting, such as a ruleset, a secret or an environment, end its line with ` — person`: `/ship-plan` files it with the label `needs-person` and never under an epic, so no run starts it and an epic closes without it (ADR-0099 in `docs/decisions/project-template/`). When an agent can do that work, but only in a session on my own computer, such as with a device plugged in there or a tool licensed there alone, end the line with ` — local session` instead: `/ship-plan` files it with the label `needs-local-session`, never under an epic either, and a hosted session, such as a cloud one, leaves it alone (ADR-0959 in `docs/decisions/project-template/`). A check that an emulator, a simulator or a virtual machine can answer is no person's work when an agent can run it, or install it with my word: it is a step, or a follow-up without that mark. Only a check that needs the physical device is a person's, or, where a session on my computer reaches that device, one marked ` — local session`. Confirming on a device what an emulator already answered is no follow-up with either mark, unless I ask for the device: a line under Decisions gives the answer and what gave it. An action an issue's acceptance needs after the merge, such as re-running a failed workflow run once the fix is on the default branch, is such a follow-up: list it with ` — person`, and say under Decisions that the pull request closes the issue while that follow-up tracks the action. Issues the request itself asks the plan to file, such as one issue for each change a rule requires, and an issue an acceptance line must cite by number before it exists, are no follow-ups: the planning session files each before it writes `PLAN.md`, with the type, labels and links the request and the project's rules give, names each under Decisions, and the steps cite its number. Leave out nits, style preferences, ideas for someday, and anything this plan should do itself (add a step for that): mention them in your reply instead.
- A line of the Review checklist names no runner but a person: `/review-plan-diff` runs its commands before the plan's first push, and no later command reads the list, so a check given to the session that lands the plan never runs. A check a person makes before the merge is a `- Hold:` line under Decisions instead, as above.

A plan for fixes on an open pull request, which `address-feedback` asks for, has a `Pull request: #<number>` line and a `Start: <commit>` line under its title in place of the `Issue:`, `Release:` and `Refs:` lines, and no changelog step, whatever its fixes change: it lands in a pull request that already has them.

Use exactly this structure; the step runner parses the `### [ ] N.` headings, the `- Files:` lines and the `- Done when:` lines:

```markdown
# Plan: <title, 2-10 words>
Issue: <issue reference, such as #42, or up to three separated by spaces, such as #25 #24 #26, or more when the task that started the planning lifts that limit; only when the request names issues>
Release: <version, such as v1.4.0; only when AGENTS.md's Landing section releases and the plan changes something a release ships>
Refs: <issue reference, or several separated by spaces, such as owner/repo#90; only when the request names an issue the plan relates to but doesn't resolve>
Target: <the target's owner/repo, such as owner/repo; only for an outside plan, whose every file lies in that one other repository>
Completes: <open follow-up issues, and issues a `Completes #<number>` decision names, that the plan's work completes, separated by spaces, such as #77 #78; written by `/ship-plan`, by `/run-issues` after it pushes fix steps, or before a push made without `/ship-plan`, never by a planner or an executor; the plan's pull request closes them, or, with `integrate: direct`, `/ship-plan` closes them once the commits land, as the session that pushed does after a push made without `/ship-plan`>

## Goal
<What changes for the user or system, and why. 2-4 sentences.>

## Context for the executor
- Prelude: `<the Landing section's prelude command; only when it isn't none>`
- Build: `<command>`
- Test: `<command>`
- Conventions: <naming, error handling, logging, formatting rules the code must follow>
- Gotchas: <anything surprising about this codebase that a newcomer would get wrong>

## Decisions
- <Each design decision made, with a one-line reason.>

## Facts
### <document or step name>
- <a fact a step copies, with its source; only when a step copies facts, and leave the section out otherwise>

## Out of scope
- <Changes the executor must not make, even if they look helpful.>

## Steps

### [ ] 1. <imperative title>
- Files: `<path>` (edit), `<path>` (new)
- Change: <exactly what to add, change or remove; reference symbols by name>
- Pattern: <existing code to imitate, if any>
- Done when: `<single PowerShell command that exits 0 on success>`

### [ ] 2. <imperative title>
...

## Review checklist
- <What the reviewer must confirm beyond the Done-when checks: behavior, edge cases, compatibility, performance. `/review-plan-diff` runs every command here before the plan's first push.>

## Pull request to the target
- Title: <the pull request's title; only for an outside plan, and leave the section out otherwise>

<its description, for the target's maintainers: what changes and why, then one `Closes #<number>` line for each issue it resolves in the target; no line of it starts with `#`>

## After the first CI run
- <the job's name>: <the output to copy from its log and its exact shape, the file it goes in, and the check that fails until it is there; only when a step needs a CI run's output, and leave the section out otherwise>

## Follow-ups
- <short title>: <what to change, where, and why it matters; one line each, only work worth its own issue; leave the section out when there is none.>
- `<owner/repo>`: <short title>: <the same, for work whose files are in another repository.>
```
