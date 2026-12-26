# 0932. A repository not made from the template answers for the baseline alone

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0068 and 0903

## Context

The template's own repository wasn't made from the template, so it had no `.copier-answers.yml`, and
`tools/Set-RepositoryBaseline.ps1 -Repo NCodeGroup/project-template` alone couldn't set it up: its contribution policy
came from a custom property an owner sets by hand, and its required checks from `-RequireChecks` on every run
([ADR-0068](0068-a-repositorys-answers-are-its-manifest-and-the-baseline-needs-only-its-name.md)). A person who left the switch out
required other checks than the repository has.

An answers file would record both, but the baseline adds the jobs the template renders, such as `build-and-test`, to what
any answers file names, and this repository's workflows define none of them.

## Decision

1. **Such a repository keeps its answers for the baseline in `.copier-answers.yml`,** under a comment that says what the
   file is and that no Copier run writes it. The template's own holds `contributions: maintainers` and
   `required_checks: test`.
2. **A file with neither `_src_path` nor `stack` implies only the checks it names.** Copier writes `_src_path` in every
   file it makes and the template always asks for `stack`, so a file that lacks both came from neither. One that lacks
   only one of them keeps the template's jobs, since a damaged file must not drop a required check.
3. **Every reader of the file agrees.** `Get-RequiredContexts` is the same in the baseline and in
   `.template/Test-MergeGate.ps1`, which then needs no case of its own for the template's repository. The scorecard takes
   the newest release as the version of a repository whose file has no `_commit`, and the adoption checklist and
   `plan-template-update` say that such a repository wasn't made from the template.
4. **This amends two records.** ADR-0068 decision 3 gains: "An answers file with neither `_src_path` nor `stack` is one
   the repository wrote for the baseline alone. It implies only the checks its own answers name." ADR-0903 decision 2
   gains: "In an answers file with neither `_src_path` nor `stack`, the checks the answers imply leave out the jobs the
   template renders."

## Options considered

- Keep passing `-RequireChecks`. Rejected: the run that forgets it requires the wrong checks, or none.
- A file of another name for such a repository. Rejected: every reader would look in two places for one answer.
- An answer that says the file is the baseline's alone. Rejected: the two keys the file lacks already say so.
- The same file, read by the keys it lacks (chosen).

## Consequences

- One command, with the repository's name alone, sets up the template's repository as it does every other.
- The ruleset changes when a person next runs the baseline with the checks named, and until then the merge gate accepts
  a ruleset that requires more checks than the file names.
- A file someone writes by hand with `stack` alone still implies the template's jobs.

## References

- `tools/Set-RepositoryBaseline.ps1`, `tools/command-scorecard.mjs` and `tools/Get-AdoptionChecklist.ps1` in the project
  template's repository, and `.template/Test-MergeGate.ps1`
- [ADR-0068](0068-a-repositorys-answers-are-its-manifest-and-the-baseline-needs-only-its-name.md): A
  repository's answers are its manifest, and the baseline needs only its name
- [ADR-0903](0903-a-repositorys-answers-record-every-setting-the-baseline-takes-for-it.md): A repository's answers
  record every setting the baseline takes for it
- [NCodeGroup/project-template#1137](https://github.com/NCodeGroup/project-template/issues/1137)
