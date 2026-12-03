# 0086. A Token-Permissions alert for a write the Scorecard record lists is dismissed

- **Status:** Accepted
- **Date:** 2026-12-02
- **Amends:** 0020, 0035

## Context

Scorecard's Token-Permissions check only warns on a job-level write such as `packages: write`, `contents: write` or
`actions: write`, and scores below 10 for a top-level write or a workflow that declares no top-level permissions. While
it scores below 10, `scorecard.yml` keeps a code scanning alert open for each of its warnings, each job-level write
included: NCodeGroup/identity's own `backport.yml` grants a top-level `contents: write` (alert #35), so its check scores
0, and NCodeGroup/Buffers' alerts #9 to #11 closed as fixed once its `copilot-setup-steps.yml` declared its top-level
permissions (read 2026-12-02). The Token-Permissions row of
[ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md) listed the job-level writes the template's workflows
grant, but named neither `publish-image.yml` nor `publish-chart.yml`, and had drifted from the others: `merge-gate.yml`
and `claim-replies.yml` grant `issues: write`, `raise-baseline.yml` grants `contents: write` and `issues: write`, and
`publish.yml`'s provenance and baseline jobs grant what the workflows they call need. In NCodeGroup/identity, on
template v0.162.0, alerts #51 to #58 stayed open for `publish-image.yml`'s and `publish-chart.yml`'s writes, and #32 to
#34 for `code-review-auto-merge.yml`'s and `tag-release.yml`'s, which the row lists (read 2026-12-02). Each job needs
its write: it pushes an image, attests it, uploads a release record or starts a workflow.
`tools/Dismiss-ScorecardAlerts.ps1` dismissed only the three checks one person can't clear
([ADR-0035](0035-a-sole-maintainer-dismisses-the-scorecard-alerts-one-person-cannot-clear.md)), so a project had no
standard way to close an alert for a write the template needs
([#767](https://github.com/NCodeGroup/project-template/issues/767)).

## Decision

1. ADR-0020's Token-Permissions row lists every job-level write each of the template's workflows grants, with its
   reason, as `<permissions> in <workflow>`. `tests/Test-ScorecardAlerts.ps1` in the project template fails when a
   template workflow grants a job-level write the row doesn't list.
2. `tools/Dismiss-ScorecardAlerts.ps1` dismisses as won't fix each open Token-Permissions alert whose workflow, the
   alert's location, and permission, the `jobLevel '<permission>'` of its message, the row lists, whatever the number
   of people with write access. Its comment is:

   ```text
   The template's <workflow> grants <permission>: write only to the jobs that need it, as ADR-0020's Token-Permissions row lists with the reason, and its top-level token is read-only or empty (project-template ADR-0020 and ADR-0086).
   ```

   It holds the row's writes as a table, which the same test keeps equal to the workflows.
3. Every other Token-Permissions alert stays open: a top-level write, a write in a workflow of the project's own, or a
   permission the row doesn't list for that workflow is the project's to narrow.
4. `/best-practices` names the helper for such an alert, as it does for ADR-0035's checks.

## Options considered

- Narrow the workflows' writes. Rejected: each job already holds only the write it uses
  ([ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md),
  [ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md)).
- Dismiss them by hand. Rejected: each project words the reason differently, as ADR-0035 found.
- Dismiss every Token-Permissions alert. Rejected: it would hide a write a project's own workflow adds.
- Dismiss the alerts of the writes the row lists, with one standard comment, in ADR-0035's helper (chosen).

## Consequences

- A project's Token-Permissions alerts for the template's writes close once the helper runs; the score doesn't change.
- Narrowing the grant that keeps the check below 10, such as a top-level write in a workflow of the project's own,
  brings it back to 10 and closes the open alerts of the template's writes as fixed: the helper is for while that grant
  stays.
- A new job-level write in a template workflow fails the template's tests until the row and the helper's table list
  it.
- A new alert for a listed write needs the helper again.
- Row 2.4 of `tools/Get-AdoptionChecklist.ps1` reports such an alert as not done until it is dismissed, in a repository
  with two writers too.

## References

- [ADR-0020](0020-github-projects-are-scored-by-openssf-scorecard.md),
  [ADR-0035](0035-a-sole-maintainer-dismisses-the-scorecard-alerts-one-person-cannot-clear.md),
  [ADR-0073](0073-each-image-is-built-for-every-platform-checked-signed-and-attested-before-release-workflows-start.md)
  and [ADR-0076](0076-a-release-publishes-each-helm-chart-after-its-images.md)
- `tools/Dismiss-ScorecardAlerts.ps1` and `tests/Test-ScorecardAlerts.ps1` in the project template's repository
- [Scorecard checks](https://github.com/ossf/scorecard/blob/main/docs/checks.md), read 2026-12-02
- Scorecard's
  [`checks/evaluation/permissions.go`](https://github.com/ossf/scorecard/blob/main/checks/evaluation/permissions.go)
  and [`pkg/scorecard/sarif.go`](https://github.com/ossf/scorecard/blob/main/pkg/scorecard/sarif.go), read 2026-12-02
- [#767](https://github.com/NCodeGroup/project-template/issues/767)
