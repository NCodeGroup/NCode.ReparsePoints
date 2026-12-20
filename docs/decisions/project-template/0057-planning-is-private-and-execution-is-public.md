# 0057. Planning is private and execution is public

- **Status:** Accepted (amended by 0916 and 0920)
- **Date:** 2026-11-29
- **Amends:** 0042

## Context

Epics that span repositories need a home.
[ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md) files an epic in the project's own
repository, which suits only an epic that stays within it. The organization's `.github` repository is the wrong home for
the rest. Its name starts with a dot, so it can't be attached to a Claude Code cloud session, and it is GitHub's special
repository for the organization's defaults:
[NCodeGroup/.github#4](https://github.com/NCodeGroup/.github/issues/4) is an epic filed there that no cloud session can
plan.

Epics also hold what shouldn't be public before it is announced: security posture and the order gaps get closed in,
product direction and timing, OKRs and priorities, and work that stalled or was dropped. The common shape on GitHub
alone keeps execution public and planning private: a private planning repository for initiatives, epics, OKRs and design
docs, a private organization Project as the one board over every repository, and public product repositories for the
stories, tasks and bugs. Each product repository's `ROADMAP.md` stays the public statement of direction
([#617](https://github.com/NCodeGroup/project-template/issues/617)).

## Decision

1. Planning is private and execution is public. A private planning repository holds initiatives, epics that span
   repositories, OKRs and priorities, and design docs in `docs/designs/`. Every story, task and bug lives in the product
   repository whose files it changes, as a sub-issue of its epic. A story is filed in the planning repository only for a
   change to that repository's own files. A private organization Project is the one board over every repository. This
   amends [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md), whose epics live in the
   project's own repository.
2. A project names its planning repository with `- planning: <owner/repo>` in the `## Landing` section of `AGENTS.md`.
   `none`, the default, names none: the project's epics stay in its own repository, as ADR-0042 has them, and text that
   decision 4's second question keeps private goes in no public repository's issue.
3. The planning repository is made from the template, private, with `contributions: maintainers`
   ([ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md)), so the planning
   commands work there and the baseline enforces the policy. It is a private repository on GitHub Free, as
   [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md) records: its
   `AGENTS.md` says `- protect: hook`, and it has no rulesets, CodeQL or Scorecard.
4. Where an issue is filed is decided when it is filed, by these questions in order:
   1. Does it change files? Then the story goes in the repository that holds them, written to stand on its own.
   2. Would its text reveal something before it is announced? Then it goes in the planning repository. That covers a
      security gap or the order gaps get closed in, product direction or timing, OKRs or the priority between
      products, customers, partners, pricing or money, organization operations such as plans, billing and accounts,
      and work that stalled or was dropped.
   3. Does it span repositories? Then the epic goes in the planning repository.
   4. Otherwise it goes in the public repository it concerns, including an epic that stays within that repository.
5. An unfixed vulnerability is reported in the affected repository's private security advisory, as that repository's
   `SECURITY.md` says, never as an issue in the planning repository. An issue there may link the advisory, without its
   details. A secret goes in no issue anywhere: only the schedule that rotates it may.
6. What crosses from a private epic to a public story: the story's body stands on its own, with its outcome, scope and
   acceptance written as if the epic weren't there. It names its epic only through its sub-issue link, and never quotes
   or summarizes the epic's security, direction, priority or timing text. So it has no `Part of` line naming the epic,
   which amends ADR-0042's sixth decision for an epic in the planning repository. A plan snapshot goes on the public
   story, and the epic gets at most a one-line link back. An epic in the planning repository names, in its Repositories
   callout ([ADR-0050](0050-an-issue-names-the-repositories-its-work-needs.md)), each product repository its stories
   land in.
7. Transfers go public to private only: GitHub transfers an issue from a public repository to a private one, never
   back, with `gh issue transfer <number> <planning repo> --repo <owner/repo>`. So when it's unclear where something
   belongs, it starts in the planning repository, and its public stories are filed from it.
8. A decision record lives in the repository whose code it governs, and is public once the decision is made. The
   deliberation, the alternatives and the risks may stay in a design doc in the planning repository, and a record there
   records only how planning works. Each product repository's `ROADMAP.md` is its public statement of direction: it
   links its epics, and never copies their stories, priorities or timing.
9. Jira's concepts on GitHub: issue types and sub-issues for the hierarchy
   ([ADR-0051](0051-issues-take-jiras-names-epic-story-task-bug-and-sub-task.md)), "blocked by" dependencies for blocks
   ([ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md)), the organization
   Project's Status field for the flow, a Project field for a release that spans repositories, since a milestone belongs
   to one repository, the Iteration field for sprints, and Priority and Target date fields, with board, table and
   roadmap views. ADR-0042's flow has no sprints: the Iteration field is there for a team that wants them, as that
   record's rejected option on sprints says.

## Options considered

- Epics in the organization's `.github` repository. Rejected: a name that starts with a dot can't be attached to a
  Claude Code cloud session, and the repository holds the organization's defaults.
- Everything public. Rejected: the order security gaps get closed in, product direction, OKRs and dropped work would be
  public before they are announced.
- Everything private. Rejected: execution stays public, so outside contributors can follow it and each repository's
  contribution policy applies (ADR-0052), and a private repository on GitHub Free has no rulesets (ADR-0056).
- A Copier answer for the setting. Rejected: an update could carry it, but nothing needs carrying, and the Landing
  section is the project's own.
- A public curated roadmap repository, like `github/roadmap`. Left out until outsiders need the big picture.

## Consequences

- An outsider sees a public story alone, since its epic link leads to a private issue: that is why the story stands on
  its own.
- A session that follows an epic in the planning repository needs that repository attached, so the Claude GitHub App's
  selected repositories include it.
- The planning repository's `main` is protected only by the hook, in the clones that run it (ADR-0056).
- A decision is public once it is made, while its deliberation may stay private.
- The commands that read the setting, the `epic:<owner/repo>#<number>` filters and the setup docs follow in the later
  stories of [NCodeGroup/project-template#617](https://github.com/NCodeGroup/project-template/issues/617).

## References

- [ADR-0042](0042-work-is-planned-as-epics-stories-and-plan-steps-on-a-kanban-flow.md): Work is planned as epics, stories and plan steps, on a Kanban flow
- [ADR-0049](0049-an-issue-that-waits-on-other-work-is-filed-blocked-by-that-works-issue.md): An issue that waits on other work is filed blocked by that work's issue
- [ADR-0050](0050-an-issue-names-the-repositories-its-work-needs.md): An issue names the repositories its work needs
- [ADR-0051](0051-issues-take-jiras-names-epic-story-task-bug-and-sub-task.md): Issues take Jira's names: Epic, Story, Task, Bug and Sub-task
- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states its contribution policy, and the baseline enforces it
- [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md): NCodeGroup is on GitHub Free, so a private repository is protected by the hook
- [NCodeGroup/project-template#617](https://github.com/NCodeGroup/project-template/issues/617)
- [#621](https://github.com/NCodeGroup/project-template/issues/621)
