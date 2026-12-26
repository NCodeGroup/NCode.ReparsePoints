# 0068. A repository's answers are its manifest, and the baseline needs only its name

- **Status:** Accepted (amended by 0903 and 0932)
- **Date:** 2026-11-30
- **Amends:** 0030

## Context

The default branch takes changes only through pull requests whose required checks pass
([ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md)), and the merge gate is held to that
all the time ([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)).
The checks a ruleset should require differ by repository and follow its workflows: a required check whose job is gone
never reports and blocks every merge, and a job the ruleset doesn't require gates nothing. A ruleset that nothing keeps
current drifts from the workflows as each template update changes them. The repository already says what it needs: its
answers file, the Landing section of its `AGENTS.md` and the workflows on its default branch.

## Decision

1. The manifest is what the repository already has: `.copier-answers.yml`, the Landing section of `AGENTS.md` and the
   default branch's workflows. There is no new manifest file. Copier's update keeps the answers current, so the manifest
   follows each template update.
2. Visibility, writers and secrets are read from GitHub on each run and never recorded. They change outside the
   repository's files, and the answers file can't be trusted for them. What differs by visibility stays a live read: a
   private repository on GitHub Free gets no rulesets
   ([ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md)). The derived
   checks are the same for a public and a private repository.
3. In a repository with `.copier-answers.yml`, and without `-RequireChecks`, the baseline derives the required checks:
   1. The contexts the answers imply, the same list `.template/Test-MergeGate.ps1` checks. `Check sign-off` is left
      out, since the contribution policy adds it
      ([ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md)). Each context
      is required once a workflow on the default branch that runs on `pull_request` defines its job.
   2. A check "Protect main" already requires stays while another app, or none, reports it, or while a workflow on the
      default branch still names it. A GitHub Actions check that no workflow names is dropped, since it never reports
      and blocks every merge.
   3. Where that leaves none, the GitHub Actions jobs that passed on the latest merged pull request, leaving out a job
      whose workflow filters `pull_request` by paths.

   A file the baseline can't read leaves the checks as they are.
4. `-RequireChecks` stays an override. A repository without `.copier-answers.yml` keeps its checks as they are.
5. `-Repo` takes `<owner>/<name>` as well as the name, so one copied value is enough.
6. After an update, `Update-Project.ps1` prints the one command to run, so the ruleset catches up with the new template.
7. A run that leaves "Protect main" otherwise alone adds the code-scanning rule to it when it has none and CodeQL runs
   on pull requests: a workflow on the default branch runs CodeQL on `pull_request` and CodeQL's default setup is off,
   or the default setup is configured with at least one language. It sends the ruleset's rules alone and never switches
   the default setup's query suite, since the extended suite can raise new alerts the rule then blocks on. A rewrite
   still adds the rule and switches the suite, as
   [ADR-0030](0030-the-code-scanning-rule-is-added-only-where-codeql-analyzes-a-language.md) says. A default setup it
   can't read adds no rule, and the line says why.

## Options considered

- A new manifest file. Rejected: it is a second source of truth beside the answers.
- Keep every existing check. Rejected: a check whose job is gone blocks every merge.
- Drop every check the answers don't imply. Rejected: it loosens a live check that a person required.
- Rewrite the whole ruleset when the rule is missing. Rejected: it would switch every repository's query suite on an
  `-All` run.
- Derive the checks from the manifest on every run (chosen).

## Consequences

- One command, with the repository's name, sets up every repository.
- A template update reaches GitHub settings once someone runs that command.
- Nothing runs the baseline without a person: a scheduled run needs an admin App token, which is a privileged secret.

## References

- [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md): the default branch accepts changes
  only through pull requests that pass CI.
- [ADR-0030](0030-the-code-scanning-rule-is-added-only-where-codeql-analyzes-a-language.md): the code-scanning rule is
  added only where CodeQL analyzes a language.
- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): each repository
  states its contribution policy, and the baseline enforces it.
- [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md): NCodeGroup is on
  GitHub Free, and a private repository is protected by the hook.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch, and is held to that all the time.
