# 0053. An open repository asks outside contributors to sign off their commits

- **Status:** Accepted
- **Date:** 2026-11-28
- **Amends:** 0023

## Context

[ADR-0023](0023-a-project-ships-the-documents-the-best-practices-silver-level-asks-for.md) rejected a `Signed-off-by`
line on every commit, which is how most projects meet the OpenSSF Best Practices silver criterion `dco`, a SHOULD: the
line adds friction for every contributor, and [ADR-0018](0018-agent-attribution-is-avoided-not-enforced.md) keeps
authorship in the commit's author.
[ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md)
has each repository answer `contributions`, and only an `open` repository takes pull requests from people without
write access: `curated` and `maintainers` restrict pull requests to collaborators
([NCodeGroup/project-template#568](https://github.com/NCodeGroup/project-template/issues/568)).

Constraints found:

- A sign-off certifies the [Developer Certificate of Origin 1.1](https://developercertificate.org): that the person
  signing has the right to submit the change under the project's license. Apache-2.0's section 5 and GitHub's terms of
  service already license what a contributor submits under the project's license; neither has the contributor state
  where the change came from.
- Outside pull requests now often come from coding agents. The Linux kernel's
  [guidelines for tool-generated content](https://docs.kernel.org/process/generated-content.html) let a tool help but
  not sign off: the person in the `Signed-off-by` chain answers for the change.
- Projects that moved from a contributor license agreement to the DCO, such as
  [Spring in January 2025](https://spring.io/blog/2025/01/06/hello-dco-goodbye-cla-simplifying-contributions-to-spring)
  and [OpenStack in May 2025](https://governance.openstack.org/tc/resolutions/20250520-replace-the-cla-with-dco-for-all-contributions.html),
  did so because it is the lighter mechanism for a new contributor.
- A pull request merges with a merge commit or by rebasing, never by squashing
  ([ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md)), so each commit's message, and its
  sign-off, reaches the default branch as written.
- GitHub's repository setting `web_commit_signoff_required`, readable and writable through the REST API, adds the
  sign-off to a commit made in the web editor.

## Decision

1. **An `open` repository asks outside contributors to sign off their commits.** An outside contributor is a pull
   request's author without write access to the repository: their association with it, as the pull request reports
   it, is not `OWNER`, `MEMBER` or `COLLABORATOR`, and a read of their permission on the repository, made when the
   check runs, finds neither `write`, `maintain` nor `admin`. The association alone isn't enough: the pull request
   reports an organization member whose membership is private, and who isn't a direct collaborator, as
   `CONTRIBUTOR`. In a repository whose `contributions` answer is `open`, every commit in an outside contributor's
   pull request, a merge commit included, carries a `Signed-off-by:` line that names the commit's author: the
   contributor made the merge, and it can carry a change of their own, such as a conflict resolution. A `curated`
   or `maintainers` repository asks for none: it takes no pull request from anyone without write access, so
   ADR-0023's reasoning holds there unchanged.
2. **Collaborators need no sign-off.** The commits of an owner, a member or a collaborator, and those an agent makes for
   one, need no line: the organization's owners give that association, and `GOVERNANCE.md` records that each
   collaborator submits only work they have the right to submit. No hook adds the line and no agent writes it for
   anyone, because a sign-off is a person's own statement, not attribution. A commit made in the web editor carries
   the line GitHub adds, whoever makes it; the check doesn't read a collaborator's commits, so the line changes nothing
   there.
3. **A workflow checks it.** The template renders a `pull_request` workflow only where the answer is `open`. With a
   read-only token, it reads the author's permission where the association doesn't make them a collaborator, then
   the pull request's commits, skips a pull request whose author isn't an outside contributor, and fails naming each
   commit without a matching line and the command that adds one, `git rebase --signoff <base>`. Each read gets a
   timeout, and one that times out, fails to connect, is throttled or meets a server error is tried again a few
   times, after growing delays, before it fails the check. The repository baseline requires its check and turns on
   `web_commit_signoff_required`. No third-party DCO app is installed.
4. **The documents say so.** Once the story that builds this lands, an `open` repository's `CONTRIBUTING.md` says:
   "Sign off each commit with `git commit -s`, which certifies the
   [Developer Certificate of Origin](https://developercertificate.org). A coding agent can help you write a change, but
   only you can sign it off." `docs/best-practices-criteria.md` and `docs/best-practices-badge.md`
   then report `dco` as met for an `open` repository, by the sign-off for outside contributors and `GOVERNANCE.md` for
   collaborators, and unmet by choice elsewhere, as ADR-0023 has it.

## Options considered

- **Keep ADR-0023 everywhere** (rejected): an `open` repository takes changes from people the organization doesn't know,
  increasingly written by agents, and nothing has the person who submits one state that they may.
- **A sign-off on every commit in every repository** (rejected): it brings back ADR-0023's friction for collaborators,
  whose right to submit the organization already vouches for, and an agent that commits for a person would have to
  sign off in that person's name.
- **A contributor license agreement** (rejected): it needs an agreement, a signing service and records to keep, and
  grants the organization more rights than the project's license, which is the friction the projects above left.
- **The DCO GitHub App** (rejected): a third-party app with access to the repository, where a workflow with a read-only
  token does the same check.
- **Skip every merge commit** (rejected): in an outside contributor's pull request the contributor made the merge,
  and it can carry a change of their own with no sign-off.
- **Skip a merge commit that adds no change of its own** (rejected): telling a clean merge from one that changes
  something needs the pull request's history and a merge of its parents in the job, where signing off the merge,
  or a rebase that drops it, costs the contributor one command.
- **A sign-off from outside contributors in `open` repositories, checked by a workflow** (chosen).

## Consequences

- An outside contributor to an `open` repository adds `-s` to each commit, or rebases with `--signoff` when the check
  fails; a web edit gets the line from GitHub.
- A merge into an outside contributor's branch needs a sign-off too: `git merge --signoff` adds one, and
  `git rebase --signoff <base>` replaces the merge with the contributor's own commits, signed off.
- A maintainer whose organization membership is private passes by their access, not by the association the pull
  request reports.
- No repository asks anything new until one answers `open`: a library starts `curated` (ADR-0052).
- An `open` repository can claim `dco` toward the silver level; the others still can't.
- The workflow, the baseline setting, the `CONTRIBUTING.md` and `GOVERNANCE.md` text and the criteria pages are built
  in [NCodeGroup/project-template#587](https://github.com/NCodeGroup/project-template/issues/587), and the
  organization's default pull request template mentions the sign-off for an `open` repository
  ([NCodeGroup/.github#14](https://github.com/NCodeGroup/.github/issues/14)).

## References

- [ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md): Pull requests merge with a merge commit or by rebasing
- [ADR-0018](0018-agent-attribution-is-avoided-not-enforced.md): Agent attribution is avoided, not enforced
- [ADR-0023](0023-a-project-ships-the-documents-the-best-practices-silver-level-asks-for.md): A project ships the documents the OpenSSF Best Practices silver level asks for
- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states its contribution policy, and the baseline enforces it
- [Developer Certificate of Origin 1.1](https://developercertificate.org)
- [OpenSSF Best Practices criteria](https://www.bestpractices.dev/en/criteria)
- [Kernel guidelines for tool-generated content](https://docs.kernel.org/process/generated-content.html)
- [NCodeGroup/project-template#568](https://github.com/NCodeGroup/project-template/issues/568),
  [#587](https://github.com/NCodeGroup/project-template/issues/587)
