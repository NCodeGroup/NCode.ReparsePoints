# 0052. Each repository states its contribution policy, and the baseline enforces it

- **Status:** Accepted (amended by 0058, 0059, 0929, 0930 and 0931)
- **Date:** 2026-11-28
- **Amends:** 0039

## Context

Every NCodeGroup repository is public, and none says whether it takes outside contributions. A comment that only claimed
an issue arrived 49 seconds after the issue was filed, from an account that posts such claims on new issues across
unrelated repositories, and pull-request-sweeping agents search for `good first issue`:
[NCodeGroup/NCode.Disposables#95](https://github.com/NCodeGroup/NCode.Disposables/issues/95) arrived about 36 hours
after [NCodeGroup/NCode.Disposables#93](https://github.com/NCodeGroup/NCode.Disposables/issues/93) was labelled. Some
repositories are public only for transparency, such as this template; others are libraries that may want outside work
once their design settles. GitHub offers controls for each case, and several of them have no REST API
([NCodeGroup/project-template#562](https://github.com/NCodeGroup/project-template/issues/562) lists the decisions this
record settles).

Constraints found:

- The interaction limit, `PUT repos/{owner}/{repo}/interaction-limits`, is the only control that also stops comments
  on existing issues. It lasts six months at most, and an organization's own limit blocks a repository's.
- "Restrict issue creation to collaborators only" (GitHub, 2026-06-29), "Restrict pull requests to collaborators"
  (2026-02-13) and the open pull request limit with its exemptions (2026-10-28) are settings with no documented REST
  API.
- A workflow's `GITHUB_TOKEN` can't set another repository's interaction limit. The NCode Review Approver
  ([ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md)) holds only what an approval needs.
- A repository not made from the template, such as this one, NCodeGroup/.github or NCodeGroup/OctoPack, has no
  `.copier-answers.yml`.
- A version is only a hint of whether a design is still steered: this template stays below 1.0.0 by choice, and a
  version measures how stable an API is.
- [ADR-0039](0039-fork-pull-request-workflows-run-for-established-contributors.md) lets an established contributor's
  fork pull request workflows run without approval, which suits a repository that takes outside pull requests and no
  other.

## Decision

1. **Three answers.** The Copier question `contributions` takes:
   - `open`: outside issues and pull requests are welcome;
   - `curated`: issues and discussion are welcome, and code is by invitation while the design settles;
   - `maintainers`: only collaborators file issues or open pull requests. A public repository says it is public for
     transparency, and a private one says it is private: `README.md`, `CONTRIBUTING.md` and `docs/replies.md` follow
     the `private_repository` answer, which the template's `New-Project.ps1` takes from `-Visibility`,
     `.template/Update-Project.ps1` and the template's `Adopt-Project.ps1` read from GitHub
     ([#625](https://github.com/NCodeGroup/project-template/issues/625)).

   `maintainers` means "never", and `curated` means "not yet". When a `curated` repository's first release of 1.0.0 or
   later lands, `/ship-plan` notes that it may move to `open`, and never changes the answer itself.
2. **Defaults.** A library (`nuget_package`) defaults to `curated`, and every other project to `maintainers`. `open` is
   always chosen by a person, never a default. No default reads the version.
3. **Source of truth.** The `contributions` answer in `.copier-answers.yml` decides, as `package_icon` does. The
   baseline mirrors it into the organization's single-select custom property `contribution-policy`, which makes the
   policy visible and filterable in the organization's repository list. A repository with no answers file takes its
   policy from that property, which an owner sets by hand.
4. **No answer means closed.** A repository with neither an answer nor the property is enforced as `maintainers`, and
   the baseline says why. An update that adds the question to an existing project records the project's default and
   says which it took, or takes the answer from `-Data`. Nothing opens a repository silently
   ([#564](https://github.com/NCodeGroup/project-template/issues/564)).
5. **Enforcement where the answer isn't `open`.**

   | Control | `maintainers` | `curated` |
   |---|---|---|
   | Interaction limit `collaborators_only` for `six_months`, applied on every baseline run | yes | no: issues and comments are welcome |
   | "Issue permissions" with "Creation allowed by" set to "Collaborators only", printed as a step | yes | no |
   | "Pull request permissions" with "Creation allowed by" set to "Collaborators only", printed as a step | yes | yes |
   | Fork pull request workflow approval | `all_external_contributors` | `all_external_contributors` |

   The approval row amends ADR-0039's first decision for these repositories: neither takes outside pull requests, so no
   outside workflow runs without a maintainer.
6. **Caps where the answer is `open`.** The open pull request limit is two for a user without write access, with an
   exemption for an account at least 90 days old or with one merged pull request in the repository. It is a UI-only
   setting, so the baseline prints the step and the adoption checklist audits it. Fork workflow approval stays as
   ADR-0039 has it.
7. **Renewal of the interaction limits.** A scheduled workflow in NCodeGroup/.github renews `collaborators_only` on
   every repository whose policy is `maintainers`, monthly, so a limit never comes within five months of expiring. It
   authenticates as an organization-owned GitHub App with repository administration write and nothing else, installed
   with an owner's approval, whose private key is a secret of that workflow's environment. The baseline renews it on
   every run as well.
8. **Claim comments.** An `issue_comment` workflow answers a claim, opt-in for an `open` repository through a Copier
   question asked only when the answer is `open`, and off by default. A claim is a comment from an author whose
   association is `NONE`, `FIRST_TIMER` or `FIRST_TIME_CONTRIBUTOR`, of at most 200 characters, with no code block and
   no link, that matches a phrase the workflow lists, such as "can I work on this", "assign me" or "I want to try". It
   answers once with the standard reply ([#566](https://github.com/NCodeGroup/project-template/issues/566)), never
   assigns anyone and never replies twice to one author on one issue.
9. **Issues agents leave to people.** Where the answer is `open`, `good first issue` and `help wanted` route an issue
   to the community, and the agents skip an issue with either label unless the maintainer names it
   ([#563](https://github.com/NCodeGroup/project-template/issues/563)). Elsewhere neither label is used, and
   `CONTRIBUTING.md` promises `good first issue` tasks only where the answer is `open`.
10.  **Organization hardening.** The baseline's `-OrganizationPolicy` run reports each of these organization controls as
    on, off or not readable: two-factor authentication required; members' base permission read or none; only owners
    create public repositories, change a repository's visibility, delete or transfer repositories and invite outside
    collaborators; owner approval of GitHub App and OAuth app installs; the installed apps and the outside
    collaborators, listed for a quarterly review; Actions limited to GitHub-owned, verified or listed actions; actions
    pinned to a full-length commit SHA required; and the organization's blocked users. It changes none of them beyond
    what [ADR-0039](0039-fork-pull-request-workflows-run-for-established-contributors.md)'s second decision already
    sets. The visibility gate is a report: the run lists every public repository without a contribution policy, a
    `SECURITY.md` or the baseline.
11. **Left out.** No contributor license agreement, and no heuristic hiding or closing of outside comments.

## Options considered

- **Answers:** two, `open` and `maintainers` (rejected): a library whose design is still steered, such as
  NCodeGroup/coordination, would be either opened before it is ready or marked "never". Three answers (chosen).
-  **The third answer enforced like `maintainers`**, as
  [#562](https://github.com/NCodeGroup/project-template/issues/562) first suggested (rejected): the interaction limit
  also stops issues and comments, so a repository that says issues are welcome would refuse them. `curated` restricts
  pull requests alone.
-  **Defaults:** `open` for a library, as the first design proposed (rejected): it opens a repository nobody chose to
  open, which [#564](https://github.com/NCodeGroup/project-template/issues/564) rules out; `curated` below 1.0.0 and
  `open` from 1.0.0 (rejected): a version doesn't measure whether a design is steered. `curated` for a library and
  `maintainers` otherwise (chosen).
- **Source of truth:** the custom property alone (rejected): it isn't in the repository, so a pull request can't review
  it and the template can't render from it; the answer alone (rejected): a repository with no answers file has
  nowhere to state a policy, and the organization's list can't filter by it. The answer, mirrored into the property
  (chosen).
- **Renewal:** a person's token (rejected): it expires, acts as that person and holds more than the job needs; the
  baseline run alone (rejected): it holds only while someone runs it within six months; widening the NCode Review
  Approver (rejected): an approval app with administration is more than ADR-0036 grants. An app of its own (chosen).
- **Claim comments:** off everywhere (rejected): an `open` repository does get claims; on by default (rejected): most
  repositories rarely get one, and an unasked-for workflow is noise. Opt-in for `open` (chosen).
- **Organization hardening:** changing each control that has an API (rejected): an organization-wide change can lock
  members out or stop every repository's workflows, so an owner makes it in the organization's settings. A report
  (chosen). A visibility check that refuses (rejected): GitHub has no hook that can refuse a visibility change.
- **A contributor license agreement** (rejected): the template's licenses need none, and a `maintainers` or `curated`
  repository takes no outside pull requests. **Heuristic hiding or closing of comments** (rejected): the interaction
  limit stops them at the source on a `maintainers` repository, and on the others a person moderates.

## Consequences

- Every project made from the template states its policy in `CONTRIBUTING.md` and `README.md`, and the baseline
  enforces it.
- A library starts `curated`, and opening it is a person's choice.
- A `maintainers` repository refuses comments, issues and pull requests from anyone without write access, and stays
  readable to everyone.
- The organization's owner installs one GitHub App for the renewal.
- `/run-issues` and the other agents skip an issue labelled for the community, so the issues offered to outside
  contributors aren't taken from under them.
- Whether an `open` repository requires `Signed-off-by` is decided in a record of its own
  ([#568](https://github.com/NCodeGroup/project-template/issues/568)).

## References

- [ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md): A required approval is met by NCode Review's approver app
- [ADR-0039](0039-fork-pull-request-workflows-run-for-established-contributors.md): Fork pull request workflows run for established contributors
- [NCodeGroup/project-template#562](https://github.com/NCodeGroup/project-template/issues/562),
  [#563](https://github.com/NCodeGroup/project-template/issues/563),
  [#564](https://github.com/NCodeGroup/project-template/issues/564),
  [#566](https://github.com/NCodeGroup/project-template/issues/566),
  [#568](https://github.com/NCodeGroup/project-template/issues/568)
