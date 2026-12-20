# 0050. An issue names the repositories its work needs

- **Status:** Accepted
- **Date:** 2026-11-28
- **Amends:** 0049

## Context

A session reaches only some repositories. A Claude Code cloud session reaches the repositories attached to it, and a
session on a PC reaches the clones beside its own. Work often reaches further than the issue's own repository: it
changes files in another repository, files issues there, or waits on an issue there.
[ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md) records a wait on another
repository's issue as a "blocked by" link and a callout. Nothing tells the person or the agent who takes the issue up
which repositories the session must have, so a run in a session without one fails partway through. The stories of the
epic that set each repository's contribution policy reach NCodeGroup/.github, NCodeGroup/brand and NCodeGroup/docs. A
run of the epic in a session with project-template alone would stop at the first of them. Decomposing it showed the gaps
this record closes ([NCodeGroup/project-template#577](https://github.com/NCodeGroup/project-template/issues/577)).

A story filed in another repository than one of its blockers is also a dependent issue in ADR-0049's sense, even when
the blocker belongs to the same epic. That repository's readers, and its commands on a template version that doesn't
read blockers across repositories, see the story alone.

## Decision

1. An issue whose work needs a repository other than its own opens its body with a Repositories callout. A repository
   counts when the work changes files there, files or edits issues there, can't be done without reading code there,
   or waits on an issue there. The callout is a `> [!NOTE]` headed `**Repositories:**`, then a list with one
   repository per line: the issue's own repository first, then each other one with what needs it,
   `- <owner/repo>: <what needs it>`. A last line says to attach or clone each before the work starts. It comes before
   any `Blocked by` callout and before a `Part of` line.
2. An epic's callout names every repository its stories need, with the stories that need each one.
   `/decompose-issue` writes it and keeps it current, and shows the repositories before it asks to file.
3. Every command that files an issue writes the callout: `/decompose-issue`'s stories, `/ship-plan`'s follow-ups and
   `/plan-template-update`'s gaps. One shared section, `_repositories-callout.md`, says how, inside ADR-0049's
   `_dependent-issues.md`. A person filing by hand writes it too, as the template's instructions say beside
   ADR-0049's rule for a blocked issue.
4. The commands that take issues up name the repositories before they plan.
   - `/run-issues` names them first in its run summary, the one question it asks.
   - `/plan-issue` names them, and stops when the work changes, or needs to read, a repository the session can reach
     neither as a clone beside this one nor with `git ls-remote`.
   - `/triage-issues` lists them under its table, and reports an issue whose blockers, sub-issues or epic reach
     another repository its callout doesn't name.
5. A story filed in another repository than one of its blockers is a dependent issue, even when the blocker is a story
   of the same epic. Its body has both callouts, and its title says it waits.
6. `/decompose-issue`, which splits an epic into stories as
   [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md) has it, names the open
   sub-issue a row of its split takes over, `reuses <owner/repo>#<number>`. Filing then reuses that issue whatever its
   title. It rewrites the issue to the approved row and comments once on what changed, so a story is neither filed
   again under another title nor repurposed without a record.

## Options considered

- Leave it to the issue's text (rejected). A repository named in a What paragraph is easy to miss, and no command
  reads it.
- Name the repositories on the epic alone (rejected). A story, a follow-up or a bug can need another repository as
  much as an epic does.
- Detect reachability for every repository on every command (rejected). What a session can reach depends on its host,
  so the callout names the repositories, and the command that is about to work in one checks it.
- A callout on every issue whose work reaches another repository, read by the commands that take issues up (chosen).

## Consequences

- Whoever starts an issue sees, before anything else, the repositories the session needs, and a run stops at its one
  question rather than partway through.
- An issue filed before this record has no callout. `/triage-issues` reports the gap when the issue has a blocker, a
  sub-issue or an epic in another repository.
- A repository on a template version before this one neither writes nor reads the callout until it updates.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): Work is planned as epics, stories and plan steps, on a Kanban flow
- [ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md): An issue that waits on other work is filed blocked by that work's issue
- [NCodeGroup/project-template#577](https://github.com/NCodeGroup/project-template/issues/577)
