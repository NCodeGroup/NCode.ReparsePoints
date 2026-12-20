# 0904. A public repository merges through a merge queue, and a high-churn file takes the paved path

- **Status:** Accepted (amended by 0921)
- **Date:** 2026-12-09
- **Amends:** 0005, 0064, 0081

## Context

Several plans run at once in one repository, each in its own worktree and pull request: `/run-issues`,
`/run-issues-all-in`, `/run-epic` and sessions side by side. The default branch's ruleset requires each pull request's
checks to pass on a branch that is up to date with the default branch
([ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md)). Each merge
puts every other open pull request behind. The run that watches one merges the default branch in, and that push runs CI
again, dismisses the approval and waits for NCode Review's next one
([ADR-0036](0036-a-required-approval-is-met-by-ncode-reviews-approver-app.md)). One of the waiting pull requests takes
the next merge, and the rest go round again.

In NCodeGroup/project-template, from 2026-12-03 to 2026-12-09, 47 pull requests merged into `main`, and their branches
took `main` in 29 times. 20 of those 29 merges had no conflict: they only brought a branch up to date. Each cost a CI
run of 10 to 15 minutes (the last 15 successful pull-request runs of `test-template.yml`, read 2026-12-09), a `/review`
and a new approval. The other 9 had conflicts: 5 in `docs/tests.md`, where two plans each add a bullet at the end of
one list, and 4 in the texts of `run-issues` and `run-epic`, where two plans change one paragraph, and in the copies
`tools/Update-Template.ps1` generates from them. From 2026-11-15 to 2026-12-02, while plans wrote their changelog
entries into `CHANGELOG.md`, 56 of 59 such merges had conflicts, 55 of them in that file. With entry files
([ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md)), it has none.

GitHub's merge queue tests each pull request on top of the default branch and of the pull requests ahead of it in the
queue, on a temporary `gh-readonly-queue/<branch>/...` branch, and merges them in order once the required checks pass
there. GitHub's documentation says it gives the guarantee that requiring an up-to-date branch gives, without the author
updating the branch. A pull request whose group fails a required check, or conflicts, leaves the queue. The queue waits
only for checks that report on the `merge_group` event, so a required check whose workflow doesn't run on it blocks
every merge. GitHub offers the queue in every public repository an organization owns, and in a private one only on
GitHub Enterprise Cloud ("Managing a merge queue", docs.github.com, read 2026-12-09). Every repository the template
serves is NCodeGroup's
([ADR-0040](0040-the-template-serves-ncodegroups-repositories-on-github-only.md)), and NCodeGroup is on GitHub Free
([ADR-0056](0056-ncodegroup-is-on-github-free-and-a-private-repository-is-protected-by-the-hook.md)), so each of its
public repositories can have a queue and none of its private ones can. The template's workflows that report a check
the gate can require, `ci.yml`, `codeql.yml`, `container-image.yml`, `dependency-review.yml`, `helm-chart.yml` and
`sign-off.yml`, run on `merge_group`; `code-review.yml` reports no required check
([ADR-0019](0019-nothing-requires-the-code-review-check-the-person-who-merges-waits-for-it.md)).

A queue's merge limit lets it merge several pull requests in one push. `tag-release.yml` runs once per push and tags
the commit the push made the default branch point to
([ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md)), and
[ADR-0067](0067-a-failed-run-on-a-merge-commit-stops-the-line.md) and
[ADR-0080](0080-a-push-workflow-that-doesnt-run-on-a-merge-commit-stops-the-line.md) judge the default branch by the
runs on its newest commit. A push that lands two pull requests that each carry a `Release:` line tags one version, with
both plans' entries as its notes, and the other version is never released.

A queue merges pull requests; it never resolves a conflict. No setting does: GitHub's mergeability check and its merges,
the queue's included, ignore `.gitattributes` merge drivers (ADR-0081). Conflicts stop only where two changes stop
touching the same lines. ADR-0081 decision 6 gives the rule for a list every plan adds to at one place, for a code file
and for the template's decision index. A page people read whole, a command text and its generated copies have none, and
nothing finds the files that conflict before they cost a merge.

## Decision

1. **Every public repository merges through a merge queue.** `tools/Set-RepositoryBaseline.ps1` gives the "Protect
   main" ruleset of every public repository a `merge_queue` rule, whatever the Landing section's `merge` value:
   - merge method `MERGE`, so each plan's step commits stay on the default branch
     ([ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md),
     [ADR-0089](0089-a-pull-request-holding-a-merge-of-the-default-branch-never-lands-by-rebasing.md));
   - grouping `ALLGREEN`, so only a pull request that passes merges;
   - build concurrency 5 and a check timeout of 60 minutes;
   - a merge limit of one, `min_entries_to_merge` and `max_entries_to_merge` 1, so each merge is a push of its own,
     with its own release and its own push runs.

   On a queue "Protect main" already has, the baseline sets the merge method and the merge limit to these values. A
   ruleset of the owner's that has no queue, or one with other values, gets a notice, as any part of the gate does
   there.
2. **The queue comes only where it can merge.** The baseline adds it only when it can read the required checks and a
   workflow on the default branch that runs on `merge_group` defines each one's job. Otherwise it adds none, keeps the
   up-to-date requirement, and prints a notice that names each such check and the fix: `merge_group` in its workflow's
   `on:` key. A private repository gets none, since GitHub offers no queue there on NCodeGroup's plan.
3. **The queue replaces the up-to-date requirement.** In the write that adds the queue, and on a run that finds one in
   "Protect main", the baseline turns `strict_required_status_checks_policy` off. Where "Protect main" has no queue, it
   turns that requirement on. GitHub then never reports a pull request `behind` where a queue is on, so no run merges
   the default branch into a branch only to bring it up to date; a run still merges it in on a conflict, `dirty`, as
   the watch's text says. `.template/Test-MergeGate.ps1` counts the gate's "required checks on an up-to-date branch"
   present where the ruleset requires an up-to-date branch or has a merge queue whose merge limit is one: the "unless
   a merge queue tests the merged result" that
   [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md) allows.
4. **Who puts a pull request in the queue doesn't change.** Under `merge: person`, a person presses Merge when ready
   ([ADR-0006](0006-a-person-merges-every-pull-request.md)). Under `merge: auto`, an agent turns auto-merge on, which
   puts a clean pull request in the queue
   ([ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md)), and the queue stays a
   part of the gate that must be present (ADR-0064).
5. **The rollout is phased, readers first.** The baseline adds a queue to a `merge: person` repository, and turns the
   up-to-date requirement off in any repository, only where the repository's `.template/Test-MergeGate.ps1`, or
   `template/.template/Test-MergeGate.ps1` in the template's own repository, names this record: that version of the
   gate counts the queue in place of the requirement. A `merge: auto` repository gets its queue as ADR-0064 gives it,
   since its gate requires one. NCodeGroup/project-template takes the queue first, and its first queued merge that
   carries a `Release:` line is checked for its own tag and release before a run with `-All`. Taking the `merge_queue`
   rule out of "Protect main" restores the up-to-date gate, since the baseline's next run turns the requirement on
   again.
6. **A high-churn file takes the paved path.** A file is high-churn when many merges into the default branch change it
   and merges of the default branch into a branch conflict in it. It takes the first rung of this ladder that fits:
   1. A list every change adds to at one place, whose whole a tool can assemble or check, becomes a file per item:
      `changelog.d/`, and `decision-index/` in the template's repository (ADR-0081).
   2. A page people read whole, whose items many changes add, has one section per subject, such as a command or a
      suite, with its items in name order. A change adds its item under its subject, at its place in that order, never
      at the end of the page. A page that holds many subjects becomes an index page and a page per subject in a folder
      of the same name, such as `docs/tests.md` and `docs/tests/`.
   3. A code file many changes touch splits by concern as it grows (ADR-0081).
   4. A text many changes edit in one paragraph, such as a command's, splits into parts by concern, as the shared
      `_land-auto.md` and `_pr-watch.md` parts of the template's commands are. A generated copy is never merged by
      hand: its source is, and the generator writes the copy again
      ([ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md)).
   5. Nothing else: no `.gitattributes` merge driver, which GitHub and the queue ignore, and no bot that resolves
      conflicts.
7. **`.template/find-merge-hotspots.mjs` finds them.** It reads the clone's history, with Git 2.36 or later for
   `--remerge-diff`. For the last 100 merges on the default branch's first-parent line, or as many as `--merges <n>`
   names, it counts the merges that changed each file. For each merge of the default branch into another branch among
   the commits those merges brought, it counts the files `git show --remerge-diff` shows with conflict markers. It
   prints one row per file with both counts, the files with conflicts first, and exits 0. A Git command that fails
   stops it with a non-zero exit code and the command's error, never an empty table. `/audit-conventions` runs it and
   reports each file that conflicted in two or more such merges as a finding, with the rung of the ladder that fits it.
8. **In the template's repository, `docs/tests.md` takes rung 2.** It becomes the index of the suites, and each
   `tests/Test-*.ps1` suite gets a page in `docs/tests/`, named for the suite, except suites that share a checks page,
   which are grouped on purpose: `tests/Test-ProjectUpdate.ps1`, `tests/Test-ProjectUpdateHooks.ps1` and
   `tests/Test-TemplateDotnet.ps1` link `docs/tests/Test-Template.md`, which describes their checks among
   `tests/Test-Template.ps1`'s, each with a **For:** line that names the suite that runs it. The page of
   `tests/Test-Workflow.ps1` has one `##` section per command or script it checks, in name order, with each section's
   items in name order. `tests/Test-Template.ps1`'s check that `docs/tests.md` names every suite checks that it links
   each suite's page.

This amends ADR-0005 and ADR-0064 decision 1, whose required checks run on an up-to-date branch, and ADR-0064's merge
queue, which the baseline adds only under `merge: auto`; and ADR-0081 decision 6, whose rules this ladder includes.

## Options considered

- Keep the up-to-date requirement and no queue. Rejected: 20 of the 29 merges of `main` into a branch in one week only
  brought it up to date, each a CI run, a `/review` and a new approval.
- A merge queue only under `merge: auto`. Rejected: a `merge: person` repository pays the same cost, and a person's
  Merge when ready queues a pull request as auto-merge does.
- A queue that merges groups, such as five pull requests a push. Rejected: one push then lands several pull requests,
  so one release and one set of push runs stand for several merges.
- The up-to-date requirement beside the queue. Rejected: GitHub keeps reporting a branch `behind`, and the watch merges
  the default branch in, the cost the queue removes.
- A third-party queue, such as Mergify, Graphite, Aviator or Trunk. Rejected: another app that can write to every
  repository, for what GitHub's own queue does, and none resolves a conflict either.
- One file per check for `docs/tests.md`, assembled by a script. Rejected: a generated page that is committed conflicts
  as the decision index would (ADR-0081), and one that isn't leaves readers without a page.
- The ladder with no script. Rejected: a file's churn would be found only by the conflicts it causes.
- A queue in every public repository, one merge a push, in place of the up-to-date requirement, and the ladder with a
  script that finds the files that need it (chosen).

## Consequences

- A pull request that is behind but has no conflict merges with no push of its own; a merge of the default branch into
  a branch happens only on a conflict.
- Each required check runs twice for a pull request: on the pull request and in the queue. The queue tests up to five
  pull requests at once, each on top of those ahead, so a pull request merges about one CI run after it enters the
  queue, plus a run for each pull request ahead of it that fails and leaves.
- A workflow of the project's own that reports a required check runs on `merge_group`, or the repository gets no queue
  and keeps the up-to-date requirement.
- A pull request the queue removes for a conflict reads as `dirty`, and the watch merges the default branch in.
- A project's own decision index, `docs/decisions/README.md`, stays one table (ADR-0081); the script shows how often it
  conflicts.
- How to tell the decision was right: in NCodeGroup/project-template's 50 merges after the rollout, no merge of `main`
  into a branch without a conflict, fewer merges with a conflict than the 9 in 47 above, none in `docs/tests/`, and a
  tag of its own for every `Release:` line.
- Smells: a merge of the default branch into a branch with no conflict; a release whose notes hold two plans' entries; a
  file the script lists in two or more conflicts with no rung applied; a page split per subject whose sections still
  conflict, because its subjects are too coarse.

## References

- `tools/Set-RepositoryBaseline.ps1`, `.template/Test-MergeGate.ps1`, `.template/find-merge-hotspots.mjs`,
  `/audit-conventions`, `docs/tests.md` in the template's repository
- ["Managing a merge queue"](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue),
  GitHub Docs, read 2026-12-09.
- [ADR-0005](0005-the-default-branch-accepts-changes-only-through-pull-requests.md): the default branch accepts changes
  only through pull requests.
- [ADR-0013](0013-pull-requests-merge-with-a-merge-commit-or-by-rebasing.md): pull requests merge with a merge commit
  or by rebasing.
- [ADR-0016](0016-releases-are-tagged-and-published-when-their-pull-request-merges.md): releases are tagged and
  published when their pull request merges.
- [ADR-0064](0064-the-merge-gate-keeps-defects-off-the-default-branch-and-is-held-to-that-all-the-time.md): the merge
  gate keeps defects off the default branch, and is held to that all the time.
- [ADR-0065](0065-under-merge-auto-an-agent-lands-a-clean-pull-request-through-auto-merge.md): under `merge: auto`, an
  agent lands a clean pull request through auto-merge.
- [ADR-0081](0081-changelog-entries-are-a-file-per-plan-and-the-merge-settles-the-version.md): changelog entries are a
  file per plan, and the merge settles the version.
- [ADR-0096](0096-a-regenerated-copy-counts-as-its-source-and-a-filter-run-stops-on-its-own-protected-paths.md): a
  regenerated copy counts as its source.
