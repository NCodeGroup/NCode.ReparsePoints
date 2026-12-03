# 0074. Images publish from protected release lines and only where releases publish, and their check caches layers

- **Status:** Accepted
- **Date:** 2026-12-02
- **Amends:** 0071, 0073 and, where a project has it, 0135

## Context

[ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md) and
[ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)
publish a release's images and leave four gaps.

- [#716](https://github.com/NCodeGroup/project-template/issues/716): `publish-image.yml` refuses a commit that is off
  the default branch, and `Publish-Release.ps1` tags only merges into the default branch, so a release line such as
  `release/v1.2` publishes no patch images
  ([NCodeGroup/identity#992](https://github.com/NCodeGroup/identity/issues/992)).
- [#717](https://github.com/NCodeGroup/project-template/issues/717): `container-image.yml` runs a plain
  `docker buildx build` with no cache, so every pull request builds every layer again.
- [#718](https://github.com/NCodeGroup/project-template/issues/718): `container_dockerfile` renders
  `publish-image.yml`, which never runs under `release: none`, so the project carries a workflow that can't start.
- [#720](https://github.com/NCodeGroup/project-template/issues/720): a project that publishes an image on every merge
  learns only from ADR-0071 that it enrols in publication with `release: tag+release`; the update and the merge gate
  say nothing.

As ADR-0010 asks, this record decides the consumer-visible changes before they are built.

## Decision

`publish-image.yml` publishes a tag on the default branch or on a protected release line, `container-image.yml` reuses
layers through the GitHub Actions cache, and `publish-image.yml` renders only where a release publishes.

1. Release lines: a protected release line is any branch other than the default one that holds the tagged commit and
   whose active rules include `pull_request`, `non_fast_forward` and `deletion`. `check` reads the rules from
   `GET repos/<repo>/rules/branches/<branch>`, which answers for repository and organization rulesets alike. No answer
   names the lines, since a pattern would let an unprotected branch publish. A failed read refuses the run. A private
   repository on GitHub Free has no rulesets (ADR-0056), so it publishes only from its default branch. A project
   protects its lines with a ruleset of its own, such as one over `refs/heads/release/v*`;
   `tools/Set-RepositoryBaseline.ps1` manages only `Protect main`. The template's `publish.yml`, which a .NET library
   owns once rendered, takes the same lines, so a patch on a protected line publishes its packages too; a project
   updates its own copy by hand.
2. The manual path: `Publish-Release.ps1`, `tag-release.yml` and `/ship-plan` stay on the default branch. Once a
   patch's pull request merges into the line with its changelog section, a maintainer runs
   `git tag -s v1.2.4 <merge commit>` (`-a` in a private repository), `git push origin refs/tags/v1.2.4` and
   `gh release create v1.2.4 --verify-tag --title v1.2.4 --notes-file <section> --latest=false`. The published release
   starts `publish-image.yml`. An agent never tags.
3. The cache: `container-image.yml` builds with `docker/setup-buildx-action` v4.4.1
   (`f87e5991a6d7451dcb8d9637bfbc97413f497069`, docker-container driver) and `docker/build-push-action` v7.4.0
   (`c3c9e263c25d99ce0380d002d59b67737d91b0dc`), which hands the cache service's token to Buildx, as a `run:` step never
   gets it. It reads `type=gha,scope=<Dockerfile>@<platform>` always and writes it, with `mode=max,ignore-error=true`,
   only on `push`, which this workflow gets only for the default branch, so a pull request can't poison the cache. A
   project's own workflow follows the scope convention, such as
   `cache-from: type=gha,scope=src/api/Dockerfile@linux/amd64`. `publish-image.yml` reads no cache: a signed release
   builds every layer from the tagged commit. This amends ADR-0073 decision 3 for `container-image.yml` only.
4. Publication only where releases publish: `copier.yml` excludes `publish-image.yml` where `release_policy`, the
   Landing section's release line, which the update passes, is `none`. It still renders under `tag`, since a release a
   person publishes starts it. `SECURITY.md`'s "Verify an Image" follows it. An update of an existing project under
   `release: none` deletes `publish-image.yml`. Enrolment is two stages: the `Container image` check under
   `release: none`, then `release: tag+release` and an update. No new answer is added.
5. Warnings: `Get-ReleasePolicyNote`, which the update and the adoption print, already names the change to
   `tag+release`; it now fires for a project with `container_dockerfile` and `release: none`, and says the update then
   adds `publish-image.yml`. `.template/Test-MergeGate.ps1` warns, with `Write-Warning` and the exit code unchanged,
   whenever it read `AGENTS.md`.
6. A per-merge publisher moves to `release: tag+release` (ADR-0063, ADR-0071). It gives up an image per merge and a
   moving tag, and a merge that ships nothing gets no image (ADR-0032). It gains a version per shipped plan, release
   notes, a signed tag, `image.json`, provenance, an SBOM, signatures and `/run-epic`'s wait on the image (ADR-0072).

This record amends ADR-0071, whose `check` refused a commit off the default branch and whose workflow rendered under
every release line, and ADR-0073, whose decision 3 built `container-image.yml`'s images with a plain
`docker buildx build`.

## Options considered

- A branch-pattern answer, such as `release/v*`, naming the lines (rejected): a pattern would let an unprotected branch
  publish, and the rules are the protection.
- `Publish-Release.ps1` tagging release lines (rejected for now): it would take a second place that decides what ships,
  and a patch is rare enough for a person to tag.
- A cache in `publish-image.yml` (rejected): a signed release builds every layer from the tagged commit, so no earlier
  run can change its bytes.
- A registry cache (rejected): the check would need `packages: write`.
- An answer that renders only the check (rejected): the release line already says it.
- Rules-based release lines (chosen), the GitHub Actions cache (chosen) and the release line as the switch for
  `publish-image.yml` (chosen): each is the smallest change that keeps a protection the repository states itself.

## Consequences

- A release line needs its own ruleset before it publishes.
- A new scope or an evicted cache, at 10 GB per repository, builds every layer once.
- A patch on a line is tagged by a person.
- A project under `release: none` has no `publish-image.yml` until it enrols.

## References

- [ADR-0028](0028-github-releases-are-immutable-and-their-tags-signed.md),
  [ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md),
  [ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md),
  [ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md),
  [ADR-0071](0071-a-release-publishes-its-container-image-to-the-github-container-registry.md),
  [ADR-0072](0072-a-story-blocked-by-an-image-release-starts-once-the-registry-lists-its-digest.md) and
  [ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)
- `.github/workflows/publish-image.yml` and `.github/workflows/container-image.yml`
- [#716](https://github.com/NCodeGroup/project-template/issues/716),
  [#717](https://github.com/NCodeGroup/project-template/issues/717),
  [#718](https://github.com/NCodeGroup/project-template/issues/718) and
  [#720](https://github.com/NCodeGroup/project-template/issues/720)
