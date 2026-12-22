# 0926. The baseline turns off approval settings that block every merge in a ruleset of the owner's

- **Status:** Accepted
- **Date:** 2026-12-21
- **Amends:** 0031, 0034 and 0921

## Context

`tools/Set-RepositoryBaseline.ps1` turns off two approval settings in its own "Protect main" ruleset where they block
every merge: approval of the last push where no approval is required
([ADR-0031](0031-the-baseline-turns-off-approval-of-the-last-push-where-no-approval-is-required.md)), and, where one
person has write access and NCode Review's approver isn't set up, the required approval with it
([ADR-0034](0034-with-one-writer-the-baseline-requires-no-approval.md)). Nobody can meet either there: GitHub lets no
author approve their own pull request, and counts toward a required approval only a review from someone with write
access other than the author.

A ruleset of another name on the default branch, a ruleset of the owner's, can hold the same settings. ADR-0031
decision 4 and ADR-0034 decision 5 keep its approvals as its owner set them and print a notice with the `gh api`
command that changes them, and
[ADR-0921](0921-the-baseline-gives-a-ruleset-of-the-owners-the-merge-gates-queue-merging-as-that-ruleset-allows.md)
decision 3 keeps those notices while the baseline writes the merge queue and the up-to-date requirement into such a
ruleset, sending only its rules with those parameters changed. Every merge there stays blocked until a person runs the
printed command in each repository ([#1580](https://github.com/NCodeGroup/project-template/issues/1580)).

## Decision

1. **A ruleset of the owner's on the default branch loses the approval settings that block every merge, as "Protect
   main" does.** The baseline turns approval of the last push off where the ruleset requires no approval, unless
   `code-review.yml` passes `approve: true` and NCode Review's approver is set up or a second person has write access,
   so an approval someone can give meets it. Where one person has write access and the approver isn't set up, it
   requires no approval and no approval of the last push. It decides both as ADR-0031 decisions 1 to 3, ADR-0034
   decisions 1 to 4 and [ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md) decision 2 decide
   them for "Protect main", sends only the ruleset's rules with those parameters changed, in the same write as the merge
   queue and the up-to-date requirement, and `-WhatIf` shows each change.
2. **The rest of its approvals stays as its owner set it.** The baseline raises no approval in it, turns on no
   approval of the last push and no dismissal of stale reviews there, and a collaborators list it can't read lowers no
   approval in it, as ADR-0034 decision 4 says.
3. **A notice remains only for a write GitHub refuses.** Where GitHub refuses the change, in "Protect main" or in a
   ruleset of the owner's, the run prints the notice with the command that makes it, as ADR-0031 and ADR-0034 give it
   for a refusal, and goes on.
4. This amends ADR-0031 decision 4, whose ruleset of the owner's gets these changes too, and its decision 6, so the
   script loosens a ruleset of the owner's in these two ways, beside the up-to-date requirement ADR-0921 turns off,
   and in no other; ADR-0034 decision 5, whose notice remains for a refused write alone; and ADR-0921 decision 3, whose
   ruleset of the owner's keeps its approvals but for these two settings, and whose approval notices remain for a
   refused write alone.

## Options considered

- Keep the notice with the command, as ADR-0031 and ADR-0034 give it. Rejected: every merge in such a repository stays
  blocked until a person runs the command, and each run of the baseline prints it again.
- Turn off approval of the last push alone, and leave the required approval with one writer to the notice. Rejected:
  with one writer a required approval blocks every merge as surely, and the rulesets API writes both.
- Rename the ruleset "Protect main", so the baseline owns it. Rejected for the reason ADR-0921 gives: a rewrite would
  drop what its owner chose.
- Make the changes "Protect main" gets, in place, and nothing more (chosen).

## Consequences

- A repository protected by a ruleset of the owner's merges once a run of the baseline turns off the setting that held
  it, with no step for a person.
- The script loosens a ruleset of the owner's in these two ways. Neither setting can be met, so nothing a merge could
  have waited for goes.
- Where an approval someone can give meets approval of the last push, the baseline keeps it in a ruleset of the
  owner's, prints no notice for it, and raises nothing there.
- `-All -WhatIf` shows each such change for every repository before a run makes it.

## References

- `tools/Set-RepositoryBaseline.ps1` and `tests/Test-RepositoryBaseline.ps1` in the project template's repository
- [ADR-0031](0031-the-baseline-turns-off-approval-of-the-last-push-where-no-approval-is-required.md),
  [ADR-0034](0034-with-one-writer-the-baseline-requires-no-approval.md),
  [ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md) and
  [ADR-0921](0921-the-baseline-gives-a-ruleset-of-the-owners-the-merge-gates-queue-merging-as-that-ruleset-allows.md)
- [NCodeGroup/project-template#1580](https://github.com/NCodeGroup/project-template/issues/1580)
