# 0058. A project's contribution policy is cited from its README.md

- **Status:** Accepted
- **Date:** 2026-11-29
- **Amends:** 0052

## Context

[ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md) has each project
record its contribution policy as its `contributions` answer and state it in `CONTRIBUTING.md` and `README.md`. An
organization's `.github` repository holds the organization's default community health files: GitHub shows its
`CONTRIBUTING.md` in every repository of the organization that has none of its own (GitHub Docs, "Creating a default
community health file", read on 2026-11-28). That file is the organization's guide, so it states the policy of no one
repository, and the `.github` repository states its own policy in its `README.md`. A template-owned text that cites
`CONTRIBUTING.md` for the policy, such as the `small_tasks` row of `docs/best-practices-criteria.md`, then points
that repository's Best Practices evidence at text that doesn't state its policy
([NCodeGroup/project-template#604](https://github.com/NCodeGroup/project-template/issues/604)).

## Decision

1. **Where the policy is stated.** Every project states its contribution policy in `README.md`. Its
   `CONTRIBUTING.md` states it too, except in an organization's `.github` repository, whose `CONTRIBUTING.md` is the
   organization's default guide.
2. **What the template cites.** A template-owned text that names where a project states its policy cites the
   `contributions` answer and `README.md`, whose template states the policy for each of the three answers, and never
   `CONTRIBUTING.md`. A text may still cite `CONTRIBUTING.md` for how to contribute, such as the `good first issue`
   label of an `open` repository. A project-owned text, such as `AGENTS.md`, `README.md` or `docs/replies.md`, is
   written once, when the project is created and its own `CONTRIBUTING.md` states the policy, so it may cite that
   file; an organization's `.github` repository, whose `CONTRIBUTING.md` becomes the organization's guide, corrects
   its own copies.
3. **Amendment.** ADR-0052's first consequence reads: every project made from the template states its policy in
   `README.md`, and in `CONTRIBUTING.md` unless that file is its organization's default guide.

## Options considered

- Detect the `.github` repository by its `project_name` and cite `README.md` only there (rejected): the template
  can't confirm the name is the repository's, and two texts would say one fact.
- Cite the `contributions` answer alone (rejected): `.copier-answers.yml` is a record for tools, and a Best Practices
  reviewer reads the policy in a document written for people.
- Rewrite ADR-0052's Consequences (rejected): the template amends an accepted record with a new one.
- Cite the answer and `README.md` in every project (chosen).

## Consequences

- The `small_tasks` row of `docs/best-practices-criteria.md` cites the `contributions` answer and `README.md` where
  the answer isn't `open`, so an organization's `.github` repository's evidence names text that states its policy.
- An organization's `.github` repository keeps its own project-owned texts, such as `README.md` and
  `docs/replies.md`, citing `README.md` for its policy.

## References

- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states its contribution policy, and the baseline enforces it
- [GitHub Docs, "Creating a default community health file"](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file)
- [NCodeGroup/project-template#604](https://github.com/NCodeGroup/project-template/issues/604)
