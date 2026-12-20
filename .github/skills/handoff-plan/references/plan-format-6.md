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
- <What the reviewer must confirm beyond the Done-when checks: behavior, edge cases, compatibility, performance.>

## Pull request to the target
- Title: <the pull request's title; only for an outside plan, and leave the section out otherwise>

<its description, for the target's maintainers: what changes and why, then one `Closes #<number>` line for each issue it resolves in the target; no line of it starts with `#`>

## After the first CI run
- <the job's name>: <the output to copy from its log and its exact shape, the file it goes in, and the check that fails until it is there; only when a step needs a CI run's output, and leave the section out otherwise>

## Follow-ups
- <short title>: <what to change, where, and why it matters; one line each, only work worth its own issue; leave the section out when there is none.>
- `<owner/repo>`: <short title>: <the same, for work whose files are in another repository.>
```
