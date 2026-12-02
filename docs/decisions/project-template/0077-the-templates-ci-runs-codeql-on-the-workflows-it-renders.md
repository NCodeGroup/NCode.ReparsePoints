# 0077. The template's CI runs CodeQL on the workflows it renders

- **Status:** Accepted
- **Date:** 2026-12-02

## Context

The template's workflows live as `.jinja` sources, which CodeQL's actions analysis never reads. A project's `codeql.yml`
([ADR-0047](0047-codeql-yml-runs-like-ci-yml-and-steps-aside-for-a-repositorys-own-codeql-workflow.md)) analyzes the
rendered files, so an alert first shows in every project, on a file the project may not edit.
[NCodeGroup/identity#995](https://github.com/NCodeGroup/identity/issues/995)'s "Checkout of untrusted code" on
`publish-image.yml`'s `build` checkout is the example
([#727](https://github.com/NCodeGroup/project-template/issues/727)).

As ADR-0010 asks, this record decides the consumer-visible change before it is built.

## Decision

The template's CI analyzes the workflows it renders with CodeQL, and an alert it doesn't accept fails the build.

1. `.github/workflows/test-template.yml`'s `workflows` job renders two projects with `tests/New-WorkflowRender.ps1`:
   `library` (a .NET library: `nuget_package`, MIT, `contributions: open`, `claim_replies`, `code_review`, every
   workflow tool) and `deployable` (Python: two images on two platforms, a `container_release_workflows` workflow, two
   Helm charts, `code_review`, every workflow tool). Between them they render every workflow the template owns. A change
   that adds a workflow-rendering answer adds it to a case.
2. For each render, `github/codeql-action` v4.39.3 analyzes `actions` with `build-mode: none` and `security-extended`
   (the suite projects run,
   [ADR-0030](0030-the-code-scanning-rule-is-added-only-where-codeql-analyzes-a-language.md)), with `source-root` set to
   the render and `upload: never`. `tests/node/codeql-alerts.mjs` fails the job on any result that decision 3's table
   doesn't accept, by rule and workflow file, and the required `test` check fails with it. Because it uploads nothing,
   the job needs no `security-events: write` and passes on a fork's pull request, which
   [ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md) merges without a bypass.
3. An accepted alert is a row `` | `<rule id>` | `<workflow path in the render>` | <reason> | `` in this item. There are
   none: the analysis found no alert in either render when this was decided.

| Rule | Workflow | Reason |
| --- | --- | --- |
| — | — | None accepted. |

## Options considered

- Analyzing the `.jinja` sources (rejected): they aren't YAML, so CodeQL reads none of them.
- Uploading the results to the template's code scanning (rejected): default setup is on, and an alert on a generated
  file can't be fixed there.
- One render (rejected): `nuget_publisher` and the stacks exclude each other's workflows, so no one render holds them
  all.
- Two renders analyzed with `upload: never`, and an alert table (chosen).

## Consequences

- A new workflow pattern that CodeQL flags fails the template's CI before a project sees it.
- Each run adds two CodeQL jobs.
- A workflow-rendering answer that no case renders goes unanalyzed until a case adds it.

## References

- [ADR-0010](0010-a-change-consumers-can-observe-is-decided-before-it-is-built.md),
  [ADR-0030](0030-the-code-scanning-rule-is-added-only-where-codeql-analyzes-a-language.md),
  [ADR-0044](0044-a-fork-pull-request-merges-without-a-bypass.md) and
  [ADR-0047](0047-codeql-yml-runs-like-ci-yml-and-steps-aside-for-a-repositorys-own-codeql-workflow.md)
- `.github/workflows/test-template.yml` and `tests/node/codeql-alerts.mjs`
- [#727](https://github.com/NCodeGroup/project-template/issues/727)
