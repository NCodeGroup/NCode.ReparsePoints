# 0076. A release publishes each Helm chart after its images

- **Status:** Accepted (amended by 0082, 0083 and 0085)
- **Date:** 2026-12-02
- **Amends:** 0028, 0064, 0071, 0073

## Context

`helm_chart` names one folder, and `helm-chart.yml` only lints and dry-runs it. A project that ships charts has no
workflow that packages them, pushes them or signs them: NCodeGroup/identity publishes two charts to the GitHub
container registry whose version and `appVersion` are its images' own
([#719](https://github.com/NCodeGroup/project-template/issues/719)).

As ADR-0010 asks, this record decides the consumer-visible change before it is built.

## Decision

A release publishes every chart the project holds, after its images are recorded.

1. `helm_chart` is a comma-separated list of chart folders, each once. One folder is a list of one.
2. `helm-chart.yml` checks each chart in a run of its own. Its one `Helm chart` job runs whatever those ended with and
   passes only once every chart did, so the merge gate keeps one required check
   ([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)).
3. `publish-chart.yml` is template-owned. It renders where `helm_chart` is set and the release line isn't `none`
   ([ADR-0074](0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md)).
   Each job holds only the permissions it lists:
   - `check` (`contents: read`) makes the same version, tag, commit and release checks as `publish-image.yml`. It
     refuses a release without `image.json` where the project has `publish-image.yml`. It names each chart from its
     `Chart.yaml` `name:`, sorted in ordinal order, and refuses an empty entry, a missing `Chart.yaml`, a name an OCI
     repository can't take and a name used twice.
   - `package` (`contents: read`) runs `helm package --version <version> --app-version <version>` with Helm v4.3.2, so
     a chart's version and `appVersion` are the release's version.
   - `publish` (`packages: write`) pushes to `oci://ghcr.io/<owner>/charts`, only after the registry answers 404 for
     the version.
   - `sign` (a public repository only) attests the provenance and pushes it, signs with cosign v3.1.5 keyless as
     `https://github.com/<owner>/<repo>/.github/workflows/publish-chart.yml@refs/tags/<tag>`, and verifies both.
   - `record` (`contents: write`) writes `chart.json`, compact and once, never rewritten:
     `{"charts":[{"chart":"ghcr.io/<owner>/charts/<name>","version":"<version>","digest":"sha256:<64 hex>"}]}`.
4. Order: the `dispatch` job of `publish-image.yml`, from
   [ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md),
   starts `publish-chart.yml` after `record`, and the chart workflow then has no `release:` trigger. Without images,
   `Publish-Release.ps1` starts it, and a release a person publishes does.
5. `release_policy` defaults to `tag+release` for a `helm_chart` project too, as it does for images
   ([ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md)).

## Options considered

- Chart jobs inside `publish-image.yml` (rejected): a project with charts and no images would have no workflow.
- A project-owned workflow through `container_release_workflows` (rejected): every project would write the same one.
- A chart repository index (rejected): one registry holds the images and the charts, signed alike.
- A chart version of its own (rejected): one version names the release.
- A template-owned workflow that starts after the images are recorded, one chart per run, with a list in the answer
  (chosen): it keeps one required check and one version.

## Consequences

- A chart with dependencies from a chart repository needs a project-owned workflow, as `helm-chart.yml` does.
- A public repository's first chart package is private until its owner changes it.
- Releases stay mutable, as
  [ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md) keeps them where an
  image publishes, amending [ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md): the release takes
  `chart.json` after it is published.
- A project under `release: none` renders no `publish-chart.yml`, so it enrols as it does for images, and the update's
  note and `.template/Test-MergeGate.ps1` say so.

## References

- [ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md),
  [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md),
  [ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md),
  [ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)
  and
  [ADR-0074](0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md)
- `.github/workflows/publish-chart.yml` and `.github/workflows/helm-chart.yml`
- [#719](https://github.com/NCodeGroup/project-template/issues/719)
