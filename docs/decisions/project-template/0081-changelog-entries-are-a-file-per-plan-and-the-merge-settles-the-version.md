# 0081. A plan's changelog entries are a file of its own, and its merge settles its version

- **Status:** Accepted (amended by 0087, 0904, 0949 and 0963)
- **Date:** 2026-12-02
- **Amends:** 0015, 0016, 0032

## Context

Several plans run at once, each in its own worktree and pull request: `/run-issues`, `/run-issues-all-in`,
`/run-epic` and several sessions side by side. Every plan's last step writes the changelog at one place, right below
`## [Unreleased]`. Two pull requests that insert at one place of one file conflict, whatever else they change.

In NCodeGroup/project-template, 99 of the last 100 merges changed `CHANGELOG.md`, and a merge of #742 with #738
conflicted only there ([#744](https://github.com/NCodeGroup/project-template/issues/744)). The conflict costs a Merge
Step, or a Renumber Step when the other plan took the `Release:` version: a merge, another execution and review, a
push, `/review`, a new approval and a merge commit.

No setting makes the conflict go away. GitHub's mergeability check and merge ignore `.gitattributes` merge drivers,
`merge=union` included (github/community discussion #9288, read 2026-12-02). A workflow can't write the release
section after the merge either, because the default branch takes changes only through pull requests
([ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md)). And the version sits in the
release heading the plan writes, so it is fixed when the plan is written, before another plan may have taken it.

## Decision

1. Entry files. Where `changelog.d/README.md` exists, each plan writes its entries to a new file,
   `changelog.d/<date>-<name>.md`, and never edits `CHANGELOG.md`. `<date>` is the day the plan writes the file, in UTC,
   as `yyyyMMdd`, and `<name>` is the plan's branch name without a leading `worktree-`, with each `/` written as `-`,
   such as `changelog.d/20261202-issue-744.md`; when that file exists, the plan adds `-2`, `-3` and so on. A branch name
   is unique among plans that run at once, and the date sorts the folder by when each plan wrote its file; it orders no
   release, as decision 3 says.
   - The file holds `### <group>` headings, each heading once and in Keep a Changelog order, with `- ` entries written
     as in the changelog and links relative to the repository root. It has no `## ` heading, no version and no link
     definition.
   - The plan changes no other entry file and not the changelog. Two exceptions: a pre-release plan rewrites or
     deletes an entry where it is
     ([ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md)), and the plan that names the first
     stable version moves every entry into its section.
   - `.template/check-markdown.mjs` resolves an entry file's links from the repository root.
   - `.template/Get-PlanState.ps1` prints `changelog-entries: files` where `changelog.d/README.md` exists and the
     changelog's format isn't `other`, and `changelog-entries: changelog` elsewhere. The changelog-only layout is
     never dropped.
2. The version settles at merge. `.template/Publish-Release.ps1` tags the merged commit with the pull request's
   `Release:` version when that version is newer than every version tag. Otherwise it raises the newest tag the way
   the plan raised its own version: patch, else minor, else major, the rule `renumber` follows in
   `.template/Get-PlanState.ps1`. A commit that already has a version tag keeps it, so a second run does nothing.
   `/ship-plan` renumbers an entry-file plan by changing its `Release:` line alone, with no step. A project whose
   `version.json` holds the version still gets the version file step, because that file is shared state; when such a
   project skips that step, `Publish-Release.ps1` refuses the mismatch.
   [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md) and
   [ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md) still decide which merges release
   and which plans carry a `Release:` line.
3. Notes. A release's notes are each entry file in the merged commit that the previous version tag's commit lacks (the
   previous tag is the highest version tag below the release), plus each line `## [Unreleased]` gained since that tag,
   so entries written before the switch, or by a plan written before it, still reach a release. They are merged under
   one heading per group, in Keep a Changelog order. Within a group, the entries come in the order their files reached
   the default branch, the oldest first, read from its first-parent history, which a shallow clone fetches whole first;
   a file's name orders no release. The template update notice lists them under the version that released them, newest
   first. In a pre-release project the notes are all of `## [Unreleased]` plus every entry file, the catalog. A
   changelog section that an older plan wrote and that has no tag yet is released as before, with the entry files since
   the previous tag added. The release workflow's push run checks out with depth 1, so the script fetches the previous
   tag when the clone lacks it; no workflow's `fetch-depth` changes.
4. The fold. The changelog keeps every section it has. `.template/Publish-Release.ps1 -Fold` gives it one
   `## [<number>] - <date>` section for each version tag whose entries are still in files, dated by the tagged
   commit, with its link lines. It deletes the entry files and `## [Unreleased]` lines it took in.
   - It runs in a pull request of its own: a template update's plan adds the step, and a person may run it at any
     time.
   - A plan's pull request only adds a new entry file, so it never conflicts with the fold.
   - Until a fold, the GitHub release and the entry files hold the notes. The update notice, `/plan-template-update`
     and `changelog-backfill` read them.
   - The fold never moves the entries that an older plan's untagged section released. Those files stay in
     `changelog.d/` until a person moves them.
5. Phases. Readers that accept both layouts arrive in the same template version that adds `changelog.d/README.md`,
   which switches the writers, so a project has the new readers before any plan writes an entry file. A plan written
   before the update still edits `CHANGELOG.md` and lands and releases through the readers' old-layout path. The
   changelog-only layout stays for a project without the marker or with a changelog of another format.
6. Other high-churn files:
   - A list that every plan adds to at one place becomes a file per item, wherever tooling can assemble or check the
     whole, as the changelog does here.
   - The project template's decision index is such a list. In the template's repository each record's index row is a
     file of its own, `decision-index/<table>/<number>.md`, and the index's tables include those files in number order
     when Copier renders it, so a project's `docs/decisions/project-template/README.md` is the same table. A plan that
     writes a record adds the record and its row file, and edits another row file only to note an amendment.
   - Two plans can still take one record number. `.template/Get-PlanState.ps1` prints `decision-renumber`: each
     decision record the plan adds whose number a record on the default branch already has, with the lowest number
     neither side uses. `/ship-plan` then adds a step that renumbers the plan's record, as it moves a taken version.
   - A list whose items land at different places stays one file.
   - A code file that many plans change, such as `tests/Test-Template.ps1`, keeps its conflicts, which are real
     overlaps, and is split by concern as it grows, as the `tests/Test-*.ps1` suites already are: its checks of the
     workflow's text and scripts are `tests/Test-Workflow.ps1`.

## Options considered

- Union merge for `CHANGELOG.md`. Rejected: GitHub ignores `.gitattributes` merge drivers, a union merge reorders or
  duplicates lines silently, and it does nothing for two plans that pick the same version.
- Entries in the pull request's description or in commit trailers. Rejected: the entries leave the reviewed diff, and
  the question of who commits them to the default branch remains.
- Resolve the conflict automatically in the Merge Step. Rejected: each plan still pays the merge commit, the
  re-review, `/review` and a new approval.
- A release pull request that a workflow keeps open (release-please, changesets). Rejected: it ends the release per
  merge of ADR-0016. A pull request opened with the workflow's token starts no checks, and each release needs a
  person to approve and merge it.
- Fold the entries into the changelog inside every plan's pull request. Rejected: two plans that fold different
  releases insert at the same place again.
- A decision index generated from its records and committed, or checked against them. Rejected: two plans that each
  add a row still insert at one place of one file, so they conflict whatever writes the row.
- Entry files, the version settled at merge, and a fold in a pull request of its own (chosen). Two plans that change
  different files change different lines, and the one writer of `CHANGELOG.md` is the fold.

## Consequences

- Two plans that change different files merge one after the other with no Merge Step and no Renumber Step, and the
  second plan's release takes the next free version.
- A plan's `Release:` line is the version it expects. Its tag can be higher, and `.template/Get-PlanState.ps1` reports
  the tag on the merge commit.
- `CHANGELOG.md` lags until a fold.
- The release workflow also runs on a push that changes `changelog.d/`, and it fetches the previous tag in a shallow
  checkout.
- A `version.json` project still renumbers in a step.
- Entry files that the release of an older plan's section took in stay in `changelog.d/` until a person moves them.
- Two plans that each write a template decision record add different files and merge with no Merge Step; a plan
  whose record number another plan took first gets a step that renumbers its record instead of a conflict.
- A project's own index, `docs/decisions/README.md`, stays one table, which the project owns and
  `.template/Test-AdrIndex.ps1` checks: two plans that each add a row to it still conflict, and the Merge Step keeps
  both rows.
- Smells: an entry file edited after its release, because the edit reaches no notes; two entry files from one plan;
  a fold that conflicts, because some plan edited the changelog.

## References

- `.template/Publish-Release.ps1`, `.template/Get-PlanState.ps1`, `.template/Get-TemplateUpdate.ps1`,
  `.template/check-markdown.mjs`, `changelog.d/README.md`, the plan format's The Changelog, `/ship-plan`,
  `/plan-template-update`
- `decision-index/` and `tests/Test-Workflow.ps1` in the project template's repository
- [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md): the default branch accepts
  changes only through pull requests.
- [ADR-0015](0015-a-pre-release-project-describes-the-product-as-it-is.md): a pre-release project describes the
  product as it is.
- [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md): releases are tagged and
  published when their pull request merges.
- [ADR-0032](0032-a-plan-is-released-only-when-it-changes-what-a-release-ships.md): a plan is released only when it
  changes what a release ships.
- [NCodeGroup/project-template#744](https://github.com/NCodeGroup/project-template/issues/744)
- Prior art: towncrier, changesets, scriv.
