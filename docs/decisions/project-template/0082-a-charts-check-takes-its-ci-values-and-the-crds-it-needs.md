# 0082. A chart's check takes its CI values and the CRDs it needs

- **Status:** Accepted
- **Date:** 2026-12-02
- **Amends:** 0076

## Context

[ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md) decision 2's `helm-chart.yml` lints each chart
and applies it with `helm install --dry-run=server` on a bare `kind` cluster, always with the chart's default values. A
chart whose `values.schema.json` requires values fails both. A chart whose templates render custom resources, such as
cert-manager's `Certificate` and `Issuer`, fails the server-side dry run on a cluster without their CRDs.
NCodeGroup/identity has two such charts, both with CI values under `ci/` as chart-testing expects, so it made
`helm-chart.yml` project-owned and misses every template change to it
([#750](https://github.com/NCodeGroup/project-template/issues/750)).

## Decision

1. CI values: a chart's `ci/*-values.yaml` files, chart-testing's convention. The lint and the dry run run once with
   each, in name order, with `--values <file>`, and once with the default values only when the chart has none.
2. CRDs: the YAML files in the chart's `ci/crds/` folder, applied with `kubectl apply --server-side -f` and waited for
   with `kubectl wait --for condition=established --timeout=120s crd --all` before the dry run. A chart without the
   folder installs none. The workflow downloads nothing: the files are the project's own, reviewed as code.
3. The steps run in PowerShell and each failure names the chart and the values file, so `tests/Test-PublishChart.ps1`
   runs them with stand-ins.
4. `helm-chart.yml` stays template-owned with its one `Helm chart` check
   ([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)). A chart
   with dependencies from a chart repository still makes it project-owned, as ADR-0076 says.

## Options considered

- One file the template names, `ci/helm-chart-values.yaml`. Rejected: identity's charts already carry chart-testing's
  files, and one file can't hold two values sets.
- CRDs from URLs in an answer. Rejected: a download at check time is an input the template doesn't pin,
  [ADR-0008](0008-external-inputs-are-pinned-and-kept-current.md).
- `helm template --validate` that skips unknown kinds. Rejected: it hides what a real cluster refuses.
- chart-testing's `ct install`. Rejected: it installs into the cluster and needs the images.
- chart-testing's files and a CRD folder (chosen).

## Consequences

- A chart that needs CRDs keeps copies of them in `ci/crds/` and updates them with the operator's version.
- Each values file adds a lint and a dry run.
- `helm package` packs `ci/` into the chart unless the chart's `.helmignore` leaves it out.

## References

- [ADR-0008](0008-external-inputs-are-pinned-and-kept-current.md): external inputs are pinned and kept current.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch.
- [ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md): a release publishes each Helm chart after
  its images.
- `.github/workflows/helm-chart.yml`
- [#750](https://github.com/NCodeGroup/project-template/issues/750)
