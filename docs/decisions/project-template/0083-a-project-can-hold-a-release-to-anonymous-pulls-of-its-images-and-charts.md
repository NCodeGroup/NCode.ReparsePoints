# 0083. A project can hold a release to anonymous pulls of its images and charts

- **Status:** Accepted
- **Date:** 2026-12-02
- **Amends:** 0071, 0073, 0076

## Context

In a public repository, `publish-image.yml`'s `publish` job warns while a package is private
([ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md) decision 11), and its
`sign` job's anonymous verify only warns
([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md));
`publish-chart.yml` checks nothing anonymously
([ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md)). A project whose clusters pull each release
without credentials, such as NCodeGroup/identity, needs a release whose image or chart can't be pulled anonymously to
fail, not to pass with a warning or silently
([#751](https://github.com/NCodeGroup/project-template/issues/751)).

## Decision

1. A bool answer, `public_packages`, default no, not asked and recorded only while set, as the other publication
   answers are. Copier refuses it without a `container_dockerfile` or `helm_chart` answer.
2. Both workflows render it as `PUBLIC_PACKAGES: 'true'` or `'false'` in their `env:`, so their jobs' lines are the same
   in every project.
3. With it, `publish-image.yml`'s `sign` job, which verifies every signature anonymously after the logged-in verify,
   fails when one doesn't verify, naming each digest and how to make the package public. Without it, the job warns as
   ADR-0073 says. The `publish` job's visibility step still only warns: GitHub's packages API may refuse its token, and
   the anonymous verify is what a consumer does.
4. With it, `publish-chart.yml`'s `sign` job installs Helm v4.3.2, pulls the chart with
   `helm pull oci://<chart> --version <version>` and verifies its signature with cosign, both with empty registry
   configurations, and fails on either. Without it, nothing is checked anonymously, as ADR-0076 says.
5. Only a public repository's runs check, since the `sign` jobs run only there. A private repository's packages stay
   private (ADR-0071 decision 11).
6. Each `record` job waits for `sign`, so a failed check records no `image.json` or `chart.json` and starts no release
   workflow. Once the package is public, Re-run failed jobs completes the release.

## Options considered

- A line in `AGENTS.md`'s Landing section. Rejected: the Landing section says how agents land, and the publication's
  other settings are answers.
- Fail always. Rejected: a first package is private until its owner changes it.
- Fail the visibility step. Rejected: the packages API can refuse the token.
- An answer (chosen): the workflows are rendered from the publication's answers, and a project that wants anonymous
  pulls asks for them in one place.

## Consequences

- Under the answer, each new package's first release fails at `sign` until its owner makes the package public, then
  Re-run failed jobs records it.
- A project can rely on the template's workflows for anonymous pulls instead of a verification job of its own.
- A project without the answer sees no change: the image check still warns and charts aren't checked anonymously.

## References

- [ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md): a release publishes its
  container image to the GitHub Container Registry.
- [ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md):
  each image is built for every platform, checked, signed and attested before release workflows start.
- [ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md): a release publishes each Helm chart after
  its images.
- `.github/workflows/publish-image.yml` and `.github/workflows/publish-chart.yml`;
  [#751](https://github.com/NCodeGroup/project-template/issues/751)
