# 0958. The baseline turns off suggested pull request branch updates

- **Status:** Accepted
- **Date:** 2026-12-28

## Context

A repository's "Always suggest updating pull request branches" setting (`allow_update_branch`) shows **Update branch** on
every pull request that is behind its base. Beside a merge queue that tests each pull request on the merged result, no
rule needs the branch current, so the button invites a press that costs a CI run and, with approval of the last push
required, a new approval
([ADR-0921](0921-the-baseline-gives-a-ruleset-of-the-owners-the-merge-gates-queue-merging-as-that-ruleset-allows.md)).
The setting is a repository-level choice that no ruleset or merge queue needs, so the baseline sets it the same way in
every repository.

## Decision

1. **The baseline turns the setting off in every repository it runs on.** It reads `allow_update_branch`, reports it as
   already set or set, and writes `false` where it is on; `-WhatIf` shows the change and a refused write is reported as
   not available.
2. **A ruleset that requires an up-to-date branch is unaffected.** A person can still update a branch by hand, and the
   up-to-date requirement ([ADR-0921](0921-the-baseline-gives-a-ruleset-of-the-owners-the-merge-gates-queue-merging-as-that-ruleset-allows.md))
   still decides whether one is needed.

## Consequences

- A rerun of the baseline repairs a repository where someone turned the setting on.
- A project that wants the suggestion turns it on after each baseline run, or takes it up with the template.
