# 0085. An attestation writes no artifact storage record

- **Status:** Accepted
- **Date:** 2026-12-02
- **Amends:** 0073, 0076

## Context

`publish-image.yml` and `publish-chart.yml` attest each image and chart in a public repository with
`actions/attest-build-provenance` v4.2.2 and `actions/attest` v4.2.1, and push each attestation to the registry
([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md),
[ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md)). With `push-to-registry` on, both actions also
write an artifact metadata storage record, which lists the artifact on the organization's Linked Artifacts page: their
`create-storage-record` input is `true` by default, and the record needs `artifact-metadata: write`, which no job holds.
Each attest step passes and its attestation verifies, but it annotates its run with two warnings (NCodeGroup/identity's
v0.2.0 publication, runs 47019754117 and 47020731404, read 2026-12-02;
[#765](https://github.com/NCodeGroup/project-template/issues/765)):

- `Please check that the "artifact-metadata:write" permission has been included`
- `Failed to create storage record: Error: Failed to persist storage record: no artifacts found`

## Decision

1. Each attest step that pushes its attestation to the registry passes `create-storage-record: false`: the four in
   `publish-image.yml`'s `attest` and `sign` jobs and the one in `publish-chart.yml`'s `sign` job.
2. No job gets `artifact-metadata: write`. The attest and sign jobs keep `attestations`, `id-token` and `packages`
   write with `contents: read`, as ADR-0073's and ADR-0076's least-privilege job split gives them.
3. The attestations, their push to the registry and every verify step stay as they are.

## Options considered

- Grant `artifact-metadata: write` to the attest and sign jobs. Rejected: it adds a fourth write to jobs that hold
  three, for a record nothing in the template reads, and every job-level write is one more that
  [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md)'s Token-Permissions row must list.
- Keep the default. Rejected: every publication run carries two warnings for each attest step, which hide real ones.
- Turn the storage record off (chosen).

## Consequences

- A publication run's attest steps annotate nothing.
- The organization's Linked Artifacts page shows no storage record for a release's images and charts. The
  attestations, which `SECURITY.md`'s verify commands read, are unchanged.
- A project that wants the records lists the workflow in its `project_owned_files` answer, grants
  `artifact-metadata: write` and drops the input.

## References

- [ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md),
  [ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md) and
  [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md)
- `actions/attest`'s README, "Artifact Metadata Storage Records", and its `action.yml`, read 2026-12-02
- [REST API endpoints for artifact metadata](https://docs.github.com/en/rest/orgs/artifact-metadata), read 2026-12-02
- [#765](https://github.com/NCodeGroup/project-template/issues/765)
