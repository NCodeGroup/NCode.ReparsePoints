# 0072. A story blocked by an image release starts once the registry lists its digest

- **Status:** Accepted
- **Date:** 2026-12-01
- **Amends:** 0070

## Context

[ADR-0070](0070-a-story-blocked-by-a-release-starts-once-the-release-is-published.md)'s decision 2 counts an image
through the run that pushes it: where no record names the image a release pushed, that run is all a session can read.
[ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md) publishes each of a
release's images and records every image with its digest in the release's `image.json`, so `/run-epic` can wait on
what a dependent pulls from: the registry's listing, not the run that wrote to it. A release can push several images,
and a dependent may pull any of them.

## Decision

Where a blocker's repository publishes its images through the template's workflow, its release is published for the
stories it blocks only once the registry lists every recorded digest under the release's version.

1. Where the blocker's repository has `.github/workflows/publish-image.yml` at the release's tag, the release is
   published only once, beyond ADR-0070's tag and runs, its `image.json` is valid and the registry lists each recorded
   digest under the version. Such a release without `image.json` stays unpublished, since its publication failed or
   hasn't finished, until a run of `publish-image.yml` on its tag records the images. A release from before the
   workflow has no `publish-image.yml` at its tag, so decision 4 applies to it.
2. The record's shape is checked before any request is built from it: `images` is a list of at least one entry, with
   no image twice, and in each entry `image` is under `ghcr.io/<owner in lowercase>/` and in the registry's name
   grammar, `tag` is the version, and `digest` is `sha256:` and 64 lowercase hex digits.
3. For each entry, the session reads the registry anonymously first, sending it no credential, else GitHub's REST
   packages API with its `gh` token, which needs `read:packages`. One entry that neither read finds leaves the release
   unpublished for the pass, and the report names each such image and digest, the calls and the scope. Another digest
   under the tag never falls back to the other read.
4. Without `publish-image.yml` at the tag, ADR-0070's decision 2 stands: the images count through their run.
5. The unblocked story's `Take` step raises image references to the version.

## Options considered

- The run alone (rejected): the registry is what a dependent pulls from, and a run can pass before the listing shows
  the digest.
- A registry credential in each session (rejected): a secret to hand out to every session.
- The packages API alone (rejected): most `gh` tokens lack `read:packages`, which a public package doesn't need.
- Waiting only on the images a story uses (rejected): no record says which images a story pulls, and every image of
  one release takes the same version.
- Anonymous first, then the API, for every recorded image (chosen): no credential leaves the session for a public
  package, and a private one is read with a scope the session's `gh` token can be given.

## Consequences

- A session reaches `ghcr.io` for a public package and needs `read:packages` for a private one.
- A malformed record or one with an image the registry doesn't list holds the dependent and is named in the report.

## References

- [ADR-0070](0070-a-story-blocked-by-a-release-starts-once-the-release-is-published.md),
  [ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md) and
  [#705](https://github.com/NCodeGroup/project-template/issues/705)
