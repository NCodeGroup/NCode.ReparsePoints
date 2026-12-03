# 0073. Each image is built for every platform, checked, signed and attested before release workflows start

- **Status:** Accepted (amended by 0074, 0076, 0083 and 0085)
- **Date:** 2026-12-02
- **Amends:** 0064, 0071

## Context

[ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md) publishes each image of a
release for one platform, `linux/amd64`, and leaves five gaps.

- [#711](https://github.com/NCodeGroup/project-template/issues/711): an image runs on `linux/arm64` hosts too, but the
  workflows build, scan and push one platform, so a project that deploys to both builds the second outside the template
  and its digest is on no record.
- [#712](https://github.com/NCodeGroup/project-template/issues/712): nothing runs a project's own check of an image,
  such as the port it exposes or the user it runs as, before the image is scanned and pushed, so a wrong image is
  found after it ships.
- [#713](https://github.com/NCodeGroup/project-template/issues/713): an image carries a provenance attestation and no
  list of what it contains, so a consumer can't read its software bill of materials from the registry.
- [#714](https://github.com/NCodeGroup/project-template/issues/714): a GitHub attestation is read by `gh` alone, and
  the tools that gate a deployment, such as Flux, Kyverno and the policy controller, verify a cosign signature, so
  none of them can tell that the template's workflow built an image.
- [#715](https://github.com/NCodeGroup/project-template/issues/715): a project's own release workflows, such as one
  that publishes a chart for the image, start from the release event, before the images exist, so they can't name an
  image's digest or rely on it.

As ADR-0010 asks, this record decides the pipeline's consumer-visible changes, the answers, `image.json`'s shape and
the signing identity, before they are built.

## Decision

`publish-image.yml` and `container-image.yml` build every image for every platform the project names, check it, scan
it, push it as one index, attest and sign it in a public repository, record it, and only then start the project's own
release workflows.

1. Jobs: `publish-image.yml` runs `check` (`contents: read`), then `build` (`contents: read`; one leg for each image
   and platform on its native runner: build, image check, Grype scan, save), then `publish` (`packages: write`; for
   each image, pushes each platform's image by digest, then one index under the version tag), then `attest` (for each
   image and platform) and `sign` (for each image), both in a public repository only, with `attestations`, `id-token`
   and `packages` write and `contents: read`, then `record` (`contents: write`), then `dispatch` (`actions: write`).
   `container-image.yml` builds, checks and scans every Dockerfile on every platform and keeps its one
   `Container image` job.
2. Platforms (`container_platforms`, a `str` answer that is blank by default and not asked): a comma-separated list of
   `linux/amd64` and `linux/arm64`, each once, only with `container_dockerfile`. Blank means `linux/amd64`, today's
   build. `linux/amd64` runs on `ubuntu-latest` and `linux/arm64` on `ubuntu-24.04-arm`. There is no QEMU emulation and
   no other platform, since GitHub hosts native runners for these two only.
3. Build: `docker buildx build --platform <platform> --file <Dockerfile> --tag <local tag> --load --provenance=false
   --sbom=false .` on the platform's runner with Buildx's docker driver. BuildKit's attestations are off, since the
   build holds no registry credential. container-image.yml builds with Buildx's docker-container driver and reads the
   GitHub Actions cache instead; publish-image.yml keeps this build and reads no cache
   ([ADR-0074](0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md)).
4. Push: `publish` installs crane v0.22.1 from its release archive, checked against a SHA-256 the workflow holds. For
   each platform it takes `crane digest --tarball` and runs `crane push <tar> <image>@<digest>`, with no tag, then
   `docker buildx imagetools create --tag <image>:<version> <refs>` makes the index. The version stays the image's only
   tag. The result is always an index, a single platform too, so a consumer handles one shape. A tag the registry holds
   pushes nothing. Either way `docker buildx imagetools inspect --raw` reads the index, which must be an index with
   exactly one image for each named platform.
5. Record: each entry of `image.json` gains `platforms`:
   `{"image","tag","digest","platforms":[{"platform","digest"}]}`, where `digest` is the index's and `platforms` follows
   the answer's order. `/run-epic` and ADR-0072 read only `image`, `tag` and `digest`.
6. Image check: `<Dockerfile>.test.ps1` beside the Dockerfile, PowerShell as ADR-0021 orders a project's tooling, run as
   `pwsh -NoProfile -File <check> -Image <local tag> -Platform <platform>` after the build and before the scan, in
   every leg of both workflows. A non-zero exit fails the leg before anything is pushed. A Dockerfile with no such file
   has no check.
7. SBOM: Syft v1.57.2, through `anchore/sbom-action`, reads the pushed platform image by its digest, so the SBOM
   describes the pushed bytes even when a rerun finds the tag held, as SPDX JSON. `actions/attest` v4.2.1 attests it
   with `push-to-registry` on the platform's digest, skipped when one verifies, and on the index's digest always, so
   the index carries one for each platform. `gh attestation verify --predicate-type https://spdx.dev/Document/v2.3`
   verifies it.
8. Private repositories get no SBOM, signature or attestation, for ADR-0071's decision 7: Sigstore's public log would
   publish the repository's name. No SBOM is a release asset: whoever can pull the image runs
   `syft ghcr.io/<owner>/<name>@<digest>` on the recorded digest.
9. Signature: cosign v3.1.5, installed by `sigstore/cosign-installer`, signs keyless with the run's OIDC token, in
   cosign 3's default bundle format as an OCI referrer, which Flux's source-controller verifies since 1.8.0. `sign`
   signs the index and each platform's digest explicitly, with no `--recursive`, skips a digest that verifies, then
   verifies every one with the job's registry login, since a public repository's first package is private. The job
   verifies with its registry login, which fails the job, then anonymously, which only warns while the package is
   private (ADR-0071 decision 11). The identity is
   `https://github.com/<owner>/<repo>/.github/workflows/publish-image.yml@refs/tags/<tag>` and the issuer
   `https://token.actions.githubusercontent.com`. A consumer pins
   `--certificate-identity-regexp '^https://github\.com/<owner>/<repo>/\.github/workflows/publish-image\.yml@refs/tags/v'`.
10. Tag: `check` refuses a run whose `github.ref` isn't `refs/tags/<tag>`, so signatures and attestations name the
    tag. `Publish-Release.ps1` dispatches with `ref=<tag>`, a release event's ref is the tag, and a run by hand starts
    from the tag.
11. Release workflows (`container_release_workflows`, a `str` answer that is blank by default and not asked): a
    comma-separated list of files in `.github/workflows/`, each once, never `publish-image.yml` or
    `container-image.yml`, only with `container_dockerfile`. Each has a `workflow_dispatch` trigger with a `tag`
    input. A last job, `dispatch`, holds only `actions: write` and runs after `record` succeeded, starting each on the
    tag with `inputs[tag]` set to the tag. `check` refuses, before any push, a named workflow that is missing at the
    tag or has no `workflow_dispatch:` and `tag:` lines, and `dispatch` tries each, then fails naming those that didn't
    start. A full rerun starts them again, so each must push nothing over a version it published.
    `publish-image.yml` also starts `publish-chart.yml` where `helm_chart` names charts
    ([ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md)).

This record amends ADR-0064, whose `Container image` check now also runs each image's own check on every platform, and
ADR-0071's decisions 2, 5, 6, 7, 8 and 12.

## Options considered

- QEMU emulation of `linux/arm64` on an `amd64` runner (rejected): it is slow, and a native runner tests what deploys.
- An image check in Node.js, or with container-structure-test (rejected): ADR-0021 takes the first of Node.js, Go and
  PowerShell that fits the job, and Node.js doesn't fit here, since it would need `setup-node` and a `.node-version` in
  every image project, while PowerShell runs on every runner with no setup; container-structure-test is one more Go
  tool to pin, and it can't say that 8443/tcp is the only exposed port.
- A BuildKit SBOM (rejected): the build would need a registry credential.
- Provenance alone, with no signature (rejected): Flux, Kyverno and the policy controller verify cosign signatures,
  and none reads a GitHub attestation as one.
- Release workflows started by `Publish-Release.ps1` waiting for the images (rejected): it would hold
  `contents: write` throughout and miss runs started by a release event or by hand; the reasoning that a release's
  follow-ups run from the run that did the work, only after it succeeded and on one path, favours a job.
- Release workflows as reusable workflows (rejected): a caller the template owns must grant exactly the permissions
  the project's workflow declares.
- A job that dispatches the workflows (chosen), with native runners for the platforms (chosen), the check as
  `<Dockerfile>.test.ps1` (chosen), Syft's SBOM attested by `actions/attest` (chosen) and a cosign keyless signature
  (chosen): each is the smallest addition that every consumer's tooling reads.

## Consequences

- A project that names `linux/arm64` needs the `ubuntu-24.04-arm` runner, which a private repository's plan may lack.
- A release lasts as long as its slowest platform.
- A rerun may add a duplicate SBOM attestation to the index.
- A project's release workflows must be idempotent, since a full rerun starts them again.

## References

- [ADR-0010](0010-a-change-consumers-can-observe-is-decided-before-it-is-built.md),
  [ADR-0021](0021-tooling-is-written-in-nodejs-then-go-then-powershell.md),
  [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md),
  [ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md) and
  [ADR-0072](0072-a-story-blocked-by-an-image-release-starts-once-the-registry-lists-its-digest.md)
- `.github/workflows/publish-image.yml` and `.github/workflows/container-image.yml`
- [#711](https://github.com/NCodeGroup/project-template/issues/711),
  [#712](https://github.com/NCodeGroup/project-template/issues/712),
  [#713](https://github.com/NCodeGroup/project-template/issues/713),
  [#714](https://github.com/NCodeGroup/project-template/issues/714) and
  [#715](https://github.com/NCodeGroup/project-template/issues/715)
