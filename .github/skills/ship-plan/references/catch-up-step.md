Fill in `<default>` and the step number `<N>`.

    ### [ ] <N>. Merge origin/<default> in
    - Files: none; the merge brings in the commits `<default>` gained after this plan branched
    - Change: `<default>` moved after this plan branched, and the push to it must fast-forward. Run `git merge --no-commit --no-ff origin/<default>`; never rebase. When the merge leaves a conflict in any file, run `git merge --abort` and escalate, naming the files. Commit note: the merge has already staged the files `origin/<default>` changed, which belong to this step; stage nothing else, and the step's commit records the merge.
    - Done when: `$in = (git rev-parse -q --verify MERGE_HEAD) -or ((git merge-base HEAD origin/<default>) -eq (git rev-parse origin/<default>)); if ($in -and -not (git diff --name-only --diff-filter=U)) { exit 0 } else { exit 1 }`
