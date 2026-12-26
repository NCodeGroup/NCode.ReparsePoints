# 0092. Every command files the problems and lessons of its run as issues

- **Status:** Accepted (amended by 0941 and 0946)
- **Date:** 2026-12-04
- **Amends:** 0090

## Context

[ADR-0001](0001-conventions-and-lessons-live-in-the-repository.md) keeps lessons in versioned files, and
[ADR-0090](0090-claude-codes-auto-memory-is-off-and-a-lesson-no-change-holds-is-an-issue.md) sends a lesson that no
change in hand can hold to an issue. But no command looks back on its run. A problem with a shipped command, such as
an instruction that can't be followed as written, a state value that misleads, or a rule that two files state
differently, is fixed only when a maintainer notices it and files it. Every project made from the template runs the
same commands and meets the same problems, and the template's repository, where they are fixed, hears of few.

## Decision

1. Every command and prompt the template ships, except `execute-step`, ends with the section in
   `workflow/templates/_template-feedback.md`. An executor runs `execute-step` on a cheaper model and never calls
   `gh`. The installer and `New-PlanPrompt.ps1` append the section, and the planner, reviewer and orchestrator agents
   include it. A run that went as its instructions say files nothing.
2. A problem with a shipped command, script or file becomes an issue labelled `feedback`, of type Bug when the
   shipped text or script was wrong or failed, else Task. It goes in the repository that the Landing section's
   `template-feedback` line names, `NCodeGroup/project-template` by default, or nowhere with `none`. That repository
   is public, so the issue describes the shipped text alone and names nothing of the project, as
   [ADR-0057](0057-planning-is-private-and-execution-is-public.md) says of a public story.
3. A lesson about the project goes where `follow-ups` sends a plan's follow-ups, labelled with `follow-up-label`, as
   ADR-0090 decision 2 says.
4. Before filing, the run searches the open issues with that label, keeping only those the project's own people
   wrote. An issue that covers the item gets one comment instead. A failed search files nothing, and the run lists
   the item in its reply.
5. The run files without asking, and lists in its reply each issue filed or commented on, and each item not filed.

This amends ADR-0090, which gave a lesson a home but no step that files it.

## Options considered

- Ask before filing. Rejected: it adds a question at the end of every command, `/run-issues-all-in` included, which
  asks none.
- File everything in the project's own repository. Rejected: a shipped command is fixed in the template, so the issue
  would wait to be moved.
- Name the Landing key `feedback`. Rejected: the state script already prints a `feedback` line for an
  `/address-feedback` plan's pull request.
- Let the executor file too. Rejected: it never calls `gh`, and its escalations reach the planner's commands.
- One section the installer appends to every command (chosen): it reaches every command in every tool, and a template
  update carries its changes to every project.

## Consequences

- Recurring problems show as comments on one issue.
- A session that can't reach the `template-feedback` repository, such as a Claude Code cloud session whose network
  allows only its own repository, files nothing there and lists the items in its reply.
- `template-feedback: none` turns the upstream issues off.
- A command that another command follows within one run, such as `/run-issues` following `/ship-plan`, files once,
  at the end of the outer run.

## References

- [ADR-0001](0001-conventions-and-lessons-live-in-the-repository.md): conventions and lessons live in the repository.
- [ADR-0057](0057-planning-is-private-and-execution-is-public.md): planning is private and execution is public.
- [ADR-0090](0090-claude-codes-auto-memory-is-off-and-a-lesson-no-change-holds-is-an-issue.md): Claude Code's auto
  memory is off, and a lesson no change holds is an issue.
