# 0056. NCodeGroup is on GitHub Free, so a private repository is protected by the hook

- **Status:** Accepted
- **Date:** 2026-11-29
- **Amends:** 0005, 0020 and 0044

## Context

NCodeGroup/planning ([#617](https://github.com/NCodeGroup/project-template/issues/617),
[#618](https://github.com/NCodeGroup/project-template/issues/618)) is a private repository on GitHub Free. GitHub
refused its rulesets with "Upgrade to GitHub Pro or make this repository public to enable this feature." (HTTP 403), so
the baseline applied nothing. CodeQL's upload failed with "Advanced Security must be enabled for this repository to use
code scanning.", and Scorecard stopped with "Resource not accessible by integration". Both were red on every push.

## Decision

1. NCodeGroup stays on GitHub Free and buys no GitHub Team, Enterprise or Code Security. A private repository is a Free
   private repository: it never has rulesets, code scanning or secret scanning, and the template treats that as the
   normal case, not an error.
2. Such a repository's default branch is protected by `.githooks/pre-push`: its `AGENTS.md` says `- protect: hook`, and
   each clone runs `git config core.hooksPath .githooks`. This amends [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md),
   whose ruleset GitHub Free can't give a private repository. `New-Project.ps1 -CreateRemote -Visibility private`
   writes the line before the first commit. `tools/Set-RepositoryBaseline.ps1`, where GitHub refuses the rulesets with
   an upgrade message, reports them as not available, names the fix or says the hook provides the protection, and
   applies every other setting. Any other refusal still fails the repository.
3. `codeql.yml` and `scorecard.yml` run their analysis only in a public repository. This amends [ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md):
   a private repository runs no CodeQL workflow, and the baseline gives it no code-scanning rule. Each reads the
   repository's visibility from the REST API, `gh api "repos/$env:GITHUB_REPOSITORY" --jq .private`, in a job the
   analysis needs, because a scheduled run's event payload may carry no `repository`. A failed read fails the run, so a
   public repository never loses CodeQL or Scorecard silently. A skipped job passes, so the checks stay green. There is
   no repository variable: no plan change is coming, and the read needs no state. `codeql.yml` is project-owned, so
   `.template/Update-Project.ps1` names the change.
4. Buying a plan that offers rulesets or code scanning on a private repository supersedes this record, and the
   condition changes with it.

## Options considered

- A repository variable that the baseline sets from the plan. Rejected: it is state that no plan change needs.
- `if: ${{ !github.event.repository.private }}` on each job. Rejected: GitHub doesn't document `repository` in a
  scheduled run's payload, and where it is missing the condition is true, so the weekly run fails in a private
  repository.
- `New-Project.ps1` printing the steps instead of writing `protect: hook`. Rejected: the hook is the only protection such
  a repository can have.
- Deleting `scorecard.yml` from a private project through `project_owned_files`, as
  [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md) asked. Replaced: the condition keeps the file the
  same everywhere.

## Consequences

- A private repository runs no CodeQL and publishes no Scorecard result.
- The hook protects only clones that run it, so a push from a clone without it, or from GitHub's web editor, still
  reaches `main`.
- A project's own `codeql.yml` needs the template's visibility read and condition copied into it by hand.

## References

- [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md): The default branch accepts changes only through pull requests that pass CI
- [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md): A GitHub project is scored by OpenSSF Scorecard
- [ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md): A fork's pull request merges without a bypass
- The template's `tools/Set-RepositoryBaseline.ps1`, `New-Project.ps1`, `.github/workflows/codeql.yml`,
  `.github/workflows/scorecard.yml` and `.template/Update-Project.ps1`
- [NCodeGroup/project-template#618](https://github.com/NCodeGroup/project-template/issues/618)
