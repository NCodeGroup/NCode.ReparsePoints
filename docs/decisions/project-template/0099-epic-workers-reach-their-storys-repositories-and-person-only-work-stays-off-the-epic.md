# 0099. Epic workers reach their story's repositories, and person-only work stays off the epic

- **Status:** Accepted (amended by 0959, 0967)
- **Date:** 2026-12-07
- **Amends:** 0042, 0078

## Context

`/run-epic` takes each story of an epic from its plan to its merge
([ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md)). In a Claude Code cloud
session, a worker, a child session, takes each of a story's actions, and ADR-0078 decision 3 gave it a clone of the
story's repository alone. A story can need another repository too: its plan reads that repository's code, or a
follow-up of its plan belongs there, which `/ship-plan` files in the repository whose files it changes
([ADR-0057](0057-planning-is-private-and-execution-is-public.md) decision 4). A worker that reaches only its own
repository stops on each of these until a person attaches the other one by hand.

A plan's follow-ups can also hold work no agent can do: a check that needs hardware, credentials or material no agent
may hold, or a change to a host or repository setting, such as a ruleset, a secret or an environment. `/ship-plan`
filed each follow-up of a story under the story's epic
([ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md)), so `/run-epic` took such an
issue for a Ready story and started it only to stop it, and an epic done on every other count couldn't close until a
person acted. Such an issue passed every readiness check of `/plan-issue`, yet no plan can carry it: an executor never
calls `gh`, and the work makes no commit for a pull request to hold.

## Decision

1. **A worker reaches the repositories its story needs.** The pass names, as `repo:<owner/repo>` words of the
   worker's request, each repository other than the story's own that the pass works in and the story's Repositories
   callout names, and, for the action that finishes a merged story, every repository the pass works in, since a
   follow-up of its plan can be filed in any of them. The worker attaches each one before it takes the action, as the
   pass attaches its repositories, and stops the story, naming the repository, when one can't be attached. It
   attaches no repository its request doesn't name, so it works only in the repositories the epic's Repositories
   callout names.
2. **Work only a person can do stays off the epic.** A plan ends such a follow-up's line with ` — person`, and
   `/ship-plan` files it with the label `needs-person`, never as a sub-issue of an epic, so no run starts it and the
   epic closes without it. `/plan-issue` refuses an issue with that label, or one whose only work changes no file, and
   says that a person does it; `/run-issues` leaves such an issue out of its queue, and `/triage-issues` routes it to
   the maintainer. `/run-epic` gives a sub-issue with that label the Stopped stage, so it waits on a person and never
   starts, and an epic still closes only once every sub-issue is Done.

This amends ADR-0078 decision 3, whose worker had a clone of its story's repository alone, and ADR-0042, whose
`/ship-plan` filed every follow-up of a story under the story's epic.

## Options considered

### A worker's repositories

- A person attaches each repository a worker needs. Rejected: the run stops on every story that needs one, though the
  epic's Repositories callout already names it.
- The pass files a story's follow-ups in other repositories itself and passes their numbers to the worker. Rejected:
  it covers the follow-ups alone, not a plan that reads another repository's code.
- The worker attaches the repositories the pass names in its request (chosen): the pass names only repositories the
  epic's callout names, and the worker checks those words of its request as it checks every other word there.

### Work only a person can do

- File it under the epic, and let `/run-epic` close an epic whose only open sub-issues wait on a person. Rejected: an
  epic is done only when its work is, and a closed epic hides the work left.
- File it under the epic as a story that waits on a person. Rejected: the epic, done on every other count, stays open
  on work no run can move.
- Mark it in the plan and file it off the epic, with a label that says a person does it (chosen): the epic closes once
  its stories land, and the label keeps every command from planning or starting the issue.

## Consequences

- A worker attaches a repository with the same call the pass makes, which Claude Code's auto mode may refuse; the
  worker then stops its story with the line that attaches the repository.
- An issue labelled `needs-person` waits in the backlog outside every epic until a person does the work and closes it.
- A change to these rules supersedes or amends this record.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): work is planned as epics,
  stories and plan steps, on a Kanban flow.
- [ADR-0057](0057-planning-is-private-and-execution-is-public.md): planning is private and execution is public.
- [ADR-0078](0078-the-epic-runner-is-a-bounded-reconcile-pass-over-state-on-github.md): the epic runner is a bounded
  reconcile pass over state on GitHub.
- [#916](https://github.com/NCodeGroup/project-template/issues/916),
  [#981](https://github.com/NCodeGroup/project-template/issues/981)
