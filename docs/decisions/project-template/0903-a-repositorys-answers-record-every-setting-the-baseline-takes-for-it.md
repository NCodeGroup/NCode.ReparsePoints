# 0903. A repository's answers record every setting the baseline takes for it

- **Status:** Accepted (amended by 0930 and 0932)
- **Date:** 2026-12-09
- **Amends:** 0028, 0064, 0068

## Context

[ADR-0068](0068-a-repositorys-answers-are-its-manifest-and-the-baseline-needs-only-its-name.md) makes a
repository's `.copier-answers.yml`, the Landing section of its `AGENTS.md` and its workflows its manifest, so
`tools/Set-RepositoryBaseline.ps1 -Repo <owner>/<name>` needs no other argument. Two settings have no answer, so they
come only from the command line. A project whose own workflows add checks a pull request must pass, such as a reference
test on two operating systems or a benchmark gate, can name them only with `-RequireChecks`, which replaces every check
the answers imply, so its maintainer names the template's checks again, from memory, on every run. A ruleset recreated
from scratch loses those checks, and `.template/Test-MergeGate.ps1` doesn't count them as part of the gate
([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)). A project
whose releases get files after they are published, in a way the baseline doesn't find in its workflows, keeps mutable
releases only while each run passes `-SkipImmutableReleases`
([ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md)).

## Decision

1. **Every setting the baseline takes for one repository is an answer of that repository.** A run with `-Repo`
   alone applies each one, and a run with `-All` applies each repository's own. A setting the baseline gains later
   gets an answer too, unless the manifest already records it.
2. **The `required_checks` answer lists the checks of the project's own workflows that the merge gate requires.** It
   is a comma-separated list, as `container_dockerfile` is, not asked when the project is created and recorded only
   while it is set, with `.template/Update-Project.ps1 -Data @{ required_checks = '<check>, <check>' }`. The checks
   the answers imply, in the baseline and in `.template/Test-MergeGate.ps1`, are the jobs the template renders, the
   `e2e_check` answer's check, then each entry of the list once. An entry is required once a workflow on the default
   branch that runs on `pull_request` defines its job, and is listed as waiting until then, as ADR-0068 says of every
   check the answers imply. Copier refuses an empty entry, a character other than letters, digits, spaces, `(`, `)`,
   `.`, `_`, `/` and `-`, and an entry named twice.
3. **`e2e_check` stays.** Its check is one more beside the list, so every answers file that holds it keeps working.
4. **The `mutable_releases` answer keeps a repository's releases mutable.** Answered `true`, and recorded only while
   it is set, it leaves immutable releases off, as `-SkipImmutableReleases` does for one run, and the line says why.
   Where they are on already, the run prints a notice with the command that turns them off, since the baseline never
   loosens a setting. An answers file the run can't read leaves them off, and the line says why. A project created
   with the answer gets a `SECURITY.md` without the paragraph that says releases are immutable.
5. **The merge value stays in `AGENTS.md`.** The Landing section's `merge` line records it, and the baseline reads
   it. `-Merge auto` sets up the gate for one run, before the pull request that writes that line lands, and gets no
   answer.
6. **The command-line overrides stay, for one run.** `-RequireChecks` with names replaces the checks the answers
   imply, `-RequireChecks auto` reads the latest merged pull request, and `-SkipImmutableReleases` leaves every
   repository of the run mutable. The answers are the normal path.

This amends ADR-0068 decision 3, whose checks come from the template's jobs and the `e2e_check` answer alone, so
`-RequireChecks` is the only way to name others; ADR-0064 decision 1, whose required checks are the ones the stack
needs; and ADR-0028, whose `-SkipImmutableReleases` is the only way to keep a repository's releases mutable without a
workflow the baseline finds.

## Options considered

- Read the job names out of the workflows. Rejected: a workflow may define jobs the gate should not require.
- Fold `e2e_check` into `required_checks`. Rejected: every answers file that holds `e2e_check` would need a migration,
  and the two are read the same way.
- A file of the repository's own baseline settings. Rejected: it is a second manifest beside the answers, which
  ADR-0068 rejected.
- An answer for the merge value. Rejected: the Landing section of `AGENTS.md` records it already, and two records of
  one value drift apart.
- An answer for each setting the baseline takes for one repository (chosen).

## Consequences

- `tools/Set-RepositoryBaseline.ps1 -Repo <owner>/<name>` requires a project's own checks and keeps its releases
  mutable with no other argument, and a ruleset recreated from scratch gets the same checks.
- `.template/Test-MergeGate.ps1` reports the gate incomplete while a check the answer names isn't required.
- A run with `-RequireChecks` names every check, the template's too, as before.

## References

- [ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md): GitHub releases are immutable and their
  tags signed.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch, and is held to that all the time.
- [ADR-0068](0068-a-repositorys-answers-are-its-manifest-and-the-baseline-needs-only-its-name.md): a repository's
  answers are its manifest, and the baseline needs only its name.
