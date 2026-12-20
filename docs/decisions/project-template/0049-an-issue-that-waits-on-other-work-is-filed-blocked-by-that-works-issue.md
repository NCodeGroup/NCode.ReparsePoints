# 0049. An issue that waits on other work is filed blocked by that work's issue

- **Status:** Accepted (amended by 0050, 0070, 0914)
- **Date:** 2026-11-28
- **Amends:** 0042

## Context

[ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md) makes "blocked by" links the record
of the order work runs in, and `/decompose-issue` makes them between the stories of one epic. Work also waits on what an
epic doesn't hold: a pull request not merged yet, an issue in another repository, or only a branch. An issue filed for
such work carries neither a link nor a visible warning unless its filer adds them.
[NCodeGroup/brand#43](https://github.com/NCodeGroup/brand/issues/43) was filed without them: it waited on a
project-template pull request that wasn't open yet, and said so only in a closing "Refs" line. A run started it, and it
failed and stopped ([NCodeGroup/project-template#558](https://github.com/NCodeGroup/project-template/issues/558)).

The commands that read blockers, `/plan-issue`, `/triage-issues` and `/run-issues`, read them by number, and a number
alone doesn't name a repository: a blocker in another repository has the same kind of number as one of this repository's
issues. Two issues the template's own scripts file, the template-update notice and the baseline raise, need a type, as
every issue the organization's forms file has one.

## Decision

1. An issue whose work can't start until other work lands is blocked by that work's issue, in this repository or
   another one, whoever files it: a command or a person.
2. When that work is only a branch or an open pull request, its issue is the one the pull request closes. When it
   closes none, that issue is filed first. ADR-0042 already says a pull request can be neither a blocker nor a
   sub-issue.
3. The dependent issue is filed with its type. It is linked through `dependencies/blocked_by`, which takes a blocker in
   another repository by its `id`. Its body opens with a `> [!IMPORTANT]` callout naming each blocker,
   `Blocked by <owner/repo>#<number>: don't start this yet`, and saying when it can start: once the blocker is closed,
   or once the blocker's release is tagged when the issue must name that version. Its title says it waits, and its
   `## Depends on` names the same issues. One shared section, `_dependent-issues.md`, says this for every command
   that files issues: `/ship-plan`'s follow-ups, `/decompose-issue` and `/plan-template-update`'s template gaps. The
   template's instructions say it for an issue filed by hand.
4. The commands that read blockers tell them apart by repository and number, never by the number alone. They treat
   an open blocker in another repository as work the run doesn't do. `/plan-issue` also asks before planning an issue
   whose body opens with a `Blocked by` callout naming an open issue that no link records.
5. The issues the template's scripts file get the type `Task`: the template-update notice and the issue
   `raise-baseline.yml` opens. A repository without issue types refuses the type. The script then warns and goes on,
   since the issue is filed.

## Options considered

- Keep the order in prose, such as a "Refs" or "Depends on" line. Rejected: it is easy to miss, and no command reads
  it, as brand#43 showed.
- Link the dependent issue to the pull request. Rejected: GitHub takes only an issue as a blocker.
- File every dependent issue only once its blocker has landed. Rejected: the work is then not recorded until someone
  remembers it, and cross-repository work is often found while the blocker is still open.
- Link the blocker's issue, mark the body and the title, and read blockers by repository (chosen). The wait is
  recorded where GitHub, the board and every command see it, and a person sees it before opening the issue.

## Consequences

- A cross-repository follow-up first gets an issue in the repository whose work it waits for, when that work has
  none.
- The Definition of Ready keeps a dependent issue out of `Ready` until its blocker closes, in either repository, and
  `/run-issues` leaves it out of a run.
- A type or a link that GitHub refuses doesn't stop the filing. The callout still says what the issue waits for, and
  the command names the link to add.

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): Work is planned as epics, stories and plan steps, on a Kanban flow
- The template's `workflow/templates/_dependent-issues.md`, `_issue-links.md` and `_queue-blockers.md`
- [NCodeGroup/project-template#558](https://github.com/NCodeGroup/project-template/issues/558) and
  [NCodeGroup/brand#43](https://github.com/NCodeGroup/brand/issues/43)
