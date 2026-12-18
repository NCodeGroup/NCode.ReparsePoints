# 0913. A new project's Landing section starts with `merge: auto`

- **Status:** Accepted
- **Date:** 2026-12-17
- **Amends:** 0065

## Context

[ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md) has each repository opt in
to `merge: auto` by writing it, and rejects `auto` as the default, since a template update never changes how a project
lands. A new project's `AGENTS.md` took `merge: person`, so every project that wanted its agents to land a clean pull
request had to switch the line itself once its merge gate was complete.

## Decision

1. The template's `## Landing` section starts a new project with `merge: auto`.
2. A missing `merge` line still means `person`, and a template update never writes the line, so a project that exists
   keeps the value it has. This keeps ADR-0065 decisions 1 and 2 for every project that exists.
3. Under `merge: auto`, only a repository whose merge gate is complete lands this way, as ADR-0065 decision 6 says. A
   new project whose gate isn't complete, or whose plan can't enforce it, such as a private repository on GitHub Free,
   lands as under `merge: person`, and `.template/Set-RepositoryBaseline.ps1` prints a notice to set `merge: person`
   where the repository can't hold `auto`.

## Options considered

- Keep `merge: person` as the new-project value (ADR-0065). Rejected: each project then makes the same switch by hand
  as soon as its gate is complete.
- Start a new project with `merge: auto` (chosen): the gate (ADR-0064) decides whether it lands, and a missing line
  keeps the old behavior.
- Make a missing line mean `auto`. Rejected: a project that exists would change how it lands with no change of its own.

## Consequences

- A new project lands its clean pull requests with no person's action once its gate is complete.
- A new private repository on GitHub Free sets `merge: person` when the baseline says so.
- ADR-0065's rejected option "`merge: auto` as the default" now applies to a missing line only.

## References

- [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md): NCodeGroup is on
  GitHub Free, and a private repository is protected by the hook.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
