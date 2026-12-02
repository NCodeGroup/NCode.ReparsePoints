# Assurance Case

This page states NCode.ReparsePoints's security requirements, the threats it considers, and why
the design and the way it is built meet them. [architecture.md](architecture.md) describes the components;
[README.md](../README.md) is the user-facing summary.

## Security Requirements

- **R1.** `CreateLink` creates only the link it is asked for, at the path it is given, and never deletes, overwrites or
  replaces what is there: `CreateJunction` refuses a path where a file or folder exists with
  `InvalidOperationException`, and `CreateHardLink` and `CreateSymbolicLink` leave the check to Windows, which refuses
  an existing name, so they throw `Win32Exception`.
- **R2.** The library acts with the caller's own rights and asks for no more: it enables no privilege, impersonates no
  one and passes no security descriptor, so a new link takes the default security of its folder. A symbolic link needs
  `SeCreateSymbolicLinkPrivilege`, which the caller must already hold: the library doesn't pass
  `SYMBOLIC_LINK_FLAG_ALLOW_UNPRIVILEGED_CREATE`, so Windows' Developer Mode doesn't lift that, and without the
  privilege Windows refuses and the library throws `Win32Exception`.
- **R3.** `GetLinkType` and `GetLink` only read, and never follow the link the path names: `GetLink` reads the path's
  attributes and opens the reparse point itself, with `FILE_FLAG_OPEN_REPARSE_POINT` and read access, and
  `GetLinkType` reads the path's directory entry with `FindFirstFile`. A reparse point that is neither a junction nor a
  symbolic link is `LinkType.Unknown` to `GetLinkType`, and `GetLink` throws `InvalidOperationException` for it.
- **R4.** Every call that makes or reads a link checks Windows' answer: when `CreateHardLink`, `CreateSymbolicLink`,
  `CreateFile` or `DeviceIoControl` fails, the library throws `Win32Exception` with Windows' error code, never a result
  that reports a link Windows didn't make. `GetLinkType` reports `LinkType.Unknown` for a path it can't read.
- **R5.** Native handles and memory are held in safe handles (`SafeFileHandle`, `SafeFindHandle` and
  `SafeLocalAllocHandle`) and released on every path, exceptions included. `CreateJunction` computes each length it
  writes into the reparse data with `checked` arithmetic, so a target too long for the format throws
  `OverflowException` instead of writing a truncated length.
- **R6.** The `NCode_cReparsePoints` DSC resource changes only the `Path` its configuration names: `Get-TargetResource`
  and `Test-TargetResource` only read, through `GetLink`, and `Set-TargetResource` deletes the file, the link or the
  empty folder at `Path`, never a folder's contents or a link's target, then creates the configured link there.
- **R7.** A package is built only from reviewed code and reaches nuget.org only through `publish.yml`: its `pack` job
  refuses a tag that isn't a version or names a commit `master` doesn't hold, and `master` takes changes only through a
  pull request approved after its last push, with every conversation resolved, CI's `build-and-test` check passing on
  a branch up to date with `master`, and no new CodeQL alert at warning level or above or security alert of any
  severity. The `Protect release tags` ruleset refuses moving or deleting a `v*` tag. The `publish` job runs in the
  `nuget` environment, which takes release tags only and waits for no approval. The job exchanges its OIDC token for a
  short-lived nuget.org key through trusted publishing, so no API key is stored, and once the packages are pushed,
  `release-provenance.yml` attaches signed build provenance and an SBOM to the release
  ([ADR-0135](decisions/project-template/0135-packages-are-published-from-a-github-release-through-trusted-publishing.md),
  [ADR-0139](decisions/project-template/0139-releases-carry-build-provenance.md)).
- **R8.** The jobs that build and test the code hold `contents: read` alone, and their checkouts keep no credentials
  (`persist-credentials: false`): CI's jobs and `publish.yml`'s `pack` job. Every action a workflow uses is pinned by
  its full commit SHA.

Users must not rely on what these requirements don't say:

- The library validates no path. It passes `path` and `target` to Windows as given: a relative path resolves against the
  process's current folder, `GetLinkType` looks a path up with `FindFirstFile`, which treats `*` and `?` in its last
  part as wildcards, and nothing checks where a target points. A caller that takes a path from someone less trusted
  checks and canonicalizes it first.
- Windows follows junctions and symbolic links in every folder above the last part of a path, and `CreateJunction`'s
  check that the path is free and its creation of the junction are separate calls. In a folder that someone less
  trusted can write, a path can lead somewhere else, or change between the check and the creation. Use the library
  only on paths whose folders the caller, and the accounts it trusts, alone can write.
- A link's `Target` says where the link points, not whether following it is safe.
- When Windows refuses a junction's reparse data, `CreateJunction` throws and leaves behind the empty folder it made.
- `Set-TargetResource` replaces whatever is at `Path`, a file included, so a configuration's `Path` must name a place
  meant for the link.
- As of 2026-11-29, v1.1.0, the first release `publish.yml` handled, is not on nuget.org and carries no provenance or
  SBOM: its publish stopped at the nuget.org login, which needs a trusted publishing policy
  ([#9](https://github.com/NCodeGroup/NCode.ReparsePoints/issues/9)). The
  approval each pull request needs is given by `ncode-review-approver[bot]` after a clean NCode Review
  ([ADR-0036](decisions/project-template/0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md)): with one
  maintainer, it is not a second person's review.

## Threat Model

The trust boundary is the caller's process. The library runs in it with the caller's rights; what crosses the boundary
inward is the paths the caller passes and the state of the file system, including links and reparse data other accounts
made. Windows' access checks are trusted: the library adds no access control of its own, and Windows checks every
operation against the caller's token. For the package, the boundary is the release: inside it are this repository's
sources, build and workflows, changed only through reviewed pull requests; what crosses it is the package `publish.yml`
pushes to nuget.org. Out of scope: a compromised Windows, an administrator acting against the machine, a compromised
GitHub or nuget.org account, and a maintainer with write access acting against the repository
([SECURITY.md](../SECURITY.md)).

| Threat | In scope | Countered by |
| --- | --- | --- |
| Creating a link deletes or overwrites a file or folder already at the path | Yes | R1, and R6 for the DSC resource, which replaces only what is at its `Path` |
| A caller gets a right it doesn't hold, such as making a symbolic link without `SeCreateSymbolicLinkPrivilege` | Yes | R2: Windows checks every call against the caller's token |
| Inspecting a path follows the link to its target, or changes it | Yes | R3 |
| A failed call is taken for a link made | Yes | R4 |
| A handle or a native buffer leaks, or a long target writes a truncated length into a junction | Yes | R5 |
| The DSC resource deletes a folder's contents or a link's target | Yes | R6 |
| A path from untrusted input reaches a file the caller didn't mean, through `..`, a wildcard or a relative path | No | The caller validates its paths, as Security Requirements says |
| Someone who can write a folder on the path swaps it for a link, or changes the path between `CreateJunction`'s check and its creation | No | The caller works only in folders that less-trusted accounts can't write, as Security Requirements says |
| A package on nuget.org is built from unreviewed code, or published under a moved tag | Yes | R7 |
| A pull request runs code with a token that can write, or an action changes under its tag | Yes | R8 |
| A maintainer merges a harmful change | No | Out of scope: the review, the ruleset and CodeQL reduce the chance, and [GOVERNANCE.md](../GOVERNANCE.md) says who merges |

## Secure Design Principles Applied

- **Economy of mechanism:** three operations, `GetLinkType`, `GetLink` and `CreateLink`, over eight kernel32
  functions declared in one class, `Win32/NativeMethods.cs`; the package has no dependency, no configuration and no
  state of its own.
- **Fail-safe defaults:** a path that is taken is refused, never replaced (R1); a failed call throws (R4); a reparse
  point of another kind is reported as `Unknown` or refused, never guessed (R3); a length that doesn't fit throws (R5).
- **Complete mediation:** `ReparsePointProvider` caches nothing between calls, so every operation goes to Windows, which
  checks the caller's access each time.
- **Least privilege:** the library holds only the caller's rights (R2); the jobs that run the code hold only
  `contents: read` (R8); and publishing uses the `publish` job's OIDC token, not a stored secret (R7).
- **Open design:** the sources, the build, the workflows, the tests and the decision records are public under
  `Apache-2.0`, nothing depends on a secret staying hidden, and [SECURITY.md](../SECURITY.md#verify-a-package) says how
  to verify a package against its provenance.

## Common Weaknesses Countered

- CWE-250 and CWE-269, execution with unnecessary privileges and improper privilege management: R2 and R8.
- CWE-59, link following, for the link a path names: R3. Not for the folders above it, as Security Requirements says.
- CWE-252 and CWE-391, unchecked return value and unchecked error condition: R4.
- CWE-404 and CWE-772, improper resource shutdown and missing release of a resource: R5.
- CWE-190 and CWE-197, integer overflow and numeric truncation: R5's `checked` lengths.
- CWE-494, download of code without an integrity check: R7's provenance and trusted publishing.
- CWE-829, inclusion of functionality from an untrusted control sphere: R8's actions pinned by full commit SHA.
- CWE-1395, dependency on a vulnerable third-party component: the package has no dependency, and Dependabot proposes
  updates to the build's packages and the workflows' actions.

## Evidence

- **Gate:** `./build/dod.ps1` builds in Release with warnings as errors
  ([ADR-0100](decisions/project-template/0100-warnings-are-errors-in-every-project.md)), runs the analyzers and the
  banned-API list in `build/BannedSymbols.txt`
  ([ADR-0102](decisions/project-template/0102-disallowed-apis-are-banned-at-build-time.md)), and runs the tests; CI runs
  the commands on every pull request.
- **Requirements under test:** the twelve tests in `tests/NCode.ReparsePoints.Tests` create a junction, a symbolic link
  to a folder and to a file, and a hard link, each in a new folder, and read each back with `GetLink` and
  `GetLinkType` (R3); and they check that each kind refuses a path where a file or a folder already exists (R1, R4).
  CI runs them on `windows-latest`, whose account holds `SeCreateSymbolicLinkPrivilege`, which the symbolic link tests
  need. No test covers R2, R5 or R6, and the project keeps no coverage gate (`coverage_gate: false` in
  `.copier-answers.yml`).
- **Static analysis:** with `.github/workflows/codeql.yml`, which runs CodeQL on every pull request, a fork's too, or
  else CodeQL's default setup configured and analyzing at least one language, the repository ruleset blocks a pull
  request that adds a CodeQL alert at warning level or above, or a security alert of any severity
  ([ADR-0005](decisions/project-template/0005-the-default-branch-accepts-changes-only-through-pull-requests.md),
  [ADR-0030](decisions/project-template/0030-the-code-scanning-rule-is-added-only-where-codeql-analyzes-a-language.md),
  [ADR-0044](decisions/project-template/0044-a-fork-pull-request-merges-without-a-bypass.md)).
- **Review:** every change reaches the default branch through a pull request with passing CI and every conversation
  resolved, and the ruleset refuses force pushes and deletion
  ([ADR-0005](decisions/project-template/0005-the-default-branch-accepts-changes-only-through-pull-requests.md),
  [ADR-0014](decisions/project-template/0014-every-pull-request-discussion-is-remediated-and-replied-to-before-it-merges.md)).
  NCode Review reviews each pull request and approves a clean one. As of 2026-11-29, the `Protect main` ruleset also
  requires one approval of the last push, which `ncode-review-approver[bot]` gives after a clean review
  ([ADR-0036](decisions/project-template/0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md)), and CI's
  `build-and-test` check to pass on a branch up to date with `master`.
- **Dependencies:** pinned, and moved by reviewed updates
  ([ADR-0008](decisions/project-template/0008-external-inputs-are-pinned-and-kept-current.md)) that wait three days for
  a new version ([ADR-0009](decisions/project-template/0009-new-dependency-versions-wait-a-cooldown.md)). Dependabot
  proposes the updates. Central package management keeps one version of each package
  ([ADR-0101](decisions/project-template/0101-central-package-management.md)).
- **Release integrity:** packages are deterministic and source-linked
  ([ADR-0130](decisions/project-template/0130-source-link-and-symbol-packages.md)).
  `publish.yml` builds them from a tagged commit the default branch or a protected release line holds
  ([ADR-0074](decisions/project-template/0074-images-publish-from-protected-release-lines-and-only-where-releases-publish-and-their-check-caches-layers.md))
  and pushes them through nuget.org trusted publishing with no stored key, from the `nuget` environment, which takes
  release tags only
  ([ADR-0135](decisions/project-template/0135-packages-are-published-from-a-github-release-through-trusted-publishing.md),
  [ADR-0137](decisions/project-template/0137-the-release-workflow-starts-package-publishing.md)), and once they are
  pushed, the release gets signed provenance and an SBOM ([ADR-0139](decisions/project-template/0139-releases-carry-build-provenance.md),
  [ADR-0151](decisions/project-template/0151-release-follow-ups-are-jobs-publish-calls.md)).
  [SECURITY.md](../SECURITY.md#verify-a-package) says how to verify a package.
- **Response:** [SECURITY.md](../SECURITY.md) defines private reporting, coordinated disclosure and credit.

## Security Reviews

Each security review is recorded here, newest first: its date, who did it, what it covered (the security requirements
and the trust boundary above) and what it found. The OpenSSF Best Practices gold level asks for one in the last five
years.

None yet. This page was written on 2026-11-29 from the code and the repository's settings as they were that day: it is
the project's own assessment, not an independent review.
