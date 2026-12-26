# 0929. The baseline sets who may create issues and pull requests

- **Status:** Accepted
- **Date:** 2026-12-23
- **Amends:** 0052

## Context

ADR-0052 has three settings of a contribution policy done by hand, since no API read or set them: who may create
issues, who may create pull requests, and the limit on open pull requests in an `open` repository.
`tools/Set-RepositoryBaseline.ps1` printed a step for each on every run, and nothing could tell whether a person had
taken it.

GitHub's API now reads and sets all three. The repository's REST object holds `pull_request_creation_policy`, and an
update takes it. GraphQL's `repository` holds `issueCreationPolicy`, which `updateRepository` sets; REST doesn't offer
it. `repos/<owner>/<name>/interaction-limits/pulls/creation-cap` reads and sets the limit, with `enabled`,
`max_open_pull_requests` and `include_drafts`. GitHub's documentation describes the rules that exempt an account by its
age or its merged pull requests only as settings in the browser. All were read on 2026-12-23, and no write was tried.

## Decision

1. **The baseline sets all three,** each read first and written only where it differs.

   | Policy | Issue creation | Pull request creation | Open pull request limit |
   |---|---|---|---|
   | `maintainers` | collaborators only | collaborators only | left as it is |
   | `curated` | everyone | collaborators only | left as it is |
   | `open` | everyone | everyone | two, drafts included |

2. **"Everyone" needs a stated policy.** It is set only where the policy comes from the repository's answer or
   property. A repository without a policy is enforced as `maintainers`, and one whose policy can't be read keeps what
   it has.
3. **A stricter limit stays.** A limit that is on, counts drafts and allows two or fewer is left as it is. The baseline
   neither reads nor changes the list of users exempt from it.
4. **No line asks a person.** Each setting is reported as set, already set or would be set, or as not available with
   GitHub's reason, and the run goes on. Issue creation is not needed where the repository's issues are off.
5. **This amends ADR-0052.** In decision 5's table, the two "Creation allowed by" rows are set through GitHub's API
   instead of printed as a step, and below it: where the policy welcomes issues or pull requests, the baseline sets that
   creation policy back to everyone. Decision 6's first two sentences become: "The baseline limits a user without
   write access to two open pull requests, drafts included. GitHub's API has no rule that exempts an account by its age
   or its merged pull requests, so the baseline sets none. A maintainer may exempt a person through the bypass list, or
   turn such a rule on in the settings."

## Options considered

- Keep printing the steps. Rejected: each repository needs a person, and no run can check what they did.
- Set all three and still print a step for the exemption. Rejected: a manual step for each `open` repository that no run
  can check.
- Fill the bypass list with established contributors. Rejected: a job would have to compute and sync up to 100 names,
  for a rare case.
- Set all three and drop the exemption (chosen).

## Consequences

- A repository that moves to `curated` or `open` gets issue and pull request creation back on the next run.
- An established contributor to an `open` repository meets the limit too, until a maintainer exempts them.
- GitHub's documentation doesn't say whether writing the limit resets exemption rules set in the browser, so the
  baseline writes it only where it differs, and the first write is tried on one repository.
- A token that can't use GraphQL gets issue creation reported as not available, and everything else set.

## References

- `tools/Set-RepositoryBaseline.ps1` and `tools/Get-AdoptionChecklist.ps1` in the project template's repository
- [Update a repository](https://docs.github.com/en/rest/repos/repos#update-a-repository) and
  [interaction limits](https://docs.github.com/en/rest/interactions), GitHub's REST API, read 2026-12-23
- [ADR-0052](0052-each-repository-states-its-contribution-policy-and-the-baseline-enforces-it.md): Each repository states
  its contribution policy, and the baseline enforces it
- [NCodeGroup/project-template#1578](https://github.com/NCodeGroup/project-template/issues/1578)
