# 0135. Packages are published from a GitHub release through trusted publishing

- **Status:** Accepted (amended by 0040, 0074, 0137, 0138 and 0139)
- **Date:** 2026-10-31

## Context

A library's packages reach nuget.org from somewhere, and that path decides three things: which commit a published
version was built from, who or what can publish, and what an attacker gains by compromising the build.

- A version on nuget.org is permanent. It can be unlisted, never replaced, so a package published from the wrong commit
  or with the wrong version stays there.
- The usual credential is a long-lived API key in a repository secret. It lives for months, any workflow step that can
  read secrets can leak it, it must be rotated by hand, and when it expires the next release fails.
- Building a .NET project runs code the repository does not own: MSBuild tasks, analyzers and source generators from
  packages, and the test suite's dependencies. A job that builds and also holds a publishing credential hands that
  credential to every one of them.
- The project's releases already have one deliberate step: with `release: tag+release` in `AGENTS.md`'s Landing
  section, the merge of a release's pull request tags its commit and publishes its GitHub release
  ([ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md)), and the default branch is
  always deployable
  ([ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md)), so the merge is
  the decision to release.

nuget.org trusted publishing lets a GitHub Actions job exchange its OIDC token for an API key that is valid for about
an hour and is scoped by a policy to one repository and workflow file.

## Decision

A published GitHub release publishes the packages, through `.github/workflows/publish.yml` and nuget.org trusted
publishing, with no long-lived API key.

1. The trigger is a published release, or the Tag and publish release workflow's `workflow_dispatch` run on the tag
   ([ADR-0137](0137-the-release-workflow-starts-package-publishing.md)), never a push or a merge, so publishing follows
   the same deliberate act that publishes the release notes.
2. The version is the release tag. The tag must be a version, `v1.2.3` or `v1.2.3-rc.1`, and the leading `v` is
   dropped: `v1.2.3` packs `1.2.3`. With `version.json`, the packages take its version, which must be the tag's
   ([ADR-0138](0138-package-versions-come-from-version-json-through-nerdbank-gitversioning.md)), so the package, the
   tag, the release and the changelog section all name one version.
3. Two jobs. `pack` checks out the tagged commit with read-only permissions and no credential, runs the tests and
   `dotnet pack` in Release with `-p:PublicRelease=true` and `-p:Version=<version>`, and uploads the `.nupkg` and
   `.snupkg` files. `publish` runs no build code: in the `nuget` environment, with only
   `id-token: write`, it downloads the packages, exchanges the job's OIDC token for a short-lived key with
   `NuGet/login`, and runs `dotnet nuget push --skip-duplicate`, which also pushes each symbol package beside its
   package.
4. One publication at a time. A second run waits for the first instead of racing it to nuget.org.
5. No approval after the merge. The `nuget` environment's deployment rule takes the tag pattern `v*` alone, so a run
   from a branch can't publish, and it has no required reviewers. The `pack` job's check that the tag names a commit
   the default branch or a protected release line holds
   ([ADR-0074](0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md)),
   and the "Protect release tags" ruleset, which refuses moving or deleting a `v*` tag, keep unreviewed code from
   publishing.

The maintainer sets up once:

- on nuget.org, a trusted publishing policy for the repository and the workflow file `publish.yml`, owned by the
  account that owns the package IDs;
- in the repository, the `nuget` environment, with Deployment branches and tags set to the tag pattern `v*` alone and
  no required reviewers, and the repository variable `NUGET_USER` naming that nuget.org account;
- in `AGENTS.md`'s Landing section, `release: tag+release`, so the merge of a release's pull request publishes the
  release that triggers the workflow.

## Options considered

- A long-lived API key in a secret. Rejected: it outlives every job that uses it, leaks with any step that can read
  secrets, and expires on its own schedule.
- One job that builds and pushes. Rejected: build-time code from any package would run beside the publishing
  credential.
- Publishing on every merge to the default branch, with a computed version. Rejected: nuget.org versions are permanent,
  and a version per merge buries the ones consumers need.
- A version in a file such as `Directory.Build.props`. Rejected: a second source of truth that drifts from the tag.
  ADR-0138 later chose `version.json`, which the release checks against the tag, so it can't drift.
- Required reviewers on the `nuget` environment, so a person approves each publication. Rejected: it reviews a change
  after the merge, where it can no longer stop it
  ([ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md)).
- Allowing the default branch too, so a run from it re-publishes a tag with the branch's workflow files. Rejected: a run
  from a branch publishes with files no release tag holds.
- Publishing from a release through trusted publishing (chosen).

## Consequences

- No secret holds a nuget.org key, and nothing needs rotating; a leaked short-lived key expires within the hour.
- A merge that releases publishes its packages with no one's action, and a publication that fails stops the line
  ([ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md)).
- A tag that is not a version fails the `pack` job, and nothing is published.
- `pack` fails when a package doesn't carry the tag's version, as when `version.json` holds another version or a
  project sets its own `Version`, and `publish` fails when every package is already on nuget.org at that version, so a
  release that would publish nothing never looks like a success. A run that failed part way is run again on its tag,
  with Re-run failed jobs or a new run on the tag: `--skip-duplicate` skips the packages already pushed, and the job
  summary says how many it pushed. A failure the tag's own files cause is fixed by the next version, since no run can
  change what a tag holds. A published version cannot be replaced; a bad release is fixed by the next version.
- `publish.yml` is project-owned: template updates never change it, and Dependabot moves its action pins. A project
  that publishes from a workflow of its own deletes it and records that in its own decision record.
- On GitLab the template generates no publishing pipeline; a project there publishes from a pipeline of its own and
  records how in its own decision record.

## References

- `.github/workflows/publish.yml`, `AGENTS.md` Landing section, `build/ProjectTemplate.props`
- [nuget.org trusted publishing](https://learn.microsoft.com/nuget/nuget-org/trusted-publishing)
- [GitHub Actions OIDC](https://docs.github.com/actions/security-for-github-actions/security-hardening-your-deployments/about-security-hardening-with-openid-connect)
- [GitHub Actions deployment environments](https://docs.github.com/actions/deployment/targeting-different-environments/using-environments-for-deployment)
- [ADR-0006](0006-a-person-merges-every-pull-request.md): a person merges every pull request.
- [ADR-0063](0063-the-default-branch-is-always-deployable-and-the-merge-gate-is-the-only-gate.md): the default branch
  is always deployable.
- [ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md): a failed run on a merge commit stops the line.
- [ADR-0130](0130-source-link-and-symbol-packages.md): packages are source-linked and ship symbol packages.
