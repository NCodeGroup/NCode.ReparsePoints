# 0915. The evals' federation rule matches the repository's immutable OIDC subject

- **Status:** Accepted
- **Date:** 2026-12-18
- **Amends:** 0905

## Context

[ADR-0905](0905-the-evals-sign-in-to-claude-through-workload-identity-federation.md) gives a GitHub Actions job's `sub`
claim as `repo:<owner>/<repo>:environment:<name>`, and its decision 2 has the federation rule match
`repo:NCodeGroup/project-template:environment:evals`. The template's repository has GitHub's immutable OIDC subject on:
`gh api repos/NCodeGroup/project-template/actions/oidc/customization/sub` answers `"use_immutable_subject":true` and
`"sub_claim_prefix":"repo:NCodeGroup@12114478/project-template@1432672238"`, so a job's `sub` claim names the owner and
the repository each with its id. A rule set up as decision 2 says refused the first run's exchange with
`match_subject_prefix`. The Claude Console's wizard also seeds a rule's `event_name` claim with `push`, while the Evals
workflow runs on `workflow_dispatch`.

## Decision

1. In a repository with the immutable subject on, a job's `sub` claim is
   `repo:<owner>@<owner id>/<repo>@<repo id>:environment:<name>`, and the federation rule matches that exact subject:
   for the template's repository, `repo:NCodeGroup@12114478/project-template@1432672238:environment:evals`. This
   replaces the subject in ADR-0905 decision 2; the rule's `repository_owner` claim, its audience and its token
   lifetime stand. A repository renamed or made again gets other ids, so it can't take the rule over.
2. The rule's `event_name` claim is `workflow_dispatch`, the event the Evals workflow runs on, never the `push` the
   Console's wizard seeds.

## Options considered

- The subject ADR-0905 gives, `repo:<owner>/<repo>:environment:<name>`. Rejected: GitHub never sends it while the
  repository has the immutable subject on.
- Turning the immutable subject off so that subject matches. Rejected: a rule that matches names alone would trust a
  repository made again under the same name.
- The immutable subject, with the ids (chosen).

## Consequences

- A person sets the rule's subject and its `event_name` in the Claude Console as this record says, once.
- ADR-0905's sentence on the `sub` claim holds only for a repository without the immutable subject.

## References

- [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md): the shipped commands improve
  through measured changes to their text.
- [ADR-0905](0905-the-evals-sign-in-to-claude-through-workload-identity-federation.md): the evals sign in to Claude
  through workload identity federation.
