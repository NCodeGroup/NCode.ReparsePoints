# 0059. A curated project invites a pull request on its issue, never with a label

- **Status:** Accepted
- **Date:** 2026-11-29
- **Amends:** 0052

## Context

[ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md) gives a `curated`
project issues and discussion from anyone, and code by invitation while the design settles: `CONTRIBUTING.md` says a
pull request from outside the maintainers is merged only when a maintainer asked for it, and `AGENTS.md` says a
maintainer asks for it on its issue. Its ninth decision has `good first issue` and `help wanted` route an issue to the
community only where the answer is `open`, and says that elsewhere neither label is used. It doesn't say how a
`curated` project invites the code it wants.

NCodeGroup/PropertyBag, a `curated` library, labels three issues `help wanted` and `good first issue` as its
maintainer's request for a pull request. Its own `docs/best-practices-badge.md` then answers the gold criterion
`small_tasks` Met, while the template-owned `docs/best-practices-criteria.md` answers it Unmet for every project
whose answer isn't `open`, and `/triage-issues` flags the labels
([NCodeGroup/project-template#638](https://github.com/NCodeGroup/project-template/issues/638)).

Constraints found:

- Pull-request-sweeping agents search for these labels, which is why ADR-0052 exists: a label invites anyone, not the
  person a maintainer asked.
- The baseline restricts pull request creation to collaborators in a `curated` repository (ADR-0052's fifth
  decision), so an outside contributor who answers a label can't open the pull request it invites.

## Decision

1. **The labels are `open`'s alone.** A `curated` project, like a `maintainers` one, labels no issue `good first issue`
   or `help wanted`. A `curated` maintainer invites a pull request in a comment on its issue that names whom it asks,
   who then needs the access the baseline's collaborators-only pull request setting allows.
2. **`small_tasks`.** It stays Unmet outside `open`: `docs/best-practices-criteria.md` says a `curated` project invites
   a pull request in a comment on its issue, never with a label, and the criterion asks for tasks offered to new
   contributors in general.
3. **A project that has the labels.** A `curated` or `maintainers` project removes the labels from its open issues, or
   answers `open` once it takes outside pull requests. `/triage-issues` keeps flagging them, and the update's
   contribution policy note says so.

## Options considered

- Answer `small_tasks` Met for a `curated` project while open issues carry a label a maintainer added as an
  invitation, and have triage leave those labels alone (rejected): it reverses ADR-0052's ninth decision, counts as an
  invitation a label anyone can answer and the agents ADR-0052 guards against search for, and offers work the
  baseline's pull request setting refuses to an outside contributor.
- Keep the labels with a note that they're by invitation only (rejected): a sweeping agent reads the label, not the
  note.
- The labels for `open` alone, and an invitation in a comment on the issue (chosen).

## Consequences

- A `curated` project's `docs/best-practices-criteria.md`, `/triage-issues` report and `CONTRIBUTING.md` agree: no
  label, and `small_tasks` Unmet until the answer is `open`.
- NCodeGroup/PropertyBag removes the labels from its three issues and asks in a comment on each, or answers `open`.

## References

- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states its contribution policy, and the baseline enforces it
- [NCodeGroup/project-template#638](https://github.com/NCodeGroup/project-template/issues/638)
