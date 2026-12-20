# 0051. Issues take Jira's names: Epic, Story, Task, Bug and Sub-task

- **Status:** Accepted
- **Date:** 2026-11-28
- **Amends:** 0042

## Context

[ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md) plans work at three levels: an
epic, larger than one plan; a story, one plan, one worktree and one pull request, an issue of type Feature, Bug or
Task; and a step of the story's `PLAN.md`, never an issue. Those levels are the ones Jira, the most widely used
tracker, names Epic, Story / Task / Bug, and Sub-task, and GitHub's sub-issues nest the same way. The type names
were not Jira's: NCodeGroup's types were Epic, Feature, Bug and Task, and the documents called the third level a
subtask or a plan step. Someone who knows Jira, or a tracker that puts Task at the leaf, read "Feature" and "plan
step" without a glossary only with effort
([NCodeGroup/project-template#579](https://github.com/NCodeGroup/project-template/issues/579)).

## Decision

1. The levels take Jira's names: **Epic** › **Story**, **Task** or **Bug** › **Sub-task**. A Story is a capability
   added or changed, a Task a chore, a decision record or a documentation change, and a Bug behavior that is wrong.
   Each of the three is a story in ADR-0042's sense. A sub-task is a step of the story's `PLAN.md`, never an issue.
2. NCodeGroup's issue type Feature is renamed Story in the organization's settings. A rename keeps the type's id, so
   every issue typed Feature becomes a Story without being edited. Epic, Task and Bug keep their names, and Task
   stays a peer of Story and Bug, as in Jira.
3. Every command, script and document of the template names the types Story, Task and Bug, and calls a plan step a
   sub-task where it explains the levels. The organization's `.github` repository's Feature issue form becomes the
   Story form in that repository.
4. Between the organization's rename and a project's template update, a command that sets a type the organization
   doesn't have is refused it, warns and goes on, as
   [ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md) has it for a refused
   type, so the issue is filed without a type and nothing else breaks.

## Options considered

- Keep Feature, Bug and Task (rejected). Feature is GitHub's default, but the levels read as Jira's only once Feature
  is Story.
- Rename Task to Chore, so no story is called a task (rejected). It is a name no tracker uses, and Jira's Task is a
  peer of Story at the middle level, as ours is.
- Make sub-tasks issues, as Azure DevOps makes its Task (rejected). ADR-0042 keeps plan steps in `PLAN.md`, where an
  agent executes and commits each in minutes and a re-plan rewrites them.
- Jira's names for every level, with plan steps as sub-tasks (chosen).

## Consequences

- A person coming from Jira, or from GitHub's sub-issues, reads the hierarchy without a glossary.
- The organization's owner renames the type once; issues follow, and a project takes the new names through its next
  template update.
- A command that sets a type the organization doesn't have, such as one from a project not yet on this version, is
  refused it, as [ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md) has it:
  the issue is filed without a type and the run warns.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): Work is planned as epics, stories and plan steps, on a Kanban flow
- [ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md): An issue that waits on other work is filed blocked by that work's issue
- [NCodeGroup/project-template#579](https://github.com/NCodeGroup/project-template/issues/579)
