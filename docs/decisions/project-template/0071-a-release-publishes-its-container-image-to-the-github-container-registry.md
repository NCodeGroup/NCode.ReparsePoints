# 0071. A release publishes its container image to the GitHub container registry

- **Status:** Accepted (amended by 0073, 0074, 0076 and 0083)
- **Date:** 2026-12-01
- **Amends:** 0016, 0028

## Context

`container-image.yml` builds and scans the images of a project whose `container_dockerfile` answer names Dockerfiles
on every pull request and pushes nothing: its check is the merge gate of
[ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md). A project
can build several images from one repository, such as an API and a worker. A release
([ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md)) ships no image, so nothing, such
as `/run-epic` ([ADR-0070](0070-a-story-blocked-by-a-release-starts-once-the-release-is-published.md)), knows when a
version of an image can be pulled. The merge is the decision to release
([ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md)), so the images need
no second approval after it.

## Decision

Once `tag-release.yml` publishes a release, a project that builds container images starts a template-owned workflow,
`.github/workflows/publish-image.yml`, that builds the tagged commit's images, pushes them to the GitHub container
registry and records them all on the release.

1. Trigger: `Publish-Release.ps1` starts `publish-image.yml` through `workflow_dispatch` on the tag, with the tag as
   input, only when it published the release, beside the package publishers, and fails naming the trigger when the
   workflow has none. The workflow also runs on `release: published` and by hand. Before it builds, it refuses a tag
   that is not a version, a commit that is not on the default branch, a missing GitHub release and an immutable one,
   once for all the images. A commit a protected release line holds publishes too, and a patch on one is tagged by hand
   ([ADR-0074](0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md)).
2. Several images: `container_dockerfile` names one Dockerfile for each image and `container_image` one name for
   each, as comma-separated lists in the same order, as `nuget_publisher` lists workflows. An existing answer of one
   Dockerfile and one name is a list of one, so no project's answers change. Each image builds with the repository
   root as its context, as in `container-image.yml`; a Dockerfile's own `<Dockerfile>.dockerignore` narrows what its
   build reads, and an image that needs another context, build arguments or secrets makes both workflows
   project-owned. Copier refuses an empty entry, a Dockerfile or a name given twice, several Dockerfiles without one
   name each, and names that don't pair with the Dockerfiles; the workflow checks the same before it builds. Each image
   is built on its native runner for every platform the `container_platforms` answer names and published as one index of
   them
   ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).
3. Names: `ghcr.io/<owner>/<name>`, lowercased. A `container_image` entry is the part after the owner, such as `api`
   or `platform/api`, and never the owner, since `GITHUB_TOKEN` pushes only under it. The answer is blank only for
   one image, which then takes the repository's name. Copier and the workflow both check the registry's name grammar.
4. Tags: the version without `v` is each image's only tag, such as `1.2.3` or `1.2.3-rc.1`. There is no `latest`: a
   moving tag says nothing about what runs, and moving it is a second write that can fail apart from the push.
5. Immutability: the push job reads each image's tag through the registry API first, and only a 404 means the tag is
   absent. A tag the registry holds is never pushed again: a rerun takes its digest, attests it only when no
   attestation verifies and records it only when the release has no record. A different existing record fails the
   run and is never rewritten. A new tag gets each platform's image pushed by digest, then one index under the tag, and
   a held tag's index must hold exactly one image for each named platform
   ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).
6. Jobs, each with the fewest permissions: `check` holds `contents: read`, checks the tag, the commit and the release
   once, and names the images, sorted by name in ordinal order; `build` holds `contents: read`, builds the commit
   `check` checked, labels the image with its source, version and revision, scans it with the scan action, Grype
   version and thresholds of `container-image.yml` and uploads the saved image; `publish` holds only
   `packages: write`; `attest` holds `attestations`, `id-token` and `packages` write and `contents: read`; `record`
   holds only `contents: write`. `build`, `publish` and `attest` run once for each image, and a failure in one
   doesn't cancel the others; `publish` starts only once every image built and passed its scan, so a release pushes
   no image while another fails its scan. Each run of `publish` hands its digest on to `attest` and `record` as an
   artifact, since a job that runs once for each image keeps only one run's outputs. They are jobs of one workflow,
   not reusable workflows: no `workflow_run` is involved, and a rerun on the tag is the backfill, since the registry
   keeps the images. The jobs are now `check`, `build` (each image and platform, with the image's own check before its
   scan), `publish`, `attest`, `sign`, `record` and `dispatch`, each with the permissions ADR-0073 gives
   ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).
   No job runs in a protected environment. The jobs hold no secret beyond the run's own
   `GITHUB_TOKEN`, which a workflow on any branch can be given `packages: write` for, so an environment's branch and
   tag rule would guard nothing; the merge is the decision to release (ADR-0063); and `check` already refuses a tag
   that is not a version or not on the default branch. A .NET library's `publish.yml` runs in its `nuget` environment
   for another reason: only a run on a release tag may exchange its OIDC token for a nuget.org key through trusted
   publishing.
7. Provenance: `actions/attest-build-provenance` attests each image and pushes the attestation to the registry, then
   `gh attestation verify` checks it, only in a public repository. Sigstore's public log would publish a private
   repository's name, which is why [ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md) keeps private
   tags unsigned, and attestations in a private repository need GitHub Enterprise Cloud, which NCodeGroup doesn't have
   ([ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md)). `record` runs
   when every image's `attest` succeeded or `attest` was skipped. Provenance is attested on each platform's digest and
   on the index, with an SPDX SBOM attestation, and each digest is signed with cosign keyless under the identity
   ADR-0073 names
   ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).
8. Record: the release's asset `image.json` holds exactly
   `{"images":[{"image":"ghcr.io/<owner>/<name>","tag":"<version>","digest":"sha256:<64 hex digits>"}, ...]}`, one
   entry for each image in `check`'s order, compact, with no byte order mark and no final newline, and is written
   last, once, so a release that has it has every image pushed and, in a public repository, attested. A list is its
   only shape, one image included, so a reader handles one shape. Each entry also holds `platforms`, each platform's
   digest, with `digest` the index's; then `dispatch` starts the `container_release_workflows` answer's workflows
   ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).
9. Mutable releases and `SECURITY.md`: the release takes `image.json` after it is published, so the repository keeps
   its releases mutable where `publish-image.yml` exists, as it does for a project that attaches other assets. Its
   `SECURITY.md` drops "Releases are immutable" and gains "Verify an Image".
10. `release_policy` defaults to `tag+release` for a project with a `container_dockerfile` answer too, since the
    images are published from that release. The workflow renders only where the release line isn't none, so a
    project can take the check first
    ([ADR-0074](0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md)).
11. Private repositories: each package stays private, linked to the repository by the `org.opencontainers.image.source`
    label. A person pulls after logging in with a token that has the `read:packages` scope:
    `gh auth token | docker login ghcr.io --username <login> --password-stdin`. Another repository's workflow pulls once
    the package grants it access. A public repository's first image under each name is private until its owner changes
    the package's visibility once. Until then, each publication's `publish` job reads the package's visibility through
    GitHub's packages API and warns in the run and its summary that anonymous pulls fail; a read the API refuses is only
    a notice, and neither fails the run.
12. Stop the Line: the publication's run has the tagged commit, the newest merge commit, as its `head_sha`, so a failure
    stops the line ([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)) and holds the stories that
    depend on the release. One re-run finishes it, else the next version fixes it. The scan the release repeats adds no
    approval after the merge (ADR-0063): it repeats the gate's `Container image` scan and catches only a fix published
    between the merge and the release. The release also repeats each image's own check before its scan
    ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).

This record doesn't amend ADR-0064: its merge gate still requires the one `Container image` check, which
`container-image.yml` reports from a job that runs whatever the images' builds ended with and passes only once every
image built and passed its scan, so a ruleset requires the same check however many images a project builds, and the
release only repeats that scan. ADR-0073 later amends ADR-0064, so the one `Container image` check now also runs each
image's own check on every platform, still one check
([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)).
Nor does it amend a .NET library's record of publishing its packages from a release through trusted publishing, which
governs NuGet packages only; this workflow follows its pattern, a build job that holds no credential that writes and a
published release as the trigger, without changing it.

## Options considered

- Push from `container-image.yml` on each push to the default branch (rejected): the push has no version and makes an
  image per merge.
- One job that builds and pushes (rejected): it puts the build's code beside the registry credential.
- Move a `latest` tag (rejected): see decision 4.
- Overwrite a tag on a rerun (rejected): a version that names two images names none.
- Put the record in the release's notes (rejected): they are the changelog section.
- Keep the release a draft until the images are recorded (rejected, for the reasons ADR-0028 gives against draft
  releases).
- Follow-up workflows that are reusable workflows (rejected): no `workflow_run` is involved, and a rerun is the
  backfill.
- Several images as a YAML list of mappings in a new answer (rejected): the scripts that read `.copier-answers.yml`,
  such as the merge gate's, read one line for each answer, and an existing project's answers would move to it.
- A build context answer for each image (rejected): the repository root with a Dockerfile's own ignore file serves
  each image, and another context is a project-owned workflow, as it is for `container-image.yml`.
- A record of one image, as a single object, and one record per image (rejected): a reader would handle two shapes
  or a release would hold one asset per image; one list, written once, is complete or absent.
- A required check per image (rejected): the ruleset would change with each image; one `Container image` check that
  passes only once every image passes keeps it.
- Jobs of one workflow, each with the fewest permissions (chosen): the job that builds the code never holds a
  credential that writes, and one rerun on the tag repeats every job.
- The two answers as comma-separated lists, one record that lists every image, and one `Container image` check
  (chosen): no script that reads the answers changes, a reader handles one shape, and a ruleset requires the same check
  whatever the number of images.

## Consequences

- The repository keeps mutable releases, so the tag's signature and the record are the evidence, not the release's
  immutability.
- A public repository's package is made public once by its owner, for each image's name.
- A private repository's images get no attestation.
- A failed publication of any image stops the line and leaves the release without `image.json` until a rerun or the
  next version.
- One image whose build or scan fails holds back every image of the release, since `publish` waits for every build.

## References

- [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md),
  [ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md),
  [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md),
  [ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md),
  [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md),
  [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) and
  [ADR-0070](0070-a-story-blocked-by-a-release-starts-once-the-release-is-published.md)
- `.github/workflows/publish-image.yml`, `.github/workflows/container-image.yml` and `.template/Publish-Release.ps1`
- [#706](https://github.com/NCodeGroup/project-template/issues/706)
