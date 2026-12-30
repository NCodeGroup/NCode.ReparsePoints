# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Update this project to the newest version of the project template it was created from, and commit it.

.DESCRIPTION
    Every project carries this script as .template\Update-Project.ps1. The template owns it, so an update replaces
    it like the template's other files. It updates the project it sits in, or -Path.

    It clones the template from the address in .copier-answers.yml, so no template clone is needed. When the
    target version's copy of this script differs from this one, it hands the update over to that copy: the
    newest update logic always does the update, including replacing this file.

    When that address is a folder that isn't on this PC, such as the clone of the template a project was created from
    on another PC, the update moves the project to the template's address: the origin remote of -TemplateClone, a
    clone of the template to read instead of cloning one, when that is an address, else
    https://github.com/NCodeGroup/project-template.git. It says so and commits the change with the update.

    Every file in the project has one of three owners (copier.yml, and the template README's "What a Project Gets"):

      Template-owned  Replaced by the new version. A local edit to one is discarded and a deleted one is
                      restored; the script lists both. A template-owned file that an earlier version's
                      _skip_if_exists kept from updates, such as NCodeGroup.png or
                      docs/decisions/project-template/README.md, is reset first, discarding a local edit, and
                      listed as refreshed.
                      A file the update leaves as the project had it, such as an edit the new version also
                      makes or a deleted file it also deletes, is listed under none of these.
                      An action pin, a uses: <action>@<sha> # <version> line, that the project moved past
                      the new version's pin of that action in the same file, such as a Dependabot bump the
                      template hasn't made yet, is kept and listed as kept, so an update never downgrades it.
      Merged          Files whose tools can't include a second file (copier.yml's _merged_files). The template's
                      changes are merged with the project's edits, like a Git merge; the same lines changed on
                      both sides conflict. An adopted project's own lines at the end of .gitignore, of
                      the .gitattributes and of .editorconfig are set aside while Copier merges, so they never
                      conflict. A catch-all text rule among .gitattributes' kept lines, such as * text eol=lf,
                      is left out, as the template's Adopt-Project.ps1 leaves it out, and the script says so: it came
                      after the template's binary rules and overrode them.
      Project-owned   Written once, never touched again (copier.yml's _skip_if_exists). When the template changed
                      one since the project's version, the script shows the template's change, rendered with
                      the project's answers, leaving out what the project's file already has, and marking a
                      change whose lines the file holds in another order or place.
                      The render takes pre_release from AGENTS.md's Landing section, untracked only
                      when its last - pre-release: line says untracked, else tracked, and release_policy from
                      its release line.
                      A merged or template-owned file that the project's project_owned_files answer names
                      is project-owned too; a project that replaced one sets it with -Data @{ project_owned_files
                      = '.github/workflows/ci.yml', 'build/dod.ps1' }. The answer can name any file the version
                      the update moves to renders, except .copier-answers.yml, .template-version and the
                      files in .template/; any other name stops the update before it changes anything.
                      When the template changed a merged file that shares less than half its lines with the
                      template's version, the script suggests that answer, with the -Data to run;
                      it doesn't stop the update. When Copier can't render the project's version, it warns
                      with Copier's error and says it skipped the suggestion.
                      When the update stops on a conflict in a file the version it moves to owns, such
                      as a build/dod.ps1 of the project's own that the template now adds, it suggests
                      the answer the same way, naming that file too.

    The update runs `copier recopy` at the project's current template version, which resets the template-owned
    files and shows any local edits, then `copier update --defaults` to the newest version (or -Ref), which merges
    the merged files and adds and deletes template files as the template did. Copier runs from PATH or through uvx.

    Without conflicts the result is one commit, "Update from project-template <version>"; -NoCommit stages it
    instead. Either way it exits 0, as it does when there is nothing to update. With a conflict it commits nothing,
    says how to finish or abandon the update, and exits 1; every change outside the conflicting files is then staged
    as it is in the working tree, deletions included, so staging the resolved files stages the whole update. On any
    other failure the project is reset to where it was.

    It stages only what the update changed: the tracked files with git add -u and each file it added by name, never with
    git add -A. From the reset to the end of the run, .git/info/exclude holds a copy of the project's whole .gitignore,
    an adopted project's kept lines included, so a folder the project ignores, such as node_modules/, is never staged,
    also when the updated .gitignore doesn't ignore it. The run then restores .git/info/exclude.

    An update that changes the project also lists the files the template owns in it, one per line in ordinal order,
    in .template/template-owned.txt and stages that file with the rest, for a project's own check to read. The list
    leaves itself out, as a file no template version renders, and the listing under Template <from> -> <to>: names
    it when the update adds or changes it.

    On the default branch (the branch origin/HEAD names) it refuses to run unless -NoCommit is given, because it
    commits. It enables the template's hooks (core.hooksPath .githooks) unless the clone already has a hooks path,
    hooks in .git/hooks, or uses pre-commit; then it leaves them as they are and warns, naming the command that runs
    the template's hooks, or says nothing when core.hooksPath names a .githooks folder. With protect: hook in
    AGENTS.md's Landing section, it also says how to run .githooks/pre-push there.

    When the project has version tags merged into HEAD that the changelog (AGENTS.md's Landing changelog key,
    CHANGELOG.md by default) has no section for, it ends with a /plan-migration request to backfill them.

    For a .NET library, it names the AssemblyVersion to set in Directory.Build.props when a release of the current major
    was built with a higher one than build/ProjectTemplate.props pins (the library's ADR-0136). It leaves out
    the .github/workflows/publish.yml of a library whose own workflow already runs nuget push, and warns when both
    publish. When the project has .github/workflows/tag-release.yml and a publish.yml without a workflow_dispatch
    trigger, it says what to add. With release: tag+release, it also names each workflow the nuget_publisher answer
    names that has no workflow_dispatch trigger or doesn't exist, which tag-release.yml starts the same way. It also
    names each workflow the container_release_workflows answer names that doesn't exist or has no workflow_dispatch
    trigger with a tag input, which publish-image.yml refuses a release for (the template's ADR-0073). When
    tag-release.yml runs ci.yml and ci.yml has no workflow_call trigger, it says to add one. When a job of ci.yml, or
    its top-level permissions, asks for more than contents: read, which tag-release.yml grants it, it names each and
    says to move such a job into a workflow of its own (the template's ADR-0026). When it has release-provenance.yml or
    raise-baseline.yml and a publish.yml that doesn't call one of them, or either, it warns that no release gets its
    provenance or baseline pull request (the template's ADR-0151). When the project has version.json, it also warns
    about a publish.yml that packs without -p:PublicRelease=true and, when
    build/ProjectTemplate.props references Nerdbank.GitVersioning, as a library's does, names the files that
    reference it themselves (the template's ADR-0138).
    It also names each job of the project's own workflows, other than publish.yml, that builds, packs, tests without
    --no-build or pushes packages with an actions/checkout step without fetch-depth: 0 whose folder holds such a step's
    working directory (its working-directory:, or the job's or the workflow's defaults:), on which
    Nerdbank.GitVersioning fails the build, or with a -p:Version argument, which it ignores; when it can't tell which
    checkout a step runs in, it names each shallow checkout of the job.
    Such a library's nuget_publisher answer names its own publishing workflows, so the update also leaves out or deletes
    release-provenance.yml and raise-baseline.yml, and its documents name those workflows instead of publish.yml.
    For a .NET library on GitHub whose AGENTS.md Landing section says release: none or tag, or has no release line, it
    names the one-line change to - release: tag+release, under which tag-release.yml tags and publishes each release as
    its pull request merges and starts the publishing workflow, also when the project is already up to date; it says
    nothing while .github/workflows/tag-release.yml is missing or a workflow the nuget_publisher answer names has no
    workflow_dispatch trigger or doesn't exist, and never changes AGENTS.md (the template's ADR-0016 and ADR-0137). The
    note also names ./.template/Publish-Release.ps1 -Policy and the ## [Unreleased] Changed entry that records the
    change (the template's ADR-0032 item 2). A project that builds a container image gets the note under release: none
    even without .github/workflows/publish-image.yml, which the template then doesn't render, and the note says the
    update adds it once the line says tag+release (the template's ADR-0074).
    When -Data turns csharp_format on, it counts the C# files that don't start with the header .editorconfig sets and
    names the first five, because IDE0073 then fails the build for each (the template's ADR-0148); it rewrites none.
    An existing project keeps off the checks a new one starts with until -Data turns them on: csharp_format, node_lint,
    coverage_gate and file_headers are false when its answers lack them.
    A Node.js project whose answers lack package_manager, from before template v0.5.0, keeps npm rather than the pnpm
    default (the template's ADR-0202).
    When -Data moves a Node.js project to another package_manager, build_command and test_command that still hold the
    old manager's defaults move with it, and the update names each that still runs the old manager and, for pnpm, the
    pnpm-lock.yaml to commit (the template's ADR-0203).
    A blank license answer beside a package_license answer, which template v0.63.0 replaced with license, takes that
    value, and the update says so. A NuGet package needs a license: when the answers and -Data give a library none, it
    stops before it changes anything and prints the -Data @{ license = '<SPDX expression, such as MIT or Apache-2.0>' }
    to run.
    When the project has no LICENSE or COPYING file at its root, it warns, also when the project is already up to
    date: for a blank license answer it prints the -Data @{ license = 'Apache-2.0' } that adds one, and for any other
    answer it says to add that license's text (the template's ADR-0024). A Proprietary answer, which reserves every
    right on purpose, is never warned about (the template's ADR-0054). A project from before the license question
    gets a blank answer, never copier.yml's Apache-2.0 default.
    A project from before the contributions question gets copier.yml's default, curated for a NuGet library and
    maintainers otherwise, never open, and the update says which it recorded and prints the
    -Data @{ contributions = '<open|curated|maintainers>' } that chooses another; an answer -Data gives says nothing
    (the template's ADR-0052). For curated or maintainers, the note adds that only an open project labels issues good
    first issue or help wanted, and that a curated one invites a pull request in a comment on its issue (the
    template's ADR-0059).
    For a maintainers project, when the update writes README.md, CONTRIBUTING.md or docs/replies.md, which the
    project lacks, it reads whether the repository is private from GitHub, gh api repos/<owner>/<repo> --jq .private
    for the repository the origin remote names, so a private one says it is private, not public for transparency;
    -Data @{ private_repository = $true } answers it instead. When GitHub can't say, the files keep the public wording,
    and the update names them and says why (the template's ADR-0052).
    When best_practices_project is set and README.md doesn't show the project's OpenSSF Best Practices badge, it prints
    the line to add, also when the project is already up to date.
    For a .NET library, it renders each block the template owns in README.md and in each package's readme again, such
    as README.md's header between <!-- template:readme-header --> and <!-- /template:readme-header -->, from the answers
    with .template/Test-Readme.ps1 -Render, leaving every other line as it is, and never adds a block to a file without
    it (the template's ADR-0055 and ADR-0061). When .template/Test-Readme.ps1 still finds a gap, such as no block or a
    section missing, it names each and says that /plan-template-update plans the step that brings the READMEs to the
    layout, also when the project is already up to date. A library without a repository answer gets the GitHub
    repository its origin remote names.
    A project without a default_branch answer gets the branch origin/HEAD names, recorded only when it isn't main, so
    the workflows run on it and a library's README badges read it (the template's ADR-0060).
    When SECURITY.md, or the template's change to it that the update shows, says releases are immutable and a workflow
    in .github/workflows runs on a release event or uploads release assets, or .copier-answers.yml answers
    mutable_releases: true, whose releases the template's tools/Set-RepositoryBaseline.ps1 leaves mutable, it says to
    delete or leave out that paragraph, also when the project is already up to date (the template's ADR-0028 and
    ADR-0903).
    With NCode Review, when .github/workflows/code-review.yml pins NCodeGroup/code-review before v1.5.0, passes no
    approve: true or passes approve: true without approver-private-key, or AGENTS.md's Landing section doesn't say
    draft: yes, it says what to change, to store the approver's key with tools/Enable-CodeReview.ps1
    -ApproverPrivateKeyPath from NCodeGroup/code-review and to run the template's tools/Set-RepositoryBaseline.ps1
    again, also when the project is already up to date (the template's ADR-0022 and ADR-0036). It says nothing where
    GitHub refuses the repository's rulesets with HTTP 403 and asks for an upgrade, as for a private repository on
    GitHub Free, where no ruleset can require the approval and a person merges every pull request (the template's
    ADR-0056 and ADR-0064).
    When the update adds .github/workflows/codeql.yml, it says to run tools/Set-RepositoryBaseline.ps1 once the update
    merges, which turns CodeQL's default setup off, since GitHub refuses the workflow's results until then (the
    template's ADR-0044). It leaves .github/workflows/codeql.yml out of a project whose own workflow already runs CodeQL
    on pull_request, as tools/Set-RepositoryBaseline.ps1 counts one, and says so (the template's ADR-0047). When the
    project's .github/workflows/codeql.yml has no condition that skips the Analyze jobs in a private repository, it
    names the template's change that adds it, since GitHub Free offers no code scanning there (the template's ADR-0056).
    It leaves .devcontainer/devcontainer.json and .devcontainer/Dockerfile out of a project with a dev container
    configuration of its own, .devcontainer.json, .devcontainer/devcontainer.json
    or .devcontainer/<folder>/devcontainer.json, and says so, naming it; either file the project deleted stays deleted,
    as every project-owned file does. When the update adds .devcontainer/devcontainer.json and README.md doesn't
    name .devcontainer, it prints the paragraph that points to the dev container (the template's ADR-0062).
    When CONTRIBUTING.md, AGENTS.md or README.md still says PowerShell 7 alone, in the template's words or the project's
    own, it names each, with the line that names PowerShell 7.6 or later, the floor the template's scripts declare, and
    each line that says it, leaving out the dev container sentences the template writes.

    On Windows it stops before it changes anything when the project's template version has a path Git for Windows
    refuses to check out, such as the uses_node file names of v0.69.0 to v0.75.0, because the update starts with
    copier recopy at that version; it names the path and says to update once from Linux, macOS or WSL.

    Every version of this script accepts -Path, -Ref, -Data, -NoCommit, -TemplateClone and -HandedOff, so any
    version can hand over to any later one.

.EXAMPLE
    .\.template\Update-Project.ps1
    .\.template\Update-Project.ps1 -NoCommit
    .\.template\Update-Project.ps1 -Ref v0.3.0
#>
[CmdletBinding()]
param(
    [string]$Path = (Split-Path $PSScriptRoot),
    [string]$Ref,
    [hashtable]$Data = @{},
    [switch]$NoCommit,
    # A clone of the template to read instead of cloning one, relative to the folder the update starts in; the version
    # that hands the update over passes it.
    [string]$TemplateClone,
    # Set by the version that hands the update over; not for direct use.
    [switch]$HandedOff
)
$ErrorActionPreference = 'Stop'

# Copier says "Make sure Git >= 2.24 is installed" whenever Git rejects `diff-tree --inter-hunk-context=-1`,
# which Git 2.55 and later always do (copier-org/copier#2759), so the filter swaps in an accurate note.
function Invoke-Copier {
    $gitNote = 'Copier''s "Make sure Git >= 2.24 is installed" is a false alarm: Git 2.55 and later reject an option its update uses, so Copier falls back, and nearby changes to a merged file may conflict as one block (copier-org/copier#2759).'
    $ErrorActionPreference = 'Continue'   # Copier's stderr lines arrive as error records through 2>&1
    $prefix = @()
    $command = if (Get-Command copier -ErrorAction SilentlyContinue) { 'copier' }
    elseif (Get-Command uvx -ErrorAction SilentlyContinue) { $prefix = '--from', 'copier', 'copier'; 'uvx' }
    else { throw 'Copier not found. Install it with: uv tool install copier' }
    & $command @prefix @args 2>&1 | ForEach-Object { if ("$_" -match 'Make sure Git >= 2\.24 is installed') { $gitNote } else { "$_" } }
    if ($LASTEXITCODE) { throw "copier $($args[0]) exited with code $LASTEXITCODE." }
}

# Copier reads --data values as YAML, so a list answer goes as a flow sequence: [claude, copilot].
function ConvertTo-CopierValue($Value) {
    if ($Value -is [Collections.IList]) { '[' + ($Value -join ', ') + ']' } else { "$Value" }
}

# The pre_release answer, which Copier never records (copier.yml says when: false), and the one reading of the
# "- pre-release:" line of AGENTS.md's Landing section, which Test-PreReleaseProject and Get-ChangelogBackfill share:
# untracked when the last such line says untracked, in backticks or double quotes and by its first word, as
# .template/Get-PlanState.ps1 reads it, else tracked. Runs in the project folder.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function, not shared code: this script runs on its own, from
# an older template's copy. Change both together; tests/Test-UpdateNotes.ps1 keeps the two equal.
function Get-PreReleaseAnswer {
    if (-not (Test-Path -LiteralPath AGENTS.md -PathType Leaf)) { return 'tracked' }
    $value = 'tracked'
    $inLanding = $false
    foreach ($line in Get-Content -LiteralPath AGENTS.md) {
        if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
        if ($inLanding -and $line -match '^## ') { break }
        if ($inLanding -and $line -match '^- pre-release:\s*(\S.*)$') {
            $value = $Matches[1].Trim()
            if ($value -match '^`(.+)`$' -or $value -match '^"(.+)"$') { $value = $Matches[1].Trim() }
            $value = ($value -split '\s+')[0]
        }
    }
    if ($value -eq 'untracked') { 'untracked' } else { 'tracked' }
}

# The release_policy answer, which Copier never records (copier.yml says when: false): the value of the "- release:"
# line of AGENTS.md's Landing section, none without the line, as .template/Publish-Release.ps1 reads it. Nothing for a
# value that script refuses or without AGENTS.md, so the answer's default applies. Runs in the project folder.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-ReleasePolicyAnswer {
    $agents = 'AGENTS.md'
    if (-not (Test-Path -LiteralPath $agents -PathType Leaf)) { return }
    $value = 'none'
    $inLanding = $false
    foreach ($line in Get-Content -LiteralPath $agents) {
        if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
        if ($inLanding -and $line -match '^## ') { break }
        if ($inLanding -and $line -match '^- release:\s*(.*?)\s*$') { $value = $Matches[1] -replace '^"(.*)"$', '$1'; break }
    }
    if ($value -in 'none', 'tag', 'tag+release') { $value }
}

# The checks a new project starts with and an existing one keeps off until it opts in (the template's ADR-0148,
# ADR-0201, ADR-0026 and ADR-0027): --data <answer>=false for each the answers file lacks and -Data doesn't set.
# A Node.js project from before the package_manager question keeps npm, the manager it had, not the default (ADR-0202).
function Get-OptInData([hashtable]$Given = $Data) {
    foreach ($key in 'csharp_format', 'node_lint', 'coverage_gate', 'file_headers') {
        if (-not (Get-Answer $key) -and -not $Given.ContainsKey($key)) { '--data', "$key=false" }
    }
    if ((Get-Answer 'stack') -eq 'node' -and -not (Get-Answer 'package_manager') -and -not $Given.ContainsKey('package_manager')) { '--data', 'package_manager=npm' }
}

# The package managers a Node.js project moves from and to, when $New names one other than $Old: the two names, with
# a blank $Old read as npm, which a project from before the package_manager question had (the template's ADR-0203).
function Get-PackageManagerMove([string]$Old, [string]$New) {
    $from = if ($Old.Trim()) { $Old.Trim() } else { 'npm' }
    $to = $New.Trim()
    if ($to -and $to -ne $from) { , @($from, $to) }
}

# When -Data moves a Node.js project to another package manager, build_command and test_command that still hold the
# old manager's defaults, "<old> run build" and "<old> run test", move with it unless -Data sets them (the template's
# ADR-0203): the answers to add to -Data, in that order. A project whose answers lack package_manager had npm.
function Get-ManagerCommandAnswer([hashtable]$Given = $Data) {
    $moved = [ordered]@{}
    if ((Get-Answer 'stack') -ne 'node' -or -not $Given.ContainsKey('package_manager')) { return $moved }
    $move = Get-PackageManagerMove "$(Get-Answer 'package_manager')" "$($Given['package_manager'])"
    if (-not $move) { return $moved }
    $old, $new = $move
    foreach ($pair in @(@('build_command', 'build'), @('test_command', 'test'))) {
        if (-not $Given.ContainsKey($pair[0]) -and "$(Get-Answer $pair[0])".Trim() -eq "$old run $($pair[1])") { $moved[$pair[0]] = "$new run $($pair[1])" }
    }
    $moved
}

# A project from before the license question has no license answer: an update keeps it without a license rather than
# giving it copier.yml's Apache-2.0 default (ADR-0024); -Data sets one.
function Get-LicenseData([hashtable]$Given = $Data) {
    if (-not $Given.ContainsKey('license') -and -not (Select-String -LiteralPath .copier-answers.yml -Pattern '^license:' -Quiet)) { '--data', 'license=' }
}

# A library from before template v0.63.0 recorded its packages' license as package_license, which v0.63.0 replaced with
# license: the value to carry over when the license answer is blank and -Data gives none, else nothing.
function Get-PackageLicenseAnswer {
    if ($Data.ContainsKey('license') -or "$(Get-Answer 'license')".Trim()) { return }
    $value = "$(Get-Answer 'package_license')".Trim()
    if ($value) { $value }
}

# No license (ADR-0024): no LICENSE or COPYING file at the project's root. A blank answer gets the command that adds
# Apache-2.0; any other answer, one the template writes no file for or whose LICENSE.txt was deleted, is told to add
# that license's text. The template's Adopt-Project.ps1 prints the same lines; tests/Test-LicenseWarning.ps1 keeps them
# equal.
function Get-LicenseWarning {
    if (Get-ChildItem -LiteralPath $project -File | Where-Object Name -Match '^(LICEN[CS]E|COPYING)(\.\w+)?$') { return }
    $licenseAnswer = "$(Get-Answer 'license')".Trim()
    # Proprietary reserves every right on purpose, so it isn't warned about (the template's ADR-0054).
    if ($licenseAnswer -ceq 'Proprietary') { return }
    ''
    if (-not $licenseAnswer) {
        'No license: the license answer is blank and the repository has no LICENSE or COPYING file, so no one else may use, copy or change its code, and the OpenSSF Best Practices criteria for a license can''t be met. To license it under Apache-2.0, NCode Group''s license, which adds LICENSE.txt and COPYRIGHT.txt, run the command below in the repository; for another SPDX license expression, such as MIT, put it in place of Apache-2.0, or put Proprietary there for a repository that reserves every right on purpose, which adds a LICENSE.txt that says so and ends this warning:'
        "  .\.template\Update-Project.ps1 -Data @{ license = 'Apache-2.0' }"
    }
    else {
        "No license file: the license answer is $licenseAnswer, but the repository has no LICENSE or COPYING file, so no one else may use, copy or change its code, and the OpenSSF Best Practices criteria for a license can't be met. Add the text of the $licenseAnswer license as LICENSE.txt at the repository's root."
    }
}

# A project from before the contributions question takes copier.yml's default, curated for a NuGet library and
# maintainers otherwise, never open, so an update never opens a repository no one chose to open (the template's
# ADR-0052, fourth decision). Says which default it recorded and how to choose another; -Data's answer says nothing.
# $Before is the answer the project had before the update, blank for none.
function Get-ContributionsNote([string]$Before) {
    if ("$Before".Trim() -or $Data.ContainsKey('contributions')) { return }
    $recorded = "$(Get-Answer 'contributions')".Trim()
    if (-not $recorded) { return }
    $meaning = @{ curated = 'issues and discussion are welcome, code by invitation'; maintainers = 'no outside contributions'; open = 'outside issues and pull requests are welcome' }[$recorded]
    ''
    "Contribution policy: the project had no contributions answer, so the update recorded the default, $recorded ($meaning). The default is never open: tools/Set-RepositoryBaseline.ps1 enforces it on the repository, and opens it only for an answer of open. To choose another policy, run the command below in the repository, then edit the policy's lines in CONTRIBUTING.md, README.md and AGENTS.md, which are the project's (the template's ADR-0052):"
    "  .\.template\Update-Project.ps1 -Data @{ contributions = '<open|curated|maintainers>' }"
    if ($recorded -ne 'open') { "Only an open project labels issues good first issue or help wanted, which offer them to anyone: remove those labels from the open issues, or choose open. A curated project invites a pull request in a comment on its issue (the template's ADR-0059)." }
}

# A Node.js project that -Data moved to another package manager: each of build_command and test_command that still
# names the old manager after the update, and, for pnpm, the pnpm-lock.yaml to commit (the template's ADR-0203).
# $Before is the package_manager answer before the update, blank for a project from before the question, which had npm.
function Get-PackageManagerNote([string]$Before) {
    if ((Get-Answer 'stack') -ne 'node' -or -not $Data.ContainsKey('package_manager')) { return }
    $move = Get-PackageManagerMove $Before "$(Get-Answer 'package_manager')"
    if (-not $move) { return }
    $old, $new = $move
    $stale = @(foreach ($key in 'build_command', 'test_command') {
            $value = "$(Get-Answer $key)".Trim()
            if ($value -match "(?<![\w-])$([regex]::Escape($old))(?![\w-])") { "  - ${key}: $value" }
        })
    $lock = $new -eq 'pnpm' -and -not (Test-Path -LiteralPath pnpm-lock.yaml -PathType Leaf)
    if (-not $stale -and -not $lock) { return }
    ''
    if ($stale) {
        "package_manager moved from $old to $new, and these answers still run ${old}: give each the $new command, such as -Data @{ build_command = '$new run build' } (the template's ADR-0203):"
        $stale
    }
    if ($lock) { "Run pnpm install and commit pnpm-lock.yaml, also while package.json lists no dependency: pnpm writes it on its first install or run, to record pnpm itself, and CI's check that the build and the tests change no file fails on it untracked (the template's ADR-0203)." }
}

# documentation_achievements asks for the badge in README.md within 48 hours of earning a level, and README.md is
# project-owned, so recording best_practices_project never adds it there (the template's ADR-0025).
function Get-BadgeReminder {
    $number = "$(Get-Answer 'best_practices_project')".Trim()
    if (-not $number) { return }
    $badge = "https://www.bestpractices.dev/projects/$number/badge"
    $readme = Join-Path $project 'README.md'
    if ((Test-Path -LiteralPath $readme) -and (Get-Content -LiteralPath $readme -Raw).Contains($badge)) { return }
    ''
    "README.md doesn't show the OpenSSF Best Practices badge of project $number, which documentation_achievements asks for within 48 hours of earning a level. Add this line near its top (the template's ADR-0025, in docs/decisions/project-template/):"
    "  [![OpenSSF Best Practices]($badge)](https://www.bestpractices.dev/projects/$number)"
}

# Owner/Name of the GitHub repository $Url names, an https address (with or without credentials), scp-style SSH or
# ssh://, else nothing: the repository answer a library's README header links its badges to (the template's ADR-0055).
# tools/adopt/Adoption.psm1 in the template has a deliberate copy, not shared code: this script runs on its own, from an
# older template's copy. Change both together; tests/Test-UpdateNotes.ps1 runs both copies on the same addresses.
function Get-GitHubRepository([string]$Url) {
    if ($Url -cmatch '^(?:https://(?:[^@/]+@)?github\.com/|git@github\.com:|ssh://git@github\.com/)([A-Za-z0-9._-]+)/([A-Za-z0-9._-]+?)(?:\.git)?/?\z') { "$($Matches[1])/$($Matches[2])" }
}

# The repository answer, Owner/Name, from the origin remote when it is on GitHub, else nothing (Get-GitHubRepository).
function Get-RepositoryAnswer {
    Get-GitHubRepository "$(git remote get-url origin 2>$null)"
}

# The default branch the clone's origin/HEAD names, such as main or master, else nothing: the default_branch answer the
# release, CI, CodeQL, Scorecard and Copilot setup workflows run on and a library's README badges read (the template's
# ADR-0060). git clone sets origin/HEAD; git remote set-head origin --auto sets it in a clone that lacks it. A name of
# anything but letters, digits, ., _ and -, such as one with a /, gives nothing, so the answer stays main.
# tools/adopt/Adoption.psm1 in the template has a deliberate copy, not shared code: this script runs on its own, from an
# older template's copy. Change both together; tests/Test-UpdateNotes.ps1 runs both copies on the same clones.
function Get-DefaultBranch {
    $branch = "$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>$null)".Trim() -replace '^origin/', ''
    if ($branch -cmatch '^[A-Za-z0-9][A-Za-z0-9._-]*\z') { $branch }
}

# Whether the GitHub repository Owner/Name is private, as GitHub's REST API answers it, gh api repos/<Owner/Name>
# --jq .private, which is true for an internal repository too: Private is $true or $false, or $null when GitHub can't
# say, with Reason saying why. README.md, CONTRIBUTING.md and docs/replies.md word the maintainers policy by it (the
# template's ADR-0052).
# tools/adopt/Adoption.psm1 has a deliberate copy of this function and the next for the template's Adopt-Project.ps1.
# Change both together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-RepositoryVisibility([string]$Repository) {
    if (-not $Repository) { return [pscustomobject]@{ Private = $null; Reason = 'the origin remote names no GitHub repository' } }
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { return [pscustomobject]@{ Private = $null; Reason = 'gh, the GitHub CLI, isn''t installed' } }
    $code = -1
    $out = @()
    $err = @()
    # Only stdout answers; gh's stderr, such as a notice of a new release, only explains a failure.
    try {
        $all = @(gh api "repos/$Repository" --jq .private 2>&1)
        $code = $LASTEXITCODE
        $out = @($all | Where-Object { $_ -isnot [Management.Automation.ErrorRecord] } | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
        $err = @($all | Where-Object { $_ -is [Management.Automation.ErrorRecord] } | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
    }
    catch { $err = @("$_") }
    if (-not $code -and $out.Count -eq 1 -and $out[0] -cin 'true', 'false') { return [pscustomobject]@{ Private = $out[0] -ceq 'true'; Reason = '' } }
    $said = if ($code -and $err.Count) { $err[0] } elseif ($out.Count) { $out[0] } elseif ($err.Count) { $err[0] } else { 'nothing' }
    [pscustomobject]@{ Private = $null; Reason = "gh api repos/$Repository --jq .private $(if ($code) { 'failed' } else { 'answered' }): $said" }
}

# The note for a maintainers repository whose visibility GitHub couldn't give (Get-RepositoryVisibility): the files the
# run wrote say it is public for transparency.
function Get-VisibilityNote([string]$Reason, [string[]]$Files) {
    ''
    "Visibility: GitHub couldn't say whether this repository is private ($Reason), so the files the run wrote keep the maintainers policy's wording for a public repository, `"public for transparency`": $($Files -join ', '). If the repository is private, change those words to `"private`" in each; they are the project's (the template's ADR-0052)."
}

# A .NET library's README.md opens with the template's header block and follows its section layout, and each package's
# readme opens with the package header block (the template's ADR-0055 and ADR-0061): the gaps .template/Test-Readme.ps1
# names, and how to close them. Nothing when it finds none.
function Get-ReadmeNote {
    $check = Join-Path $project '.template/Test-Readme.ps1'
    if ((Get-Answer 'nuget_package') -ne 'true' -or -not (Test-Path -LiteralPath $check)) { return }
    # Without GITHUB_ACTIONS, which would prefix each gap with a workflow command: this caller words the output itself.
    $actions = $env:GITHUB_ACTIONS
    try {
        $env:GITHUB_ACTIONS = $null
        $output = @(& (Get-Process -Id $PID).Path -NoProfile -File $check -Root $project 2>&1 | ForEach-Object { "$_" } | Where-Object { $_ })
        $code = $LASTEXITCODE
    }
    finally { $env:GITHUB_ACTIONS = $actions }
    # A gap is "<file>: <gap>", or "Warning: <file>: <gap>" from a template before v0.150.0, which only warned about a
    # package readme's and the ## Project block's.
    # The template's Adopt-Project.ps1 has a deliberate copy of this gap pattern: change both together.
    $gaps = @($output | Where-Object { $_ -match '^(Warning: )?(\S+/)?README\.md: ' })
    if (-not $code -and -not $gaps.Count) { return }
    ''
    "README.md doesn't follow the .NET library layout yet (the template's ADR-0055 and ADR-0061, in docs/decisions/project-template/):"
    $(if ($gaps.Count) { $gaps } else { $output }) | ForEach-Object { "  $_" }
    'The template renders each of its blocks between their markers on every update. CI fails on each gap. /plan-template-update plans the step that brings the READMEs to the layout; ./.template/Test-Readme.ps1 names what is left.'
}

# tag-release.yml runs ci.yml as a reusable workflow before it tags a release (ADR-0026): without the trigger, no
# release is tagged.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-CiCallNote {
    $release = '.github/workflows/tag-release.yml'
    if (-not (Test-Path -LiteralPath $release) -or (Get-Content -LiteralPath $release -Raw) -notmatch '(?m)^\s+uses:\s*\./\.github/workflows/ci\.yml\s*$') { return }
    $ci = '.github/workflows/ci.yml'
    if ((Test-Path -LiteralPath $ci) -and (Get-Content -LiteralPath $ci -Raw) -match '(?m)^\s+workflow_call:') { return }
    ''
    '.github/workflows/ci.yml is missing or has no workflow_call trigger. .github/workflows/tag-release.yml runs it as a reusable workflow before it tags a release, so until it has that trigger, no release is tagged or published. Add workflow_call: to its on: section, as the ci.yml the project template gives a GitHub project does (the template''s ADR-0026, in docs/decisions/project-template/).'
}

# The merge gate requires a check named build-and-test, the job the template's ci.yml defines (ADR-0064): a ci.yml of
# the project's own that builds and tests under another name keeps it through every update, which merges the project's
# edits and renames no job, so the check never reports.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-CiJobNote {
    $ci = '.github/workflows/ci.yml'
    if (-not (Test-Path -LiteralPath $ci -PathType Leaf)) { return }
    $text = Get-Content -LiteralPath $ci -Raw
    if ($text -match '(?m)^  build-and-test:[ \t]*(#.*)?\r?$' -or $text -match '(?m)^\s+name:[ \t]*[''"]?build-and-test[''"]?[ \t]*(#.*)?\r?$') { return }
    ''
    '.github/workflows/ci.yml defines no job named build-and-test, the check the merge gate requires (the template''s ADR-0064, in docs/decisions/project-template/). Where a job of its own builds and tests under another name, such as test, rename it to build-and-test, and require build-and-test in the ruleset before merging that change, since its pull request can''t report the old name; then run tools/Set-RepositoryBaseline.ps1 from a project-template clone, which drops the old name once no workflow names it.'
}

# A library whose own workflows publish its packages (the nuget_publisher answer), with release: tag+release:
# tag-release.yml starts each through workflow_dispatch once it publishes a release, so one without that trigger ships
# no packages (the template's ADR-0137).
function Get-PublisherDispatchNote {
    if ((Get-ReleasePolicyAnswer) -ne 'tag+release' -or -not (Test-Path -LiteralPath .github/workflows/tag-release.yml)) { return }
    foreach ($workflow in @("$(Get-Answer 'nuget_publisher')" -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
        if (-not (Test-Path -LiteralPath $workflow -PathType Leaf)) {
            ''
            "$workflow, which the nuget_publisher answer names as this library's publishing workflow, doesn't exist. AGENTS.md says release: tag+release, so .github/workflows/tag-release.yml starts each workflow that answer names once it publishes a release, and that run fails for $workflow. Name the workflows that publish this library's packages in the nuget_publisher answer, or restore $workflow (the template's ADR-0137)."
            continue
        }
        if (@(Get-WorkflowEvents (Get-Content -LiteralPath $workflow -Raw)) -contains 'workflow_dispatch') { continue }
        ''
        "$workflow publishes this library's NuGet packages (the nuget_publisher answer) and has no workflow_dispatch trigger. AGENTS.md says release: tag+release, so .github/workflows/tag-release.yml publishes each release with the workflow's token, which starts no other workflow, and then starts $workflow through workflow_dispatch on the release's tag; until $workflow has that trigger, that run fails and a release ships no packages. Add workflow_dispatch to its on: section, and read the tag from inputs.tag, when it declares a tag input, or else github.ref_name, when the run has no release (the template's ADR-0137)."
    }
}

# A project whose container_release_workflows answer names release workflows that .github/workflows/publish-image.yml
# starts once every image is recorded: publish-image.yml refuses each release, before it pushes any image, while one is
# missing or has no workflow_dispatch trigger with a tag input (the template's ADR-0073).
function Get-ReleaseWorkflowNote {
    foreach ($workflow in @("$(Get-Answer 'container_release_workflows')" -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
        if (-not (Test-Path -LiteralPath $workflow -PathType Leaf)) {
            ''
            "$workflow, which the container_release_workflows answer names, doesn't exist. .github/workflows/publish-image.yml refuses each release while it is missing, before it pushes any image (the template's ADR-0073, in docs/decisions/project-template/). Restore $workflow, or take it out of the answer with ./.template/Update-Project.ps1 -Data @{ container_release_workflows = '<the workflows to keep>' }."
            continue
        }
        $text = Get-Content -LiteralPath $workflow -Raw
        if (@(Get-WorkflowEvents $text) -contains 'workflow_dispatch' -and (Test-DispatchTagInput $text)) { continue }
        ''
        "$workflow, which the container_release_workflows answer names, has no workflow_dispatch trigger with a tag input. .github/workflows/publish-image.yml starts it on the release's tag with the tag as its tag input once every image is recorded, and refuses each release while the trigger or the input is missing, before it pushes any image (the template's ADR-0073, in docs/decisions/project-template/). Add to its on: section:"
        '  workflow_dispatch:'
        '    inputs:'
        '      tag:'
        '        required: true'
        '        type: string'
    }
}

# A workflow that follows .github/workflows/tag-release.yml, Tag and publish release, through workflow_run and never
# reads its Tag and publish job: a run that no push started, hourly or by Run workflow, tags a release whose push event
# GitHub dropped since template v0.161.4, and where the line tags releases an hourly run that finds nothing to tag
# succeeds too, with that job skipped (the template's ADR-0016, #749).
function Get-ReleaseFollowerNote {
    if (-not (Test-Path -LiteralPath .github/workflows/tag-release.yml -PathType Leaf)) { return }
    $followers = @(Get-ChildItem -LiteralPath .github/workflows -File | Where-Object { $_.Name -match '\.ya?ml$' -and $_.Name -ne 'tag-release.yml' } | Where-Object {
            $text = "$(Get-Content -LiteralPath $_.FullName -Raw)"
            $text -match '(?m)^[ \t]*workflow_run:' -and $text.Contains('Tag and publish release') -and -not $text.Replace('Tag and publish release', '').Contains('Tag and publish')
        } | ForEach-Object { ".github/workflows/$($_.Name)" })
    if (-not $followers.Count) { return }
    ''
    "These workflows follow .github/workflows/tag-release.yml, Tag and publish release, through workflow_run and never read its Tag and publish job: $($followers -join ', '). Since template v0.161.4 it also runs by Run workflow and, where AGENTS.md's Landing section tags releases, every hour, and such a run tags a release whose push event GitHub dropped, on the commit it ran on, its head_sha, while an hourly run that finds nothing to tag succeeds too, with that job skipped. Follow its push, schedule and workflow_dispatch runs, and act on a run that no push started only when its Tag and publish job concluded success, as gh api repos/<owner>/<repo>/actions/runs/<run id>/jobs lists it for github.event.workflow_run.id (the template's ADR-0016, in docs/decisions/project-template/)."
}

# A .NET library's GOVERNANCE.md and docs/assurance-case.md are its own (_skip_if_exists), so an update keeps their
# sentence that a package publishes only from a commit the default branch holds, which the template's publish.yml
# widened to protected release lines in v0.161.0 (the template's ADR-0074, #747 and #748).
function Get-ReleaseLineDocNote {
    if (-not (Test-Path -LiteralPath .github/workflows/publish.yml -PathType Leaf)) { return }
    $sentences = @(
        @{ File = 'GOVERNANCE.md'; Old = 'from a release tag whose commit the default branch holds'; New = 'from a release tag whose commit the default branch or a protected release line holds' }
        @{ File = 'docs/assurance-case.md'; Old = 'from a tagged commit the default branch holds'; New = 'from a tagged commit the default branch or a protected release line holds' }
    )
    $stale = @($sentences | Where-Object { (Test-Path -LiteralPath $_.File -PathType Leaf) -and ("$(Get-Content -LiteralPath $_.File -Raw)" -replace '\s+', ' ').Contains($_.Old) })
    if (-not $stale.Count) { return }
    ''
    "These files of the project's own still say a package publishes only from a commit the default branch holds, while .github/workflows/publish.yml, once it takes the template's check, publishes from a release tag whose commit the default branch or a protected release line holds (the template's ADR-0074, in docs/decisions/project-template/). Change each sentence, and cite ADR-0074 in docs/assurance-case.md as the template's does:"
    foreach ($sentence in $stale) { "  $($sentence.File): '$($sentence.Old)' -> '$($sentence.New)'" }
}

# A .NET library on GitHub, or a project whose container_dockerfile answer gave it .github/workflows/publish-image.yml,
# whose AGENTS.md says release: none or tag, or has no release line, publishes nothing as a release's pull request
# merges, though the template gives it tag+release and the workflows that publish on merge (the template's ADR-0016,
# ADR-0071 and ADR-0137). One note covers a library that also builds an image. AGENTS.md is the project's, so the note
# names the line to change and the update never changes it. A project whose helm_chart answer names charts gets the
# note too (the template's ADR-0076). Nothing without .github/workflows/tag-release.yml, or while a workflow that
# tag-release.yml would start through workflow_dispatch has no workflow_dispatch trigger: a workflow the
# nuget_publisher answer names, which must also exist, and publish-image.yml and publish-chart.yml, each checked only
# where it exists. Under release: tag, an image project gets the note only with publish-image.yml and a chart project
# only with publish-chart.yml; under release: none, it gets the note without them, since the template renders each
# only where the line isn't none (the template's ADR-0074 and ADR-0076).
# The template's Adopt-Project.ps1 has a copy; tests/Test-UpdateNotes.ps1 keeps the copies equal.
function Get-ReleasePolicyNote {
    if (-not (Test-Path -LiteralPath .github/workflows/tag-release.yml)) { return }
    $policy = Get-ReleasePolicyAnswer
    if ($policy -notin 'none', 'tag') { return }
    $library = (Get-Answer 'nuget_package') -eq 'true'
    $image = "$(Get-Answer 'container_dockerfile')".Trim() -and ($policy -eq 'none' -or (Test-Path -LiteralPath .github/workflows/publish-image.yml -PathType Leaf))
    $chart = "$(Get-Answer 'helm_chart')".Trim() -and ($policy -eq 'none' -or (Test-Path -LiteralPath .github/workflows/publish-chart.yml -PathType Leaf))
    if (-not ($library -or $image -or $chart)) { return }
    $publishers = @(if ($library) { "$(Get-Answer 'nuget_publisher')" -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ } })
    foreach ($workflow in $publishers + @(if ($image -and (Test-Path -LiteralPath .github/workflows/publish-image.yml -PathType Leaf)) { '.github/workflows/publish-image.yml' }) + @(if ($chart -and (Test-Path -LiteralPath .github/workflows/publish-chart.yml -PathType Leaf)) { '.github/workflows/publish-chart.yml' })) {
        if (-not (Test-Path -LiteralPath $workflow -PathType Leaf) -or @(Get-WorkflowEvents (Get-Content -LiteralPath $workflow -Raw)) -notcontains 'workflow_dispatch') { return }
    }
    $merge = if ($policy -eq 'none') { 'tags nothing, publishes no GitHub release' } else { 'tags the release but publishes no GitHub release' }
    $kinds = @(if ($library) { 'a .NET library on GitHub' }; if ($image) { 'a project that builds a container image' }; if ($chart) { 'a project that publishes Helm charts' })
    $kind = ($kinds -join ', and ') + $(if ($kinds.Count -gt 1) { ',' })
    $starts = @(
        if ($library -and $publishers.Count) { "$($publishers -join ', '), this library's own publishing workflow$(if ($publishers.Count -gt 1) { 's' })" }
        elseif ($library) { '.github/workflows/publish.yml, which publishes the packages to nuget.org through trusted publishing' }
        if ($image) { '.github/workflows/publish-image.yml, which pushes the container image to the GitHub container registry and records it on the release' }
        if ($chart -and $image) { 'once every image is recorded, .github/workflows/publish-chart.yml, which pushes the Helm charts to the GitHub container registry and records them on the release' } elseif ($chart) { '.github/workflows/publish-chart.yml, which pushes the Helm charts to the GitHub container registry and records them on the release' }
    ) -join ', and '
    $adrs = @('ADR-0016'; if ($image) { 'ADR-0071' }; if ($chart) { 'ADR-0076' }; if ($library) { 'ADR-0137' })
    $records = if ($adrs.Count -gt 1) { ($adrs[0..($adrs.Count - 2)] -join ', ') + ' and ' + $adrs[-1] } else { $adrs[0] }
    $nouns = @(if ($library) { 'package' }; if ($image) { 'image' }; if ($chart) { 'chart' })
    $publishing = if ($nouns.Count -gt 1) { ($nouns[0..($nouns.Count - 2)] -join ', ') + ' and ' + $nouns[-1] } else { $nouns[0] }
    ''
    "AGENTS.md's Landing section says release: $policy, so merging a release's pull request $merge and starts no publishing workflow. The template gives $kind release: tag+release, under which .github/workflows/tag-release.yml tags each release and publishes its GitHub release from the changelog as its pull request merges, then starts $starts (the template's $records, in docs/decisions/project-template/). To publish on merge, change the release line of AGENTS.md's Landing section to:"
    '  - release: tag+release'
    "The first run after that change publishes nothing while the changelog's newest release section is already tagged and has its GitHub release; when that tag has no GitHub release yet, the run publishes it and starts the publishing workflow$(if ($kinds.Count -gt 1) { 's' }) for it. SECURITY.md can then say how to verify a release tag's gitsign signature, as the SECURITY.md the template gives $(if ($library) { 'a library' } else { 'a project' }) with release: tag+release does (the template's ADR-0028)."
    "./.template/Publish-Release.ps1 -Policy then prints tag+release, the policy tag-release.yml reads. The change ships nothing, so it gets no Release: line: record it under the changelog's ## [Unreleased] heading as a ### Changed entry, as the template's ADR-0032 item 2 says, such as the one below. Work already under ## [Unreleased] waits until a plan with a Release: line gives it a version section."
    if ($image -and $policy -eq 'none') { 'Until then the template renders no .github/workflows/publish-image.yml, so the Container image check runs and no image is published; once the line says tag+release, run ./.template/Update-Project.ps1, which adds it (the template''s ADR-0074).' }
    if ($chart -and $policy -eq 'none') { 'Until then the template renders no .github/workflows/publish-chart.yml, so the Helm chart check runs and no chart is published; once the line says tag+release, run ./.template/Update-Project.ps1, which adds it (the template''s ADR-0076).' }
    "  - Merging a release's pull request now tags the release, publishes its GitHub release and starts the $publishing publishing (release: tag+release in AGENTS.md)."
}

# The events a workflow's top-level on: key names, in order: one event (on: push), a list in brackets, the keys or items
# indented below it, or - items at its own indent, with quotes, comments and blank lines allowed. A mapping in braces,
# or no on: key, gives none.
# A copy of tools/Set-RepositoryBaseline.ps1's; the copies must match.
function Get-WorkflowEvents([string]$Text) {
    $lines = @($Text -split '\r?\n')
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch '^(on|"on"|''on''):(.*)$') { continue }
        $rest = ($Matches[2] -replace '(^|\s)#.*$', '').Trim()
        $names = if ($rest.StartsWith('[')) { $rest.Trim('[', ']') -split ',' }
        elseif ($rest.StartsWith('{')) { @() }
        elseif ($rest) { @($rest) }
        else {
            $indent = -1
            @(for ($j = $i + 1; $j -lt $lines.Count; $j++) {
                $line = $lines[$j]
                if ($line -match '^\s*(#.*)?$') { continue }
                $null = $line -match '^(\s*)(.*)$'
                $lead = $Matches[1].Length
                $item = $Matches[2]
                # A line at column 0 ends the block, unless it is a - item of a sequence at the key's own indent.
                if (-not $lead -and -not ($indent -le 0 -and $item -match '^-(\s|$)')) { break }
                if ($indent -lt 0) { $indent = $lead }
                if ($lead -ne $indent) { continue }
                if ($item -match '^-\s*([^\s#]+)') { $Matches[1] }
                elseif ($item -match '^([^\s:#]+)\s*:') { $Matches[1] }
            })
        }
        return @($names | ForEach-Object { $_.Trim().Trim('"', "'") } | Where-Object { $_ -match '^[A-Za-z_]+$' })
    }
    @()
}

# Whether a workflow's workflow_dispatch block declares a tag input, as the template's publish.yml does: only then does
# the dispatch pass the tag as inputs[tag], since GitHub refuses an input the workflow doesn't declare.
# A copy of Publish-Release.ps1's; tests/Test-UpdateNotes.ps1 checks they match, and publish-image.yml's check job
# holds one, which tests/Test-PublishImage.ps1 checks.
function Test-DispatchTagInput([string]$Text) {
    $lines = @($Text -split '\r?\n')
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch '^(\s+)workflow_dispatch\s*:\s*(#.*)?$') { continue }
        $indent = $Matches[1].Length
        for ($j = $i + 1; $j -lt $lines.Count; $j++) {
            $line = $lines[$j]
            if ($line -match '^\s*(#.*)?$') { continue }
            $null = $line -match '^(\s*)'
            if ($Matches[1].Length -le $indent) { break }
            if ($line -match '^\s+tag\s*:') { return $true }
        }
        return $false
    }
    $false
}

# Whether a workflow's text runs on a release event, or uploads release assets with gh, an upload action or the API
# on a line that isn't a comment. A gh release upload doesn't count when it attaches files to a draft the workflow
# made and publishes after: the last gh release create or publishing gh release edit command before it is a
# gh release create with --draft, and a later gh release edit command passes --draft=false. An immutable release is
# locked only once it is published.
# A copy of tools/Set-RepositoryBaseline.ps1's; the copies must match.
function Test-ReleaseAssetWorkflow([string]$Text) {
    $code = $Text -replace '(?m)^\s*#.*$', ''
    if ((Get-WorkflowEvents $Text) -contains 'release' -or $code -match 'upload-release-asset|uploadReleaseAsset|action-gh-release') { return $true }
    $command = '^[ \t]*(-[ \t]+)?(run:[ \t]*)?gh[ \t]+release[ \t]+'
    $publish = $command + 'edit\b.*[ \t]--draft=false([ \t]|$)'
    $state = 'none'
    $lines = @($code -split '\r?\n')
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match ($command + 'create\b')) { $state = if ($lines[$i] -match '[ \t]--draft(=true)?([ \t]|$)') { 'draft' } else { 'published' } }
        elseif ($lines[$i] -match $publish) { $state = 'published' }
        elseif ($lines[$i] -match 'gh\s+release\s+upload') {
            if ($state -ne 'draft') { return $true }
            $published = $false
            for ($j = $i + 1; $j -lt $lines.Count; $j++) { if ($lines[$j] -match $publish) { $published = $true; break } }
            if (-not $published) { return $true }
        }
    }
    $false
}

# SECURITY.md's Verify a Release section says releases are immutable, which the template's
# tools/Set-RepositoryBaseline.ps1 leaves off where a workflow runs on a release event or uploads release assets
# (ADR-0028), or where the project's .copier-answers.yml answers mutable_releases: true (ADR-0903).
# The template's Adopt-Project.ps1 has a copy of this function; tests/Test-UpdateNotes.ps1 keeps the copies equal.
function Get-ImmutableReleaseNote([bool]$Offered) {
    $says = (Test-Path -LiteralPath SECURITY.md) -and (Get-Content -LiteralPath SECURITY.md -Raw) -match '(?m)^Releases are immutable'
    if (-not ($says -or $Offered)) { return }
    $files = @(if (Test-Path -LiteralPath .github/workflows) { Get-ChildItem -LiteralPath .github/workflows -File | Where-Object { $_.Name -match '\.ya?ml$' -and (Test-ReleaseAssetWorkflow (Get-Content -LiteralPath $_.FullName -Raw)) } | ForEach-Object { ".github/workflows/$($_.Name)" } })
    $mutable = (Test-Path -LiteralPath .copier-answers.yml) -and (Get-Answer 'mutable_releases') -eq 'true'
    if (-not ($files.Count -or $mutable)) { return }
    $why = @(if ($files.Count) { "$($files -join ', ') run on a release event or upload release assets, which an immutable release refuses once it is published" }; if ($mutable) { 'the mutable_releases answer in .copier-answers.yml is true' }) -join ', and '
    ''
    "$(if ($says) { 'SECURITY.md says' } else { 'The template''s change to SECURITY.md above says' }) releases are immutable, but $why, so the template's tools/Set-RepositoryBaseline.ps1 leaves this repository's releases mutable (the template's ADR-0028$(if ($mutable) { ' and ADR-0903' }), in docs/decisions/project-template/). $(if ($says) { 'Delete' } else { 'Leave out' }) the paragraph of its Verify a Release section that starts `"Releases are immutable`"."
}

# tag-release.yml grants ci.yml only contents: read (ADR-0026). GitHub checks every job of a called workflow against
# that as the run starts, whatever the job's if: says, and fails the run when one asks for more: no release is tagged.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-CiPermissionNote {
    $release = '.github/workflows/tag-release.yml'
    if (-not (Test-Path -LiteralPath $release) -or (Get-Content -LiteralPath $release -Raw) -notmatch '(?m)^\s+uses:\s*\./\.github/workflows/ci\.yml\s*$') { return }
    $ci = '.github/workflows/ci.yml'
    if (-not (Test-Path -LiteralPath $ci)) { return }
    # Each permissions: block of ci.yml, the workflow's own (Owner '') or a job's, with its scope: level pairs.
    $blocks = [Collections.Generic.List[object]]::new()
    $inJobs = $false
    $jobIndent = -1
    $keyIndent = -1
    $job = ''
    $block = $null
    $blockIndent = -1
    foreach ($line in Get-Content -LiteralPath $ci) {
        if ($line -notmatch '^(\s*)([\w-]+):\s*(.*?)\s*(?:#.*)?$') { continue }
        $indent, $key, $value = $Matches[1].Length, $Matches[2], $Matches[3].Trim('''', '"')
        if ($block -and $indent -gt $blockIndent) { $block.Pairs += "${key}: $value"; continue }
        $block = $null
        if ($indent -eq 0) { $inJobs = $key -eq 'jobs'; $jobIndent = -1 }
        elseif ($inJobs -and ($jobIndent -lt 0 -or $indent -le $jobIndent)) { $jobIndent = $indent; $job = $key; $keyIndent = -1; continue }
        elseif ($inJobs -and $keyIndent -lt 0) { $keyIndent = $indent }
        $isJob = $inJobs -and $indent -eq $keyIndent
        if ($key -ne 'permissions' -or -not ($indent -eq 0 -or $isJob)) { continue }
        $block = [pscustomobject]@{ Owner = $(if ($isJob) { $job } else { '' }); Pairs = @() }
        $blockIndent = $indent
        $blocks.Add($block)
        if ($value) {
            $block.Pairs = @($value.Trim('{', '}', ' ') -split ',' | ForEach-Object { ($_ -replace '[''"]', '').Trim() } | Where-Object { $_ })
            $block = $null
        }
    }
    $findings = foreach ($b in $blocks) {
        $extra = @($b.Pairs | Where-Object { $_ -notmatch '^contents:\s*read$' -and $_ -notmatch '^[\w-]+:\s*none$' })
        if (-not $extra.Count) { continue }
        if ($b.Owner) { "job $($b.Owner) asks for $($extra -join ', ')" } else { "its top-level permissions ask for $($extra -join ', ')" }
    }
    if (-not $findings) { return }
    ''
    ".github/workflows/ci.yml asks for more than contents: read: $($findings -join '; '). .github/workflows/tag-release.yml runs ci.yml as a reusable workflow before it tags a release and grants it only contents: read, and GitHub fails that run as it starts when a job of ci.yml asks for more, whatever the job's if: says, so no release is tagged or published. Move each such job into a workflow of its own, such as .github/workflows/coverage.yml, and keep ci.yml's top-level permissions at contents: read (the template's ADR-0026, in docs/decisions/project-template/)."
}

# A workflow file's permissions: blocks: the workflow's own (Permissions) and each job's, with the workflow the job
# calls (Uses). A block is a hashtable of scope to level; read-all and write-all give every scope, as *. Permissions is
# $null where the workflow or the job sets none.
function Get-WorkflowPermission([string]$Path) {
    $workflow = [pscustomobject]@{ Permissions = $null; Jobs = [ordered]@{} }
    $inJobs = $false
    $jobIndent = -1
    $keyIndent = -1
    $job = $null
    $owner = $null
    $blockIndent = -1
    foreach ($line in Get-Content -LiteralPath $Path) {
        if ($line -notmatch '^(\s*)([\w-]+):\s*(.*?)\s*(?:#.*)?$') { continue }
        $indent, $key, $value = $Matches[1].Length, $Matches[2], $Matches[3].Trim('''', '"')
        if ($owner -and $indent -gt $blockIndent) { $owner.Permissions[$key] = $value; continue }
        $owner = $null
        if ($indent -eq 0) {
            $inJobs = $key -eq 'jobs'
            $jobIndent = -1
            if ($key -ne 'permissions') { continue }
            $target = $workflow
        }
        elseif (-not $inJobs) { continue }
        elseif ($jobIndent -lt 0 -or $indent -le $jobIndent) {
            $jobIndent = $indent
            $keyIndent = -1
            $job = [pscustomobject]@{ Permissions = $null; Uses = $null }
            $workflow.Jobs[$key] = $job
            continue
        }
        else {
            if ($keyIndent -lt 0) { $keyIndent = $indent }
            if ($indent -ne $keyIndent) { continue }
            if ($key -eq 'uses') { $job.Uses = $value; continue }
            if ($key -ne 'permissions') { continue }
            $target = $job
        }
        $target.Permissions = @{}
        if ($value -in 'read-all', 'write-all') { $target.Permissions['*'] = $value.Split('-')[0] }
        elseif ($value) {
            foreach ($pair in $value.Trim('{', '}', ' ') -split ',') {
                if ($pair -match '^\s*[''"]?([\w-]+)[''"]?\s*:\s*[''"]?(\w+)[''"]?\s*$') { $target.Permissions[$Matches[1]] = $Matches[2] }
            }
        }
        else { $owner = $target; $blockIndent = $indent }
    }
    $workflow
}

# A job that calls a workflow of this repository (uses: ./.github/workflows/<file>) has to grant each permission a job
# of that workflow asks for: GitHub checks every called job against its caller as the run starts, whatever the job's
# if: says, and refuses the whole run when one asks for more. A project-owned caller, such as a library's publish.yml,
# lacks a permission a template-owned workflow it calls starts asking for when the project skips the template's hunk
# that grants it. Get-CiPermissionNote covers tag-release.yml's call of ci.yml. A caller that sets no permissions, in
# the job or its workflow, gets the repository's default, which the update can't read, so it is left out.
function Get-CalledWorkflowPermissionNote {
    if (-not (Test-Path -LiteralPath .github/workflows -PathType Container)) { return }
    $rank = @{ none = 0; read = 1; write = 2 }
    $findings = foreach ($file in Get-ChildItem -LiteralPath .github/workflows -File | Where-Object { $_.Name -match '\.ya?ml$' } | Sort-Object Name) {
        $caller = Get-WorkflowPermission $file.FullName
        foreach ($jobName in $caller.Jobs.Keys) {
            $job = $caller.Jobs[$jobName]
            if ("$($job.Uses)" -cnotmatch '^\./\.github/workflows/([A-Za-z0-9_.-]+\.ya?ml)\z') { continue }
            $calledName = $Matches[1]
            if ($file.Name -eq 'tag-release.yml' -and $calledName -eq 'ci.yml') { continue }
            $calledPath = Join-Path $file.DirectoryName $calledName
            if (-not (Test-Path -LiteralPath $calledPath -PathType Leaf)) { continue }
            $granted = if ($null -ne $job.Permissions) { $job.Permissions } else { $caller.Permissions }
            if ($null -eq $granted) { continue }
            $called = Get-WorkflowPermission $calledPath
            $missing = [ordered]@{}
            foreach ($calledJob in $called.Jobs.Values) {
                $asked = if ($null -ne $calledJob.Permissions) { $calledJob.Permissions } else { $called.Permissions }
                if ($null -eq $asked) { continue }
                foreach ($scope in @($asked.Keys | Sort-Object)) {
                    $want = [int]$rank["$($asked[$scope])"]
                    $have = if ($scope -ne '*' -and $granted.ContainsKey($scope)) { [int]$rank["$($granted[$scope])"] } else { [int]$rank["$($granted['*'])"] }
                    if ($want -gt $have -and $want -gt [int]$rank["$($missing[$scope])"]) { $missing[$scope] = $asked[$scope] }
                }
            }
            if (-not $missing.Count) { continue }
            $list = @(foreach ($scope in $missing.Keys) { if ($scope -eq '*') { "$($missing[$scope])-all" } else { "${scope}: $($missing[$scope])" } }) -join ', '
            "  .github/workflows/$($file.Name), job ${jobName}: add $list for .github/workflows/$calledName"
        }
    }
    if (-not $findings) { return }
    ''
    'These jobs call a workflow of this repository and grant it less than its jobs ask for. GitHub checks every job of a called workflow against its caller''s permissions as the run starts, whatever the job''s if: says, and refuses the whole run when one asks for more, so none of its jobs runs. Add each permission named to the calling job''s permissions: block, or to its workflow''s top-level permissions: when the job has none. Where the template''s change to the caller is shown above, the hunk that grants it is required, not optional:'
    $findings
}

# Calls the host's API and returns the HTTP status and the body. The status comes from the response's own status line
# (--include), never from the CLI's wording, and stderr stays out of the body, so a warning can't spoil the JSON. A call
# that got no response at all (no network, no login) has no status.
# A deliberate copy of the template's Get-PlanState.ps1 function, not shared code: this script runs on its own,
# from an older template's copy. Change both together; tests/Test-UpdateNotes.ps1 keeps the two equal.
function Invoke-HostApi([string]$Cli, [string]$Path) {
    $lines = @(& $Cli api --include $Path 2>$null)
    $status = $null
    if ($lines.Count -and $lines[0] -cmatch '^HTTP/\S+\s+([0-9]{3})\b') { $status = [int]$Matches[1] }
    $blank = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if (-not $lines[$i].Trim()) { $blank = $i; break } }
    $body = if ($blank -ge 0 -and $blank -lt $lines.Count - 1) { $lines[($blank + 1)..($lines.Count - 1)] -join "`n" } else { '' }
    [pscustomobject]@{ Status = $status; Body = $body }
}

# What GitHub answers for the rulesets of the repository Owner/Name: 'readable' when it lists them; 'refused' for HTTP
# 403 with a message that asks to upgrade, as for a private repository on GitHub Free (the template's ADR-0056), the
# answer .template/Get-PlanState.ps1 reads as merge=unenforceable, where no ruleset can require an approval (the
# template's ADR-0064); and 'unknown' for any other answer, no answer, no repository or no gh.
function Get-RulesetAnswer([string]$Repository) {
    if (-not $Repository -or -not (Get-Command gh -ErrorAction SilentlyContinue)) { return 'unknown' }
    try { $rulesets = Invoke-HostApi gh "repos/$Repository/rulesets" }
    catch { return 'unknown' }
    if ($rulesets.Status -eq 200) { return 'readable' }
    # A body that isn't JSON is no refusal.
    $message = try { "$(($rulesets.Body | ConvertFrom-Json -ErrorAction Stop).message)" } catch { '' }
    if ($rulesets.Status -eq 403 -and $message -like '*Upgrade to GitHub*') { 'refused' } else { 'unknown' }
}

# NCode Review approves a clean pull request only with approve: true, and from NCodeGroup/code-review v1.5.0 on submits
# the approval as the NCode Review Approver, which meets a required approval, when approver-private-key is passed;
# code-review.yml and AGENTS.md are project-owned, so the update can only say what they still lack (the template's
# ADR-0022 and ADR-0036). It says nothing where GitHub refuses the repository's rulesets (Get-RulesetAnswer): no
# ruleset can require the approval there, and a person merges every pull request. Where GitHub gives no answer, it says
# that such a repository changes nothing. It asks GitHub only when the setup lacks something, and says what to do about
# each thing it lacks, never about what the project has.
function Get-CodeReviewNote([string]$Repository) {
    $workflow = '.github/workflows/code-review.yml'
    if (-not (Test-Path -LiteralPath $workflow -PathType Leaf)) { return }
    $text = Get-Content -LiteralPath $workflow -Raw
    $versions = @(foreach ($m in [regex]::Matches($text, '(?im)^\s*(?:-\s+)?uses:\s*[''"]?NCodeGroup/code-review(?:/[\w./-]+)?@([^\s''"#]+)[''"]?[ \t]*(?:#[ \t]*(\S+))?')) {
        if ($m.Groups[2].Success -and $m.Groups[2].Value -match '^v?([0-9]+\.[0-9]+\.[0-9]+)\z') { [version]$Matches[1] }
        elseif ($m.Groups[1].Value -match '^v?([0-9]+\.[0-9]+\.[0-9]+)\z') { [version]$Matches[1] }
    })
    $findings = [Collections.Generic.List[string]]::new()
    $edits = [Collections.Generic.List[string]]::new()
    if ($versions.Count) {
        $lowest = @($versions | Sort-Object)[0]
        if ($lowest -lt [version]'1.5.0') {
            $findings.Add(".github/workflows/code-review.yml pins NCodeGroup/code-review v$lowest")
            $edits.Add('pin v1.5.0 or later')
        }
    }
    $noApprove = $text -notmatch '(?m)^[ \t]+approve:[ \t]*["'']?true["'']?[ \t]*(?:#[^\r\n]*)?\r?$'
    $noKey = $text -notmatch '(?m)^[ \t]+approver-private-key:[ \t]*(?:"[^"\r\n]+"|''[^''\r\n]+''|[^\s#"''])'
    if ($noApprove) { $findings.Add('.github/workflows/code-review.yml passes no approve: true') }
    elseif ($noKey) { $findings.Add('.github/workflows/code-review.yml has no approver-private-key input') }
    $inputs = @(if ($noApprove) { 'approve: true' }) + @(if ($noKey) { 'approver-private-key: ${{ secrets.NCODE_REVIEW_APPROVER_PRIVATE_KEY }}' })
    if ($inputs.Count) { $edits.Add("pass $($inputs -join ' and ') in the review job") }
    $actions = [Collections.Generic.List[string]]::new()
    if ($edits.Count) { $actions.Add("in .github/workflows/code-review.yml, $($edits -join ' and '), as the template's code-review.yml does") }
    if ($noKey) { $actions.Add("store the approver's key in the code-review environment with tools/Enable-CodeReview.ps1 -ApproverPrivateKeyPath from NCodeGroup/code-review") }
    if (Test-Path -LiteralPath AGENTS.md) {
        $draft = $null
        $merge = $null
        $inLanding = $false
        foreach ($line in Get-Content -LiteralPath AGENTS.md) {
            if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
            if ($inLanding -and $line -match '^## ') { break }
            if ($inLanding -and $line -match '^- draft:\s*`?([^`\s]+)`?\s*$') { $draft = $Matches[1] }
            if ($inLanding -and $line -match '^- merge:\s*`?([^`\s]+)`?\s*$') { $merge = $Matches[1] }
        }
        # Under merge: auto an agent marks a clean pull request ready, so a draft holds no maintainer's review back.
        if ($draft -ne 'yes' -and $merge -ne 'auto') {
            $findings.Add($(if ($null -eq $draft) { 'AGENTS.md''s Landing section has no draft line' } else { "AGENTS.md's Landing section says draft: $draft" }))
            $actions.Add("set - draft: yes in AGENTS.md's Landing section, so a pull request opens as a draft and marking it ready is the maintainer's review")
        }
    }
    if (-not $findings.Count) { return }
    if ($edits.Count) { $actions.Add("then run the template's tools/Set-RepositoryBaseline.ps1 again, so the default branch dismisses stale approvals and requires one approval, of the last push, where the approver is set up or a second person has write access") }
    $answer = Get-RulesetAnswer $Repository
    if ($answer -eq 'refused') { return }
    $fix = if ($answer -eq 'readable') { 'To fix it, ' } else { "This update couldn't read whether the repository can have rulesets. Where it is a private repository on GitHub Free, no ruleset can require the approval, so change nothing: a person merges every pull request there (the template's ADR-0056). Otherwise, to fix it, " }
    ''
    "NCode Review approves a clean pull request only with approve: true, and from NCodeGroup/code-review v1.5.0 on, given approver-private-key, submits the approval as the NCode Review Approver, an app that can write, so the approval meets a required approval (the template's ADR-0022, ADR-0034 and ADR-0036, in docs/decisions/project-template/): $($findings -join '; '). $fix$($actions -join '; ')."
}

# Nerdbank.GitVersioning, which version.json turns on (the template's ADR-0138), fails a build on a shallow clone and
# ignores -p:Version: name each job of the project's own workflows, other than publish.yml, which has its own check,
# that builds, packs, tests without --no-build or pushes packages in a shallow actions/checkout's folder, by the step's
# working-directory: or the job's or workflow's defaults:, or with a -p:Version argument.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-GitVersioningWorkflowNote {
    if (-not (Test-Path -LiteralPath version.json) -or -not (Test-Path -LiteralPath .github/workflows -PathType Container)) { return }
    $findings = [Collections.Generic.List[string]]::new()
    # A folder as the workspace-relative path actions/checkout's path: or a working-directory: names it: '' for the
    # workspace, $null for one this check can't place.
    $folderOf = {
        param([string]$Value)
        $v = ($Value -replace '\s+#.*$', '').Trim().Trim('''', '"').Trim()
        $v = $v -replace '^\$\{\{\s*github\.workspace\s*\}\}/?', '' -replace '^(?:\./)+', '' -replace '/+$', ''
        if ($v -eq '.') { $v = '' }
        if ($v -match '\$\{\{|^/|^[A-Za-z]:|(?:^|/)\.\.(?:/|$)') { return $null }
        $v
    }
    # The first capture of Pattern in Lines, or $null when no line matches.
    $valueIn = { param([string[]]$Lines, [string]$Pattern) foreach ($l in $Lines) { if ($l -match $Pattern) { return $Matches[1] } } }
    $isBuild = { param([string]$Line) $Line -match '(?i)\bdotnet\s+(?:build|pack)\b' -or ($Line -match '(?i)\bdotnet\s+test\b' -and $Line -notmatch '--no-build') -or $Line -match '(?i)\bnuget(?:\.exe)?\s+push\b' }
    foreach ($file in @(Get-ChildItem -LiteralPath .github/workflows -File | Where-Object { $_.Name -match '\.ya?ml$' -and $_.Name -ne 'publish.yml' } | Sort-Object Name)) {
        # The lines of each job under the top-level jobs: key, by job name, and the lines of the top-level defaults:
        # key.
        $jobs = [ordered]@{}
        $defaults = [Collections.Generic.List[string]]::new()
        $inJobs = $false
        $inDefaults = $false
        $jobIndent = -1
        $current = $null
        foreach ($line in Get-Content -LiteralPath $file.FullName) {
            if ($line -match '^\s*(#.*)?$') { continue }
            $indent = $line.Length - $line.TrimStart().Length
            if ($indent -eq 0) { $inJobs = $line -match '^jobs:\s*(#.*)?$'; $inDefaults = $line -match '^defaults:\s*(#.*)?$'; $jobIndent = -1; $current = $null; continue }
            if ($inDefaults) { $defaults.Add($line); continue }
            if (-not $inJobs) { continue }
            if ($jobIndent -lt 0) { $jobIndent = $indent }
            if ($indent -eq $jobIndent -and $line -match '^\s*([\w-]+):') {
                $current = $Matches[1]
                $jobs[$current] = [Collections.Generic.List[string]]::new()
                continue
            }
            if ($current) { $jobs[$current].Add($line) }
        }
        $workflowDefault = & $valueIn $defaults '^\s*working-directory:\s*(.*)$'
        foreach ($name in $jobs.Keys) {
            $lines = @($jobs[$name])
            if (-not @($lines | Where-Object { & $isBuild $_ }).Count) { continue }
            $stepAt = {
                param([int]$At)
                # The step starts at the nearest line at or above that starts a list item, and ends before the next one
                # no deeper.
                $start = $At
                while ($start -ge 0 -and $lines[$start] -notmatch '^\s*-\s') { $start-- }
                if ($start -lt 0) { $start = $At }
                $startIndent = $lines[$start].Length - $lines[$start].TrimStart().Length
                $end = $lines.Count
                for ($j = $start + 1; $j -lt $lines.Count; $j++) {
                    if ($lines[$j] -match '^\s*-\s' -and ($lines[$j].Length - $lines[$j].TrimStart().Length) -le $startIndent) { $end = $j; break }
                }
                $lines[$start..($end - 1)]
            }
            # The job's own defaults: working-directory, else the workflow's.
            $keyIndent = $lines[0].Length - $lines[0].TrimStart().Length
            $jobDefaults = [Collections.Generic.List[string]]::new()
            $inJobDefaults = $false
            foreach ($l in $lines) {
                $lineIndent = $l.Length - $l.TrimStart().Length
                if ($lineIndent -le $keyIndent) { $inJobDefaults = $l -match '^\s*defaults:\s*(#.*)?$'; continue }
                if ($inJobDefaults) { $jobDefaults.Add($l) }
            }
            $jobDefault = & $valueIn $jobDefaults '^\s*working-directory:\s*(.*)$'
            if ($null -eq $jobDefault) { $jobDefault = $workflowDefault }
            $checkouts = @(for ($i = 0; $i -lt $lines.Count; $i++) {
                if ($lines[$i] -notmatch '\buses:\s*[''"]?actions/checkout@') { continue }
                $step = @(& $stepAt $i)
                [pscustomobject]@{ Step = $step; Folder = (& $folderOf "$(& $valueIn $step '(?:^\s*(?:-\s+)?|[{,]\s*)path:\s*([^,}]+)')"); Used = $false }
            })
            # Each build step uses the checkout whose folder holds its working directory most closely. When a folder
            # can't be placed, or no checkout holds a build's working directory, every checkout of the job counts as
            # used.
            $everyCheckout = @($checkouts | Where-Object { $null -eq $_.Folder }).Count -gt 0
            for ($i = 0; $i -lt $lines.Count -and -not $everyCheckout; $i++) {
                if (-not (& $isBuild $lines[$i])) { continue }
                $value = & $valueIn @(& $stepAt $i) '^\s*(?:-\s+)?working-directory:\s*(.*)$'
                if ($null -eq $value) { $value = $jobDefault }
                $folder = & $folderOf "$value"
                if ($null -eq $folder) { $everyCheckout = $true; break }
                $holder = @($checkouts | Where-Object { $_.Folder -eq '' -or $folder -eq $_.Folder -or $folder.StartsWith("$($_.Folder)/") } | Sort-Object { $_.Folder.Length } -Descending)
                if ($holder.Count) { $holder[0].Used = $true } else { $everyCheckout = $true }
            }
            foreach ($checkout in $checkouts) {
                if (-not ($everyCheckout -or $checkout.Used)) { continue }
                if (-not @($checkout.Step | Where-Object { $_ -match '(?<![\w-])fetch-depth:\s*[''"]?0[''"]?(?![\w.])' }).Count) {
                    $findings.Add(".github/workflows/$($file.Name), job ${name}: actions/checkout$(if ($checkout.Folder) { " (path: $($checkout.Folder))" }) without fetch-depth: 0")
                }
            }
            foreach ($m in [regex]::Matches(($lines -join "`n"), '(?i)(?<![\w-])[-/]p(?:roperty)?:Version=\S+')) {
                $findings.Add(".github/workflows/$($file.Name), job ${name}: $($m.Value)")
            }
        }
    }
    if (-not $findings.Count) { return }
    ''
    'These workflows build with Nerdbank.GitVersioning, which version.json turns on (the template''s ADR-0138, in docs/decisions/project-template/):'
    foreach ($finding in $findings) { "  - $finding" }
    'Nerdbank.GitVersioning fails the build on a shallow clone ("Shallow clone lacks the objects required to calculate version height"), which actions/checkout makes unless fetch-depth is 0, and it ignores -p:Version, so a release would carry version.json''s version, not the tag''s. Set fetch-depth: 0 on each actions/checkout step named, drop each -p:Version, and build a release with -p:PublicRelease=true, as the publish.yml the project template gives a .NET library on GitHub does.'
}

# Render the template at a version into a folder with the project's answers;
# false, with a warning that says why, when Copier can't. An older version can refuse a value -Data gives that its
# question didn't take yet, such as a list of charts (#752): with -AllowAnswerFallback, which only the renders of the
# project's own version pass, it is then rendered once more with the answers the project recorded before the update,
# without the values -Data gave, and the warning says so.
function Invoke-TemplateRender([string]$Version, [string]$Folder, [switch]$AllowAnswerFallback) {
    $failure = $null
    foreach ($fallback in $false, $true) {
        $given = $Data; $answers = Join-Path $project '.copier-answers.yml'
        if ($fallback) {
            $dropped = @($requestedData | Where-Object { $_ -and $Data.ContainsKey($_) })
            if (-not $AllowAnswerFallback -or -not $dropped.Count -or -not $answersBefore -or -not (Test-Path -LiteralPath $answersBefore)) { break }
            $given = @{} + $Data; foreach ($k in $dropped) { $given.Remove($k) }; $answers = $answersBefore
            if (Test-Path -LiteralPath $Folder) { Remove-Item -LiteralPath $Folder -Recurse -Force }
        }
        $renderArgs = @('copy', '--defaults', '--quiet', '--vcs-ref', $Version, '--data-file', $answers)
        foreach ($k in $given.Keys) { $renderArgs += '--data', "$k=$(ConvertTo-CopierValue $given[$k])" }
        if (-not $given.ContainsKey('pre_release')) { $renderArgs += '--data', "pre_release=$(Get-PreReleaseAnswer)" }
        $renderArgs += @(Get-OptInData $given)
        $renderArgs += @(Get-LicenseData $given)
        $copierOutput = [Collections.Generic.List[string]]::new()
        try {
            Invoke-Copier @renderArgs $TemplateClone $Folder | ForEach-Object { $copierOutput.Add("$_") }
            if ($fallback) { Write-Warning "Template $Version refused a value this run's -Data gives ($($dropped -join ', ')), which that version doesn't take, so the update rendered it with the answers this project recorded before the update in their place: the template's changes it shows can also show what those answers change." }
            return $true
        }
        catch { if (-not $failure) { $failure = (@("Copier couldn't render template $Version with this project's answers: $_") + $copierOutput) -join "`n" } }
    }
    Write-Warning $failure
    $false
}

function Get-Answer([string]$Key) {
    $match = Select-String -LiteralPath .copier-answers.yml -Pattern "^${Key}:\s*(.+?)\s*$" | Select-Object -First 1
    if ($match) { $match.Matches[0].Groups[1].Value.Trim("'", '"') }
}

# A list answer from .copier-answers.yml, which Copier writes as "key:" and then one "- item" line each.
function Get-AnswerList([string]$Key) {
    $inList = $false
    foreach ($line in Get-Content -LiteralPath .copier-answers.yml) {
        if ($line -match "^${Key}:\s*$") { $inList = $true; continue }
        if ($inList -and $line -match '^\s*-\s+(.+?)\s*$') { $Matches[1].Trim("'", '"') }
        elseif ($inList) { break }
    }
}

# A file list from the template's copier.yml at a version, or at the clone's HEAD when that version isn't in it.
function Get-TemplateList([string]$Repo, [string]$Version, [string]$Key) {
    $yaml = git -C $Repo show "${Version}:copier.yml" 2>$null
    if ($LASTEXITCODE) { $yaml = git -C $Repo show HEAD:copier.yml }
    $inList = $false
    foreach ($line in $yaml) {
        if ($line -match "^${Key}:") { $inList = $true; continue }
        if ($inList -and $line -match '^\s+-\s+(.+?)\s*$') { $Matches[1].Trim("'", '"') }
        elseif ($inList -and $line -match '^\S') { break }
    }
}

# Whether a project file matches one of Copier's file patterns, which Copier reads like .gitignore. A pattern with a /
# names the file from the project root, and one without names a file of that name in any folder.
function Test-CopierPattern([string]$File, [string[]]$Pattern) {
    foreach ($p in $Pattern) {
        if ($p.Contains('/')) { if ($File -ceq $p.TrimStart('/')) { return $true } }
        elseif (($File -split '/')[-1] -ceq $p) { return $true }
    }
    $false
}

# A template source's name as in a project: without template/, each Jinja tag and the .jinja suffix.
function ConvertTo-ProjectName([string]$Source) {
    $Source -replace '^template/' -replace ('\{' + '%.*?%' + '\}') -replace '\.jinja$'
}

# Whether a project can own a file the template renders: any but the update's own files. tests/Test-Adoption.ps1 checks
# that Get-OwnableFile in tools/adopt/Adoption.psm1 follows the same rule.
function Test-OwnableName([string]$Name) {
    $Name -notmatch '^\.template/' -and -not $Name.Contains('{') -and $Name -notin '.copier-answers.yml', '.template-version'
}

# The files the template renders at a version, named as in a project. A file whose name holds a condition is listed
# whatever the answers.
function Get-RenderedFile([string]$Repo, [string]$Version) {
    foreach ($source in git -C $Repo ls-tree -r --name-only $Version -- template/) { ConvertTo-ProjectName $source }
}

# The newest version tag, as Copier picks it: v1.2.3 or 1.2.3, prereleases ignored.
function Get-NewestTag([string]$Repo) {
    git -C $Repo tag --list | Where-Object { $_ -match '^v?[0-9]+(\.[0-9]+){0,3}\z' } |
        Sort-Object { $v = $_ -replace '^v'; if ($v -notmatch '\.') { $v += '.0' }; [version]$v } | Select-Object -Last 1
}

# Whether Windows can hold a file or folder name, by the rules tests/Test-WindowsFileNames.ps1 checks this repository's
# paths with; change both together.
function Test-WindowsName([string]$Name) {
    $Name -notmatch '[\x00-\x1F<>:"|?*\\]' -and $Name -notmatch '^(?i:CON|PRN|AUX|NUL|COM[0-9\xB9\xB2\xB3]|LPT[0-9\xB9\xB2\xB3]|CONIN\$|CONOUT\$)(\..*)?$' -and $Name -notmatch '[. ]$'
}

# The first path of the template at a version that Git for Windows refuses to check out, or nothing.
function Get-WindowsCheckoutProblem([string]$Repo, [string]$Version) {
    $listing = (git -C $Repo ls-tree -r -z --name-only $Version 2>$null) -join "`n"
    if ($LASTEXITCODE) { return }
    foreach ($path in $listing -split "`0" | Where-Object { $_ }) {
        if (@($path -split '/' | Where-Object { -not (Test-WindowsName $_) }).Count) { return $path }
    }
}

function Get-Change {
    foreach ($line in git status --porcelain --untracked-files=all) {
        $code = $line.Substring(0, 2)
        $file = $line.Substring(3)
        if ($file -eq '.copier-answers.yml') { continue }
        $kind = if ($code -match 'U' -or $code -in 'AA', 'DD') { 'conflict' }
        elseif ($code -eq '??' -or $code[0] -eq 'A') { 'added' }
        elseif ($code -match 'D') { 'deleted' }
        elseif ($code -match 'R') { 'renamed' }
        else { 'modified' }
        [pscustomobject]@{ Kind = $kind; File = $file }
    }
}

# Stage the files the update added, by name from a list file, so a long list can't overflow Windows' command line. Git
# leaves out every ignored path, and with the copy of the project's .gitignore in info/exclude also one the project
# ignored when the update started, so a folder only the project's own rules ignore, such as node_modules/, is never
# staged.
function Add-NewFile([string]$Folder) {
    $new = @((git -c core.quotePath=false ls-files -z --others --exclude-standard) -split "`0" | Where-Object { $_ })
    if (-not $new) { return }
    New-Item -ItemType Directory -Force $Folder | Out-Null
    $list = Join-Path $Folder 'new-files.txt'
    [IO.File]::WriteAllText($list, ($new -join "`0"), [Text.UTF8Encoding]::new($false))
    git --literal-pathspecs add --pathspec-from-file=$list --pathspec-file-nul
    if ($LASTEXITCODE) { throw 'Staging the files the update added failed.' }
}

# Stage the update's changes to tracked files, deletions included, and the files it added (Add-NewFile); never git
# add -A.
function Add-UpdateChange([string]$Folder) {
    git add -u
    if ($LASTEXITCODE) { throw 'Staging the update failed.' }
    Add-NewFile $Folder
}

# True when the project's file already has a hunk of the template's change: the hunk applies to it in reverse.
function Test-HunkApplied([string]$File, [string[]]$Hunk, [string]$Folder) {
    $patch = Join-Path $Folder 'hunk.patch'
    [IO.File]::WriteAllText($patch, ((@("--- a/$File", "+++ b/$File") + $Hunk) -join "`n") + "`n", [Text.UTF8Encoding]::new($false))
    git apply --check --reverse -- $patch 2>$null
    -not $LASTEXITCODE
}

# True when the project's file holds what a hunk of the template's change brings, in another order or place, as after
# the project made the same change by hand: it has each line the hunk adds at least as often as $Rendered, the
# template's new file, and each line it removes no more often. A line the hunk both adds and removes doesn't count, nor
# does an empty one; a hunk with no other line, or a missing file, gives false.
function Test-HunkHeld([string]$File, [string[]]$Hunk, [string]$Rendered) {
    $paths = (Join-Path $project $File), $Rendered
    if (@($paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }).Count -lt 2) { return $false }
    $counts = foreach ($path in $paths) {
        $count = [hashtable]::new([StringComparer]::Ordinal)
        foreach ($line in [IO.File]::ReadAllLines($path)) { $count[$line.TrimEnd()] = 1 + $count[$line.TrimEnd()] }
        $count
    }
    $net = [hashtable]::new([StringComparer]::Ordinal)
    foreach ($line in $Hunk | Where-Object { $_ -match '^[+-].*\S' -and $_.Substring(1).Trim() }) {
        $text = $line.Substring(1).TrimEnd()
        $net[$text] += $(if ($line[0] -eq '+') { 1 } else { -1 })
    }
    $changed = @($net.Keys | Where-Object { $net[$_] })
    if (-not $changed) { return $false }
    foreach ($text in $changed) {
        $has = [int]$counts[0][$text]
        $template = [int]$counts[1][$text]
        if ($net[$text] -gt 0 ? $has -lt $template : $has -gt $template) { return $false }
    }
    $true
}

# A hunk of the template's change as the update's notice shows it: nothing when the project's file already has it, the
# hunk under a line that says so when the file holds its lines in another order or place, and else the hunk alone.
function Get-UnheldHunk([string]$File, [string[]]$Hunk, [string]$Folder, [string]$Rendered) {
    if (Test-HunkApplied $File $Hunk $Folder) { return }
    if (Test-HunkHeld $File $Hunk $Rendered) { '(by a count of its lines, the file already holds this hunk''s change in another order or place: compare it before you copy)' }
    $Hunk
}

# The fraction of the project file's distinct, trimmed, non-blank lines that the template's file also has; 1 for a file
# with none.
function Get-SharedLineFraction([string]$Project, [string]$Template) {
    $templateLines = [Collections.Generic.HashSet[string]]::new([string[]]@($Template -split '\r?\n' | ForEach-Object Trim | Where-Object { $_ }))
    $projectLines = @($Project -split '\r?\n' | ForEach-Object Trim | Where-Object { $_ } | Select-Object -Unique)
    if (-not $projectLines.Count) { return 1.0 }
    [double]@($projectLines | Where-Object { $templateLines.Contains($_) }).Count / $projectLines.Count
}

# The files, of those given, that share less than half their lines with the template's render of them in $Folder,
# leaving out the lines an adopted file keeps under its "# Kept from" comment.
function Get-RewrittenFile([string[]]$Files, [string]$Folder) {
    foreach ($file in $Files) {
        $rendered = Join-Path $Folder $file
        if (-not (Test-Path -LiteralPath $rendered -PathType Leaf)) { continue }
        $text = [regex]::Split([IO.File]::ReadAllText((Join-Path $project $file)), "(?m)^# Kept from this repository's own \S+ when it adopted the project template\r?$")[0]
        if ((Get-SharedLineFraction $text ([IO.File]::ReadAllText($rendered))) -lt 0.5) { $file }
    }
}

# True when the update keeps every line the project changed in a template-owned file (#488): each line its copy at
# $Head adds to the current version's render in $ResetCommit is in the file the update left at least as often as in
# that copy, and each line it removes is there no more often. Lines are matched by text and count, not position. A
# binary file, or a change with no changed line, isn't kept.
function Test-EditKept([string]$File, [string]$ResetCommit, [string]$Head) {
    $diff = @(git -c core.quotePath=false diff --no-color --no-ext-diff --no-renames -U0 $ResetCommit $Head -- $File)
    if ($LASTEXITCODE) { return $false }
    $path = Join-Path $project $File
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $false }
    $added = [Collections.Generic.HashSet[string]]::new()
    $removed = [Collections.Generic.HashSet[string]]::new()
    $inHunk = $false
    foreach ($line in $diff) {
        if ($line.StartsWith('@@')) { $inHunk = $true; continue }
        if (-not $inHunk) { if ($line.StartsWith('Binary files ')) { return $false }; continue }
        if ($line.StartsWith('+')) { $null = $added.Add($line.Substring(1).TrimEnd("`r")) }
        elseif ($line.StartsWith('-')) { $null = $removed.Add($line.Substring(1).TrimEnd("`r")) }
    }
    if (-not ($added.Count + $removed.Count)) { return $false }
    $copy = @(git show "${Head}:$File")
    if ($LASTEXITCODE) { return $false }
    $was = [Collections.Generic.Dictionary[string, int]]::new([StringComparer]::Ordinal)
    foreach ($line in $copy) { $was[$line.TrimEnd("`r")]++ }
    $now = [Collections.Generic.Dictionary[string, int]]::new([StringComparer]::Ordinal)
    foreach ($line in @(Get-Content -LiteralPath $path)) { $now[$line]++ }
    foreach ($text in $added) { if ([int]$now[$text] -lt [int]$was[$text]) { return $false } }
    foreach ($text in $removed) { if ([int]$now[$text] -gt [int]$was[$text]) { return $false } }
    $true
}

# Writes back each action pin of a template-owned file that the project moved past the new version's pin of that action,
# such as a Dependabot bump the template hasn't made yet (#495), so the update never downgrades it. Leaves a file Git
# lists as conflicted as it is, and throws, naming the file, when Git can't read its state or the project's changes to
# it. Returns File, Action, Kept and Template, once per action written back, in the order the file pins them.
function Restore-NewerPin([string]$File, [string]$ResetCommit, [string]$Head) {
    $pin = '^(?<lead>[ \t]*(?:-[ \t]+)?uses:[ \t]*)(?<action>[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+)@(?<sha>[0-9a-fA-F]{40})(?<gap>[ \t]+#[ \t]*)(?<version>v?[0-9]+(?:\.[0-9]+){0,3})[ \t]*\z'
    $unmerged = @(git -c core.quotePath=false ls-files --unmerged -- $File)
    if ($LASTEXITCODE) { throw "Reading whether $File has a conflict failed." }
    if ($unmerged) { return }
    $diff = @(git -c core.quotePath=false diff --no-color --no-ext-diff --no-renames -U0 $ResetCommit $Head -- $File)
    if ($LASTEXITCODE) { throw "Reading this project's changes to $File failed." }
    $path = Join-Path $project $File
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return }
    $ours = @{}
    $inHunk = $false
    foreach ($line in $diff) {
        if ($line.StartsWith('@@')) { $inHunk = $true; continue }
        if (-not $inHunk -or -not $line.StartsWith('+')) { continue }
        if ($line.Substring(1).TrimEnd("`r") -match $pin) {
            $entry = "$($Matches['sha']) $($Matches['version'])"
            if (-not $ours.ContainsKey($Matches['action'])) { $ours[$Matches['action']] = [Collections.Generic.List[string]]::new() }
            if (-not $ours[$Matches['action']].Contains($entry)) { $ours[$Matches['action']].Add($entry) }
        }
    }
    if (-not $ours.Count) { return }
    $parse = {
        param([string]$Text)
        $number = $Text.TrimStart('v')
        if (-not $number.Contains('.')) { $number += '.0' }
        $parsed = $null
        if ([version]::TryParse($number, [ref]$parsed)) { $parsed }
    }
    $pieces = @([IO.File]::ReadAllText($path) -split '(?<=\n)')
    $recorded = [ordered]@{}
    $changed = $false
    for ($i = 0; $i -lt $pieces.Count; $i++) {
        $piece = $pieces[$i]
        $eol = if ($piece -match '\r?\n\z') { $Matches[0] } else { '' }
        $body = $piece.Substring(0, $piece.Length - $eol.Length)
        if ($body -notmatch $pin) { continue }
        $lead = $Matches['lead']; $action = $Matches['action']; $gap = $Matches['gap']; $version = $Matches['version']
        if (-not $ours.ContainsKey($action) -or $ours[$action].Count -ne 1) { continue }
        $sha, $ourVersion = $ours[$action][0] -split ' '
        $ourParsed = & $parse $ourVersion
        $lineParsed = & $parse $version
        if (-not $ourParsed -or -not $lineParsed -or $ourParsed -le $lineParsed) { continue }
        $pieces[$i] = "$lead$action@$sha$gap$ourVersion$eol"
        $changed = $true
        if (-not $recorded.Contains($action)) { $recorded[$action] = [pscustomobject]@{ File = $File; Action = $action; Kept = $ourVersion; Template = $version } }
    }
    if ($changed) { [IO.File]::WriteAllText($path, -join $pieces) }
    $recorded.Values
}

# How to run the template's .githooks in this clone: HooksPath when core.hooksPath can point at it, otherwise the
# Note to warn with. A hooks path turns off the hooks in .git/hooks.
# A hooks path the clone already has, from any Git config, is never changed: one that names a .githooks folder holding
# pre-push runs the template's hooks; one that names a .githooks folder that doesn't exist, or holds no pre-push, runs
# no pre-push hook and gets a note saying so; and any other, such as husky's or a global hooks folder, gets a note
# naming the command to run.
# With "- protect: hook" in AGENTS.md's Landing section, it also says how to run .githooks/pre-push until something
# does.
# This is a deliberate copy of Get-GitHooksSetup in the template's tools/adopt/Adoption.psm1, not shared code: this
# script runs on its own, from an older template's copy. Change both together, or Update and Adopt can decide
# differently for the same clone; tests/Test-GitHooks.ps1 runs both copies through the same cases.
function Get-GitHooksSetup {
    $config = '.pre-commit-config.yaml'
    $hooksDir = git rev-parse --path-format=absolute --git-path hooks
    $hooksRel = git rev-parse --git-path hooks
    $ownHooks = @(Get-ChildItem -LiteralPath $hooksDir -File -ErrorAction SilentlyContinue | Where-Object Extension -NE '.sample')
    $preCommit = (Test-Path -LiteralPath $config) -or [bool]($ownHooks | Select-String -SimpleMatch 'File generated by pre-commit' -List)

    # The value of the "- protect:" line in AGENTS.md's Landing section, when it has one.
    $protect = $null
    if (Test-Path -LiteralPath AGENTS.md) {
        $inLanding = $false
        foreach ($line in Get-Content -LiteralPath AGENTS.md) {
            if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
            if ($inLanding -and $line -match '^## ') { break }
            if ($inLanding -and $line -match '^- protect:\s*(\S+)') { $protect = $Matches[1]; break }
        }
    }

    $current = git config --get core.hooksPath
    if ($current) {
        $push = if ($protect -eq 'hook') { ' as AGENTS.md''s Landing section says (protect: hook)' } else { ' when AGENTS.md''s Landing section says protect: hook' }
        if ((Split-Path -Leaf $current.TrimEnd('\', '/')) -eq '.githooks') {
            # Git reads a relative hooks path from the root of the working tree.
            $namedFolder = "$(git config --type=path --get core.hooksPath)".TrimEnd('\', '/')
            if (-not [IO.Path]::IsPathRooted($namedFolder)) { $namedFolder = Join-Path (git rev-parse --show-toplevel) $namedFolder }
            if (Test-Path -LiteralPath (Join-Path $namedFolder 'pre-push') -PathType Leaf) { return [pscustomobject]@{ HooksPath = $false; Note = $null } }
            $gap = if (Test-Path -LiteralPath $namedFolder -PathType Container) { 'holds no pre-push' } else { "doesn't exist" }
            return [pscustomobject]@{ HooksPath = $false; Note = "Git hooks: .githooks not enabled. core.hooksPath is $current (git config --show-origin core.hooksPath says where it's set), a folder that $gap, so Git runs no pre-push hook from it: .githooks/pre-push, which refuses a push to the default branch$push, never runs. To run the repository's hooks, run: git config core.hooksPath .githooks" }
        }
        return [pscustomobject]@{ HooksPath = $false; Note = "Git hooks: .githooks not enabled. core.hooksPath is already $current (git config --show-origin core.hooksPath says where it's set), so Git never runs .githooks/pre-push, which refuses a push to the default branch$push. To run both, call .githooks/pre-push from $current/pre-push. To run the template's hooks instead, run: git config core.hooksPath .githooks" }
    }

    # True when the clone's pre-push hook, or the pre-push.legacy that pre-commit runs first, calls .githooks/pre-push.
    $pushRuns = $false
    foreach ($name in 'pre-push', 'pre-push.legacy') {
        $file = Join-Path $hooksDir $name
        if ((Test-Path -LiteralPath $file) -and (Select-String -LiteralPath $file -SimpleMatch '.githooks/pre-push' -Quiet)) { $pushRuns = $true }
    }

    $parts = @()
    if (-not $preCommit -and $ownHooks) {
        $parts += "Git hooks: .githooks not enabled. This clone has hooks of its own in .git/hooks ($(($ownHooks | ForEach-Object Name) -join ', ')), and core.hooksPath would turn them off. To run both, call .githooks/pre-push from your pre-push hook, or move your hooks into .githooks and run: git config core.hooksPath .githooks"
    }
    if (($preCommit -or $ownHooks) -and $protect -eq 'hook' -and -not $pushRuns) {
        $pushHook = Join-Path $hooksDir 'pre-push'
        $lead = 'Git hooks: AGENTS.md''s Landing section says protect: hook, but nothing runs .githooks/pre-push in this clone.'
        if ((Test-Path -LiteralPath $pushHook) -and -not (Select-String -LiteralPath $pushHook -SimpleMatch 'File generated by pre-commit' -Quiet)) {
            $parts += "$lead Call .githooks/pre-push from $hooksRel/pre-push with the same arguments and standard input, and refuse the push when it fails."
        }
        elseif ((Test-Path -LiteralPath $pushHook) -and (Test-Path -LiteralPath (Join-Path $hooksDir 'pre-push.legacy'))) {
            # pre-commit moved a hook of the clone's own aside as pre-push.legacy, so the wrapper must not replace it.
            $parts += "$lead Call .githooks/pre-push from $hooksRel/pre-push.legacy with the same arguments and standard input, and refuse the push when it fails."
        }
        else {
            $legacy = Test-Path -LiteralPath $pushHook
            $target = if ($legacy) { "$hooksRel/pre-push.legacy" } else { "$hooksRel/pre-push" }
            $aside = if ($legacy) { ' (pre-commit''s own pre-push hook runs it first, with the same arguments and refs)' } else { '' }
            $parts += @("$lead pre-commit's pre-push stage checks only one of the refs a push updates, so run the hook from Git: save these two lines as $target$aside and, on Linux or macOS, run: chmod +x $target",
                '#!/usr/bin/env sh', 'exec .githooks/pre-push "$@"') -join "`n"
        }
    }
    [pscustomobject]@{ HooksPath = -not $preCommit -and -not $ownHooks; Note = if ($parts) { $parts -join "`n" } else { $null } }
}

# What a project does after an update removes the Commit attribution check (the template's ADR-0018): a ruleset that
# still requires the check blocks every pull request, and a config or hook that still calls the removed commit-msg hook
# fails every commit.
function Get-AttributionCheckNote([object[]]$Changes) {
    if (-not ($Changes | Where-Object { $_.Kind -eq 'deleted' -and $_.File -eq '.template/Test-CommitAttribution.ps1' })) { return }
    ''
    'The template no longer has the Commit attribution check or the .githooks/commit-msg hook (the template''s ADR-0018). If the default branch''s ruleset or branch protection requires a check named "Commit attribution", remove it from the required checks, or every pull request waits for a check that never reports: on GitHub in Settings > Rules > Rulesets, or for a "Protect main" ruleset tools/Set-RepositoryBaseline.ps1 made, by running it again from the template''s clone, which drops a required check no workflow on the default branch names.'
    $hooksDir = git rev-parse --path-format=absolute --git-path hooks
    $hooksRel = git rev-parse --git-path hooks
    $callers = @()
    if ((Test-Path -LiteralPath .pre-commit-config.yaml) -and (Select-String -LiteralPath .pre-commit-config.yaml -SimpleMatch '.githooks/commit-msg' -Quiet)) { $callers += '.pre-commit-config.yaml' }
    $callers += @(Get-ChildItem -LiteralPath $hooksDir -File -ErrorAction SilentlyContinue | Where-Object Extension -NE '.sample' |
            Where-Object { Select-String -LiteralPath $_.FullName -SimpleMatch '.githooks/commit-msg' -Quiet } |
            ForEach-Object { "$hooksRel/$($_.Name)" })
    if ($callers) { "These files still call .githooks/commit-msg, which this update removed, so every commit fails until you delete that call: $($callers -join ', ')" }
}

# What a project does after an update adds .github/workflows/codeql.yml (the template's ADR-0044): GitHub refuses its
# results while CodeQL's default setup is on, so the setup is turned off before the pull request merges, with the
# command for $Repository, the origin's Owner/Name, or <owner>/<name>.
# The template's Adopt-Project.ps1 has a word-for-word copy; tests/Test-UpdateNotes.ps1 keeps the two equal.
function Get-CodeQLWorkflowNote([object[]]$Changes, [string]$Repository) {
    if (-not ($Changes | Where-Object { $_.Kind -eq 'added' -and $_.File -eq '.github/workflows/codeql.yml' })) { return }
    $slug = if ($Repository) { $Repository } else { '<owner>/<name>' }
    ''
    'This adds .github/workflows/codeql.yml, which runs CodeQL on every pull request, a fork''s too, so a fork''s pull request can meet the code-scanning rule (the template''s ADR-0044). GitHub refuses its results while CodeQL''s default setup is on, so the pull request that brings it in fails its Analyze jobs until the default setup is off. Before you merge that pull request:'
    "  1. List the languages the default setup analyzes, gh api repos/$slug/code-scanning/default-setup --jq .languages: add any the workflow's detect step doesn't pick to it, and give a language that needs a build (Go, Swift, Kotlin) an Analyze job of its own."
    "  2. Turn the default setup off: gh api -X PATCH repos/$slug/code-scanning/default-setup -f state=not-configured. Where the organization's security configuration sets code scanning, an owner first sets it to 'Enabled with advanced setup allowed'."
    '  3. Re-run the pull request''s failed Analyze jobs.'
    "Once it merges, run tools/Set-RepositoryBaseline.ps1 -Repo $slug from the template's clone, which adds the code-scanning rule."
}

# After every update of a project with a GitHub origin, the command that brings the repository's GitHub settings up to
# this template version: $Repository is the origin's Owner/Name, and $Answer the project's repository answer, which
# the command names instead when it is set, since a renamed repository's origin can still name the old one. The
# script reads the default branch's .copier-answers.yml, AGENTS.md and workflows, so the command needs no other
# argument (the template's ADR-0068). Nothing when the origin is not on GitHub.
function Get-BaselineNote([string]$Repository, [string]$Answer) {
    if (-not $Repository) { return }
    if ("$Answer".Trim()) { $Repository = "$Answer".Trim() }
    ''
    "Once this update merges, bring the repository's GitHub settings up to this template version: from the template's clone, run tools/Set-RepositoryBaseline.ps1 -Repo $Repository. It reads the default branch's .copier-answers.yml, AGENTS.md and workflows, so it needs no other argument (the template's ADR-0068, in docs/decisions/project-template/)."
}

# README.md is the project's, so an update that adds the dev container prints the paragraph that points to it, unless
# README.md already names .devcontainer (the template's ADR-0062).
# The template's Adopt-Project.ps1 has a word-for-word copy; tests/Test-UpdateNotes.ps1 keeps the two equal.
function Get-DevContainerNote([object[]]$Changes) {
    if (-not ($Changes | Where-Object { $_.Kind -eq 'added' -and $_.File -eq '.devcontainer/devcontainer.json' })) { return }
    if ((Test-Path -LiteralPath README.md -PathType Leaf) -and (Get-Content -LiteralPath README.md -Raw).Contains('.devcontainer')) { return }
    ''
    'This adds a dev container, .devcontainer/devcontainer.json, which installs PowerShell 7 and the project''s tools and packages as .github/workflows/copilot-setup-steps.yml does for the Copilot cloud agent, in a GitHub Codespace or VS Code''s Dev Containers (the template''s ADR-0062, in docs/decisions/project-template/). README.md is the project''s, so point to it there, such as with this paragraph at the top of the section that names the build and test commands:'
    '  The quickest way to start is the dev container: open the repository in a GitHub Codespace, or in VS Code with the Dev Containers extension, and [.devcontainer/devcontainer.json](.devcontainer/devcontainer.json) installs PowerShell 7 and the project''s tools and packages, so the commands below run as they are.'
}

# CONTRIBUTING.md, AGENTS.md and README.md are the project's, so an update names each of them that says PowerShell 7
# alone, in the template's words or its own, with the line the template writes and each line that says it: the
# template's scripts declare #Requires -Version 7.6. A line that names the dev container, "dev container" or
# ".devcontainer", says what the container installs, not the floor, in the template's words or a project's own, and
# so do "installs PowerShell 7" and "has Git and PowerShell 7": none of them counts.
function Get-PowerShellFloorNote {
    $templateLines = [ordered]@{
        'CONTRIBUTING.md' = '- Git, and PowerShell 7.6 or later (`pwsh`), in which every command here runs from the repository root.'
        'AGENTS.md'       = 'Run from the repository root in PowerShell 7.6 or later.'
        'README.md'       = 'Run from the repository root in PowerShell 7.6 or later:'
    }
    $lines = @(
        foreach ($file in $templateLines.Keys) {
            if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { continue }
            $text = [string](Get-Content -LiteralPath $file -Raw)
            $all = $text -split '\r?\n'
            $found = @([regex]::Matches($text, '(?<!\binstalls\s+)(?<!\bhas Git and\s+)\bPowerShell\s+7(?!\d|\.\d|\s*\(7\.\d)') |
                    Where-Object { $all[($text.Substring(0, $_.Index) -split '\n').Count - 1] -notmatch '(?i)dev container|\.devcontainer' })
            if (-not $found.Count) { continue }
            "  - ${file}: $($templateLines[$file])"
            foreach ($n in @($found | ForEach-Object { ($text.Substring(0, $_.Index) -split '\n').Count } | Sort-Object -Unique)) {
                "    line ${n}: $($all[$n - 1].Trim())"
            }
        }
    )
    if (-not $lines) { return }
    ''
    'The template''s scripts need PowerShell 7.6 or later, and CONTRIBUTING.md, AGENTS.md and README.md are the project''s, so the update leaves them as they are. Each file below says PowerShell 7 alone, in the template''s words or its own, on the lines it lists: name the floor there, as the template''s line for that file does:'
    $lines
}

# The project's own scripts and workflows that read the changelog's [Unreleased] section, which misses the entries in
# changelog.d/ once plans write entry files (the template's ADR-0087): the tracked files of the kinds that hold code
# and have that text, leaving out .template/ and the template's files in $TemplateFiles. It runs in the project folder.
# It returns Files, the sorted paths, and Failure, which is empty, or says git ls-files failed, so no file was listed.
function Get-ChangelogNotesReader([string[]]$TemplateFiles) {
    $tracked = @(& git -c core.quotePath=false ls-files -- '*.yml' '*.yaml' '*.ps1' '*.psm1' '*.sh' '*.js' '*.mjs' '*.cjs' '*.ts' '*.mts' '*.py' 2>$null)
    $code = $LASTEXITCODE
    if ($code) { $global:LASTEXITCODE = 0; return [pscustomobject]@{ Files = @(); Failure = "git ls-files exited $code" } }
    [pscustomobject]@{
        Files   = @($tracked | Where-Object { $_ -notlike '.template/*' -and $_ -notin $TemplateFiles -and (Test-Path -LiteralPath $_ -PathType Leaf) -and "$(Get-Content -LiteralPath $_ -Raw)" -cmatch '\[Unreleased\]' } | Sort-Object)
        Failure = ''
    }
}

# An update that adds changelog.d/README.md switches the project's plans to an entry file each (the template's
# ADR-0081), so it prints what changes; the paragraph follows the release policy, as a release: none project has no
# merge that releases.
function Get-ChangelogEntriesNote([object[]]$Changes, [string[]]$TemplateFiles) {
    if (-not ($Changes | Where-Object { $_.Kind -eq 'added' -and $_.File -eq 'changelog.d/README.md' })) { return }
    ''
    if ((Get-ReleasePolicyAnswer) -in 'tag', 'tag+release') {
        'This adds changelog.d/README.md: from now on each plan writes its changelog entries to a file of its own in changelog.d/ instead of editing the changelog, so plans that run at the same time don''t conflict on it, and the release a merge makes takes the version its pull request''s Release: line names, or the next free one, and its notes from those files (the template''s ADR-0081, in docs/decisions/project-template/). A plan written before this update still edits the changelog, and lands and releases as before. ./.template/Publish-Release.ps1 -Fold, run in a pull request of its own, writes each published release''s entries into the changelog as its section; a template update''s plan runs it.'
    }
    else {
        'This adds changelog.d/README.md: from now on each plan writes its changelog entries to a file of its own in changelog.d/ instead of editing the changelog, so plans that run at the same time don''t conflict on it (the template''s ADR-0081 and ADR-0087, in docs/decisions/project-template/). AGENTS.md''s Landing section says release: none, so no merge makes a release and no plan has a Release: line: ./.template/Publish-Release.ps1 -Fold, run in a pull request of its own, writes the entry files no release published into the changelog''s [Unreleased] section and deletes them; a template update''s plan runs it. To release by hand, tag the default branch''s commit first, write the release''s notes with ./.template/Publish-Release.ps1 -Notes <version> -OutFile <file> and publish them, such as with gh release create <version> --verify-tag --notes-file <file>, then run ./.template/Publish-Release.ps1 -Fold in a pull request of its own, which writes the release''s section into the changelog. A plan written before this update still edits the changelog.'
    }
    $readers = Get-ChangelogNotesReader $TemplateFiles
    if ($readers.Failure) {
        ''
        "The project's own files couldn't be listed ($($readers.Failure)), so the update didn't look for scripts or workflows of its own that read the changelog's [Unreleased] section. Where one writes a release's notes, have it read them with ./.template/Publish-Release.ps1 -Notes <version> -OutFile <file> (the template's ADR-0087)."
    }
    elseif ($readers.Files.Count) {
        ''
        "These files of the project's own read the changelog's [Unreleased] section, which from now on lacks the entries in changelog.d/: $($readers.Files -join ', '). Where one writes a release's notes, have it read them with ./.template/Publish-Release.ps1 -Notes <version> -OutFile <file>, which takes the entry files and the changelog by the template's rule (ADR-0087), instead of reading the changelog itself."
    }
}

# codeql.yml is project-owned, so an update can only name the change that keeps CodeQL out of a private repository (the
# template's ADR-0056). It looks for the condition that skips the Analyze jobs, an if: line that names
# needs.languages.outputs.public, so a visibility read that appears only in a comment doesn't count.
# A public repository, as Get-RepositoryVisibility reads it, gets no note: CodeQL runs there, so a workflow without the
# condition, such as a CodeQL workflow of the project's own (ADR-0047), needs nothing.
function Get-CodeQLVisibilityNote([string]$Repository) {
    if (-not (Test-Path -LiteralPath .github/workflows/codeql.yml -PathType Leaf)) { return }
    if ((Get-Content -LiteralPath .github/workflows/codeql.yml -Raw) -match '(?m)^\s+if:.*\bneeds\.languages\.outputs\.public\b') { return }
    $visibility = Get-RepositoryVisibility $Repository
    if ($visibility.Private -eq $false) { return }
    $where = if ($visibility.Private) { 'this repository is private' } else { "GitHub couldn't say whether this repository is private ($($visibility.Reason))" }
    ''
    ".github/workflows/codeql.yml has no condition that skips its Analyze jobs in a private repository, and ${where}: in a private repository GitHub Free offers no code scanning, so those jobs fail on every push (the template's ADR-0056, in docs/decisions/project-template/). The file is the project's, so the update leaves it as it is: copy the template's change to it, the languages job's step `"Read whether the repository is public`" and its public output, and if: needs.languages.outputs.public == 'true' on each Analyze job. A CodeQL workflow of the project's own without a languages job (the template's ADR-0047) takes the same step into a job its analysis jobs need, and the same condition on each of them. A skipped job passes, so the check stays green in a private repository, and CodeQL runs as before in a public one."
}

# The *.cs files under the current folder that don't start with the header .editorconfig's file_header_template sets,
# as relative paths with /: what IDE0073 fails once a project turns csharp_format on (the template's ADR-0148). Nothing
# when .editorconfig sets no header. Generated code is skipped, as IDE0073 skips it.
# tools/adopt/Adoption.psm1 in the template has a deliberate copy of this function, not shared code: this script runs on
# its own, from an older template's copy. Change both together; tests/Test-LibraryRelease.ps1 keeps the two equal.
function Get-CSharpFileWithoutHeader {
    if (-not (Test-Path -LiteralPath .editorconfig -PathType Leaf)) { return }
    $setting = [regex]::Match([IO.File]::ReadAllText((Join-Path (Get-Location).Path '.editorconfig')), '(?m)^file_header_template\s*=\s*(.+?)\r?$')
    if (-not $setting.Success) { return }
    $header = (($setting.Groups[1].Value -split '\\n') | ForEach-Object { "// $_" }) -join "`n"
    $root = (Get-Location).ProviderPath
    foreach ($file in Get-ChildItem -LiteralPath . -Filter *.cs -File -Recurse -ErrorAction SilentlyContinue) {
        if ([IO.Path]::GetRelativePath($root, $file.FullName) -match '(^|[\\/])(bin|obj|node_modules|artifacts|\.git|\.claude|Migrations)[\\/]' -or $file.Name -match '\.(g|generated|designer)\.cs$') { continue }
        $text = ([IO.File]::ReadAllText($file.FullName).TrimStart([char]0xFEFF)) -replace "`r`n", "`n"
        if (-not $text.StartsWith("$header`n")) { [IO.Path]::GetRelativePath((Get-Location).Path, $file.FullName) -replace '\\', '/' }
    }
}

# The changelog AGENTS.md's Landing section names (CHANGELOG.md by default) as File, and as Range the version tags
# merged into HEAD that have no release heading in it: <oldest>..<newest>, the tag alone, or -.
# .template/Get-PlanState.ps1 prints Range as changelog-backfill.
# When Get-PreReleaseAnswer says untracked, or the changelog's release headings name a stable version and none below it,
# a tag below 1.0.0 needs no section.
# This is a deliberate copy of that logic, not shared code: Update-Project.ps1 runs on its own, from an older template's
# copy, before any workflow script exists to dot-source.
# Change the release-heading pattern and the merged-tag filter in both places, or the request printed here can disagree
# with changelog-backfill.
function Get-ChangelogBackfill {
    $file = 'CHANGELOG.md'
    $untracked = (Get-PreReleaseAnswer) -eq 'untracked'
    if (Test-Path -LiteralPath AGENTS.md) {
        $inLanding = $false
        foreach ($line in Get-Content -LiteralPath AGENTS.md) {
            if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
            if ($inLanding -and $line -match '^## ') { break }
            if ($inLanding -and $line -match '^- changelog:\s*`?([^`\s]+)') { $file = $Matches[1] }
        }
    }
    $listed = @(if (Test-Path -LiteralPath $file -PathType Leaf) { foreach ($line in Get-Content -LiteralPath $file) { if ($line -match '^## \[?v?([0-9]+\.[0-9]+\.[0-9]+)\]?(?: - [0-9]{4}-[0-9]{2}-[0-9]{2})?(?: \[YANKED\])?\s*\z') { [version]$Matches[1] } } })
    # A tag below 1.0.0 needs no section either once the changelog's release headings name a stable version and none
    # below it, as after the plan that ended the pre-release moved its catalog into that version's section.
    $stableFirst = @($listed | Where-Object { $_.Major -ge 1 }).Count -and -not @($listed | Where-Object { $_.Major -lt 1 }).Count
    $missing = @(git tag --list --merged HEAD 2>$null | Where-Object { $_ -match '^v?([0-9]+\.[0-9]+\.[0-9]+)\z' -and [version]$Matches[1] -notin $listed -and -not (($untracked -or $stableFirst) -and ([version]$Matches[1]).Major -lt 1) } | Sort-Object { [version]($_ -replace '^v') })
    # A tag whose release kept its entries in files needs no section until a fold writes it (the template's ADR-0081).
    $missing = @($missing | Where-Object { & git cat-file -e "$($_):changelog.d/README.md" 2>$null; $LASTEXITCODE -ne 0 })
    $range = if ($missing.Count -eq 0) { '-' } elseif ($missing.Count -eq 1) { $missing[0] } else { "$($missing[0])..$($missing[-1])" }
    [pscustomobject]@{ File = $file; Range = $range }
}

# Deliberate copies of tools/adopt/Adoption.psm1's functions, as for Get-ChangelogBackfill: change both, or
# tests\Test-LibraryRelease.ps1 fails.
function Get-NuGetPublisher {
    if (-not (Test-Path -LiteralPath .github/workflows -PathType Container)) { return }
    $found = foreach ($file in Get-ChildItem -LiteralPath .github/workflows -File) {
        if ($file.Extension -in '.yml', '.yaml' -and $file.Name -ne 'publish.yml' -and (Get-Content -LiteralPath $file.FullName -Raw) -match '(?i)\bnuget(?:\.exe)?\s+push\b') { ".github/workflows/$($file.Name)" }
    }
    @($found) | Sort-Object
}

# The nuget_publisher answer: the workflows other than publish.yml that run nuget push, joined with ", ", when the
# library has no publish.yml, else blank. tools/adopt/Adoption.psm1 has a deliberate copy of this function for the
# template's Adopt-Project.ps1. Change both together; tests/Test-UpdateNotes.ps1 runs both copies through the same
# cases.
function Get-NuGetPublisherAnswer {
    if (Test-Path -LiteralPath .github/workflows/publish.yml) { return '' }
    @(Get-NuGetPublisher) -join ', '
}

# Whether a step of a workflow's text uses github/codeql-action/analyze@ and uploads its results: its with: sets no
# upload, or something other than never, false and failure-only, which upload no result (the template's ADR-0951). A
# comment line counts for nothing.
# The template's tools/Set-RepositoryBaseline.ps1, tools/Get-AdoptionChecklist.ps1 and tools/adopt/Adoption.psm1 have
# deliberate copies of this function, since each runs on its own. Change the four together, or the template's
# tests/Test-UpdateNotes.ps1 fails.
function Test-CodeQLUpload([string]$Text) {
    $lines = @($Text -split '\r?\n' | Where-Object { $_.Trim() -and $_ -notmatch '^[ \t]*#' })
    $indent = { param($line) $line.Length - $line.TrimStart(' ', "`t").Length }
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch '^([ \t]*(?:-[ \t]+)?)uses:[ \t]*[''"]?github/codeql-action/analyze@') { continue }
        # The step runs from its dash to the next line that starts left of its keys.
        $keys = $Matches[1].Length
        $first = $i
        while ($first -gt 0 -and (& $indent $lines[$first]) -ge $keys) { $first-- }
        $last = $i
        while ($last + 1 -lt $lines.Count -and (& $indent $lines[$last + 1]) -ge $keys) { $last++ }
        $upload = ''
        $inputs = -1
        for ($j = $first; $j -le $last; $j++) {
            $line = if ($j -eq $first) { $lines[$j] -replace '^([ \t]*)-', '$1 ' } else { $lines[$j] }
            $at = & $indent $line
            if ($at -eq $keys) {
                # with: { upload: never } holds its inputs on its own line; a block with: holds them on deeper ones.
                $inputs = if ($line -match '^[ \t]*with:[ \t]*(#.*)?$') { 0 } else { -1 }
                if ($line -match '^[ \t]*with:[ \t]*\{(?:.*,)?[ \t]*upload:[ \t]*[''"]?([\w-]+)') { $upload = $Matches[1] }
                continue
            }
            if ($inputs -eq 0) { $inputs = $at }
            if ($at -eq $inputs -and $line -match '^[ \t]*upload:[ \t]*[''"]?([\w-]+)') { $upload = $Matches[1] }
        }
        if ($upload -notin 'never', 'false', 'failure-only') { return $true }
    }
    $false
}

# The workflows other than codeql.yml that run CodeQL on pull_request, as .github/workflows/<name>, sorted, by the rules
# tools/Set-RepositoryBaseline.ps1's Test-CodeQLWorkflow and tools/Get-AdoptionChecklist.ps1's row 2.3 apply: its on:
# names pull_request and an analyze step uploads its results (Test-CodeQLUpload). A repository with one has a
# CodeQL setup of its own, and the template's codeql.yml beside it would analyze each commit a second time under the
# same categories (the template's ADR-0047).
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-CodeQLWorkflow {
    if (-not (Test-Path -LiteralPath .github/workflows -PathType Container)) { return }
    $found = @(foreach ($file in Get-ChildItem -LiteralPath .github/workflows -File) {
            if ($file.Extension -notin '.yml', '.yaml' -or $file.Name -eq 'codeql.yml') { continue }
            $code = "$(Get-Content -LiteralPath $file.FullName -Raw)" -replace '(?m)^[ \t]*#.*$', ''
            $analyzes = Test-CodeQLUpload $code
            $onPullRequest = $code -match '(?m)^[ \t]*pull_request[ \t]*:' -or $code -match '(?m)^on:[ \t]*\[[^\]\r\n]*\bpull_request\b' -or $code -match '(?m)^on:[ \t]*pull_request[ \t]*\r?$'
            if ($analyzes -and $onPullRequest) { ".github/workflows/$($file.Name)" }
        })
    $found | Sort-Object
}

# The repository's own dev container: each configuration Codespaces and VS Code's Dev Containers read,
# .devcontainer.json, .devcontainer/devcontainer.json and .devcontainer/<folder>/devcontainer.json, sorted, as Configs;
# and as Files, when there is one, the files of the template's dev container the repository lacks, other than those it
# deleted, which $Deleted names. A repository with a configuration of its own keeps it alone, without those files beside
# it (the template's ADR-0062), so Files is what to leave out; it is empty without a configuration.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together; tests/Test-UpdateNotes.ps1 runs both copies through the same cases.
function Get-DevContainerLeftOut([string[]]$Deleted = @()) {
    $configs = @(@(
            if (Test-Path -LiteralPath .devcontainer.json -PathType Leaf) { '.devcontainer.json' }
            if (Test-Path -LiteralPath .devcontainer/devcontainer.json -PathType Leaf) { '.devcontainer/devcontainer.json' }
            if (Test-Path -LiteralPath .devcontainer -PathType Container) {
                foreach ($folder in Get-ChildItem -LiteralPath .devcontainer -Directory -Force) {
                    if (Test-Path -LiteralPath (Join-Path $folder.FullName devcontainer.json) -PathType Leaf) { ".devcontainer/$($folder.Name)/devcontainer.json" }
                }
            }
        ) | Sort-Object)
    $files = @(if ($configs) { '.devcontainer/devcontainer.json', '.devcontainer/Dockerfile' | Where-Object { -not (Test-Path -LiteralPath $_) -and $_ -notin $Deleted } })
    [pscustomobject]@{ Configs = $configs; Files = $files }
}

function Get-AssemblyVersionFloor {
    if (-not (Test-Path -LiteralPath build/ProjectTemplate.props -PathType Leaf)) { return }
    if ((Get-Content -LiteralPath build/ProjectTemplate.props -Raw) -notmatch 'Name="ProjectTemplatePinAssemblyVersion"') { return }
    if ((Test-Path -LiteralPath Directory.Build.props -PathType Leaf) -and (Get-Content -LiteralPath Directory.Build.props -Raw) -match '<AssemblyVersion[\s>]') { return }
    $tags = @(git tag --list --merged HEAD 2>$null | Where-Object { $_ -match '^v?([0-9]+\.[0-9]+\.[0-9]+)(?:-[0-9A-Za-z.-]+)?\z' } |
        Sort-Object { [version]($_ -replace '^v' -replace '-.*$') })
    if ($tags.Count -eq 0) { return }
    $major = ([version]($tags[-1] -replace '^v' -replace '-.*$')).Major
    $best = $null
    $bestTag = $null
    foreach ($tag in $tags) {
        $number = [version]($tag -replace '^v' -replace '-.*$')
        if ($number.Major -ne $major) { continue }
        $shipped = $null
        $props = git show "${tag}:Directory.Build.props" 2>$null
        if ($LASTEXITCODE -eq 0 -and ($props -join "`n") -match '<AssemblyVersion>\s*([0-9]+(?:\.[0-9]+){1,3})\s*</AssemblyVersion>') { $shipped = [version]$Matches[1] }
        if (-not $shipped) {
            $template = git show "${tag}:build/ProjectTemplate.props" 2>$null
            $shipped = if ($LASTEXITCODE -eq 0 -and ($template -join "`n") -match 'Name="ProjectTemplatePinAssemblyVersion"') { [version]::new($major, 0, 0, 0) } else { $number }
        }
        $shipped = [version]::new($shipped.Major, $shipped.Minor, [Math]::Max($shipped.Build, 0), [Math]::Max($shipped.Revision, 0))
        if (-not $best -or $shipped -gt $best) { $best = $shipped; $bestTag = $tag }
    }
    if ($best -gt [version]::new($major, 0, 0, 0)) { [pscustomobject]@{ Tag = $bestTag; AssemblyVersion = $best.ToString(); Major = $major } }
}

# Whether MSBuild evaluates a project's IsPackable as anything but false, so a project a Directory.Build.props or
# another imported file turns off is no package; $null when MSBuild can't read it. Get-PublishedPackageVersion and
# Get-PackageMetadataDrift read it through their Packable parameter, so a fix to how it is read reaches both.
# tools/adopt/Adoption.psm1 has a deliberate copy of this function for the template's Adopt-Project.ps1. Change both
# together, or tests\Test-LibraryRelease.ps1 fails.
function Test-ProjectPackable([string]$Project) {
    $output = @(& dotnet msbuild $Project -getProperty:IsPackable -nologo 2>&1)
    if ($LASTEXITCODE) { return $null }
    (@($output | Where-Object { $_ -isnot [Management.Automation.ErrorRecord] }) -join "`n").Trim() -ne 'false'
}

function Get-PublishedPackageVersion {
    param(
        [scriptblock]$Fetch = { param($Uri) Invoke-RestMethod -Uri $Uri -TimeoutSec 20 },
        # Whether the project is a package, as Test-ProjectPackable reads it; $null when MSBuild can't read it.
        [scriptblock]$Packable = { param($Project) Test-ProjectPackable $Project }
    )
    $root = (Get-Location).ProviderPath
    foreach ($file in Get-ChildItem -LiteralPath . -Filter *.csproj -File -Recurse -ErrorAction SilentlyContinue) {
        if ([IO.Path]::GetRelativePath($root, $file.FullName) -match '(^|[\\/])(bin|obj|node_modules|artifacts|\.git|\.claude)[\\/]' -or $file.Name -like '*.Tests.csproj') { continue }
        $text = Get-Content -LiteralPath $file.FullName -Raw
        $isPackable = & $Packable $file.FullName
        if ($null -eq $isPackable) { Write-Warning "Couldn't read IsPackable from $([IO.Path]::GetRelativePath($root, $file.FullName)) through MSBuild, so it isn't looked up on nuget.org."; continue }
        if (-not $isPackable) { continue }
        $id = if ($text -match '<PackageId>\s*([^<\s]+)\s*</PackageId>') { $Matches[1] } else { $file.BaseName }
        try { $response = & $Fetch "https://api.nuget.org/v3-flatcontainer/$($id.ToLowerInvariant())/index.json" } catch { continue }
        $stable = @($response.versions | Where-Object { $_ -and $_ -notmatch '-' } | Sort-Object { [version]$_ })
        if ($stable.Count -gt 0) { [pscustomobject]@{ Id = $id; Version = $stable[-1] } }
    }
}

# A deliberate copy of tools/adopt/Adoption.psm1's Get-PackageMetadataDrift: change both, or
# tests\Test-LibraryRelease.ps1 fails.
function Get-PackageMetadataDrift {
    param(
        [scriptblock]$Fetch = { param($Uri) Invoke-RestMethod -Uri $Uri -TimeoutSec 20 },
        # Whether the project is a package, as Test-ProjectPackable reads it; $null when MSBuild can't read it.
        [scriptblock]$Packable = { param($Project) Test-ProjectPackable $Project },
        [scriptblock]$Evaluate = {
            param($Project)
            try {
                $json = & dotnet msbuild $Project -getProperty:Description -getProperty:PackageTags -nologo 2>$null
                if ($LASTEXITCODE -ne 0) { return $null }
                $properties = ($json -join "`n" | ConvertFrom-Json).Properties
                @{ Description = $properties.Description; PackageTags = $properties.PackageTags }
            }
            catch { $null }
        }
    )
    $root = (Get-Location).ProviderPath
    foreach ($file in Get-ChildItem -LiteralPath . -Filter *.csproj -File -Recurse -ErrorAction SilentlyContinue) {
        if ([IO.Path]::GetRelativePath($root, $file.FullName) -match '(^|[\\/])(bin|obj|node_modules|artifacts|\.git|\.claude)[\\/]' -or $file.Name -like '*.Tests.csproj') { continue }
        $text = Get-Content -LiteralPath $file.FullName -Raw
        $isPackable = & $Packable $file.FullName
        if ($null -eq $isPackable) { Write-Warning "Couldn't read IsPackable from $([IO.Path]::GetRelativePath($root, $file.FullName)) through MSBuild, so its metadata isn't compared with nuget.org's."; continue }
        if (-not $isPackable) { continue }
        $id = if ($text -match '<PackageId>\s*([^<\s]+)\s*</PackageId>') { $Matches[1] } else { $file.BaseName }
        $lower = $id.ToLowerInvariant()
        try {
            $response = & $Fetch "https://api.nuget.org/v3-flatcontainer/$lower/index.json"
            $stable = @($response.versions | Where-Object { $_ -and $_ -notmatch '-' } | Sort-Object { [version]$_ })
            if ($stable.Count -eq 0) { continue }
            $version = $stable[-1]
            $nuspec = & $Fetch "https://api.nuget.org/v3-flatcontainer/$lower/$version/$lower.nuspec"
            if ($nuspec -is [string]) { $nuspec = [xml]$nuspec }
            $metadata = $nuspec.package.metadata
            $publishedValues = @{ Description = [string]$metadata.description; PackageTags = [string]$metadata.tags }
            $local = & $Evaluate $file.FullName
        }
        catch { continue }
        if (-not $local) { continue }
        $relative = [IO.Path]::GetRelativePath($root, $file.FullName) -replace '\\', '/'
        foreach ($field in 'Description', 'PackageTags') {
            $publishedText = ($publishedValues[$field] -replace '\s+', ' ').Trim()
            $localText = ([string]$local[$field] -replace '\s+', ' ').Trim()
            # A published Description that is the SDK's default is no description the project published, so none
            # is lost, but nuget.org shows the placeholder while the project still sets none (ADR-0204).
            if ($field -eq 'Description' -and $publishedText -eq 'Package Description') {
                if (-not $localText -or $localText -eq 'Package Description') {
                    [pscustomobject]@{ Id = $id; Version = $version; Field = $field; Kind = 'Default'; Message = "$relative sets no Description, so $id $version published the SDK's default 'Package Description', which nuget.org shows as its description: give the project a <Description> in the project or Directory.Build.props." }
                }
                continue
            }
            if (-not $publishedText) { continue }
            # A PackageTags of separators alone publishes no tags.
            $localKey = if ($field -eq 'PackageTags') { (@($localText -split '[;,\s]+' | Where-Object { $_ }) -join ' ') } else { $localText }
            # Only a value that is gone, or the SDK's default Description, is lost: any other difference may be
            # deliberate.
            if (-not $localKey -or ($field -eq 'Description' -and $localText -eq 'Package Description' -and $publishedText -ne 'Package Description')) {
                $would = if ($localText) { "$field '$localText'" } else { "no $field" }
                [pscustomobject]@{ Id = $id; Version = $version; Field = $field; Kind = 'Lost'; Message = "$relative would publish $would where $id $version published '$publishedText': restore it in the project or Directory.Build.props (NCodeGroup/Buffers#33 lost both when a .props file stopped being imported)." }
            }
        }
    }
}

# The update's note on Get-PackageMetadataDrift's findings: the metadata the build lost, then the packages that
# publish the SDK's default description, each under a heading of its own (the template's ADR-0158 and ADR-0204).
function Get-PackageMetadataNote([object[]]$Drifts) {
    $lost = @($Drifts | Where-Object Kind -NE 'Default')
    if ($lost.Count) {
        ''
        'Package metadata lost since the published package:'
        foreach ($drift in $lost) { "  - $($drift.Message)" }
    }
    $sdkDefaults = @($Drifts | Where-Object Kind -EQ 'Default')
    if ($sdkDefaults.Count) {
        ''
        "Packages that publish the SDK's default description:"
        foreach ($drift in $sdkDefaults) { "  - $($drift.Message)" }
    }
}

# A deliberate copy of tools/adopt/Adoption.psm1's Get-NuGetLogistics: change both, or tests\Test-NuGetLogistics.ps1
# fails.
function Get-NuGetLogistics {
    $root = (Get-Location).ProviderPath
    $excluded = 'bin', 'obj', 'node_modules', 'artifacts', '.git', '.claude'
    $found = [Collections.Generic.List[object]]::new()
    $pending = [Collections.Generic.Stack[string]]::new()
    $pending.Push($root)
    while ($pending.Count) {
        foreach ($entry in Get-ChildItem -LiteralPath $pending.Pop() -Force -ErrorAction SilentlyContinue) {
            if ($entry.PSIsContainer) {
                if ($entry.Name -notin $excluded) { $pending.Push($entry.FullName) }
                continue
            }
            $path = $entry.FullName.Substring($root.Length).TrimStart('\', '/').Replace('\', '/')
            $found.Add([pscustomobject]@{ Path = $path; Name = $entry.Name; Full = $entry.FullName })
        }
    }
    $files = @($found | Sort-Object { $_.Path } -CaseSensitive)
    $projectFiles = @($files | Where-Object { $_.Path -ne 'build/ProjectTemplate.props' -and $_.Name -match '\.(csproj|props)$' })
    $mentioning = @($files | Where-Object { $_.Name -match '\.(csproj|props|targets|slnx)$' } | ForEach-Object { [pscustomobject]@{ Path = $_.Path; Text = Get-Content -LiteralPath $_.Full -Raw } })

    foreach ($file in $files | Where-Object { $_.Name -like '*.props' -and $_.Name -notlike 'Directory.*.props' -and $_.Name -ne 'ProjectTemplate.props' }) {
        if ($mentioning | Where-Object { $_.Path -ne $file.Path -and $_.Text -and $_.Text.IndexOf($file.Name, [StringComparison]::OrdinalIgnoreCase) -ge 0 }) { continue }
        $text = Get-Content -LiteralPath $file.Full -Raw
        $settings = @('Description', 'PackageTags', 'Authors', 'PackageProjectUrl', 'PackageReleaseNotes', 'PackageIcon' | Where-Object { $text -match "<$_[\s>]" })
        $message = if ($settings.Count) { "$($file.Path) is imported by no project, so the $($settings -join ', ') it sets no longer reach the package: import it from Directory.Build.props, after the import of build/ProjectTemplate.props, or move its settings into the project file." }
        else { "$($file.Path) is imported by no project: import it or delete it." }
        [pscustomobject]@{ Kind = 'OrphanProps'; Message = $message }
    }

    foreach ($file in $projectFiles) {
        if ((Get-Content -LiteralPath $file.Full -Raw) -match '<GeneratePackageOnBuild>\s*true') {
            [pscustomobject]@{ Kind = 'GeneratePackageOnBuild'; Message = "$($file.Path) sets GeneratePackageOnBuild to true, which races with dotnet pack from a clean tree (NU5026): delete it; build/dod.ps1 packs on its own." }
        }
    }

    $elements = 'ImplicitUsings', 'Nullable', 'LangVersion', 'PublishRepositoryUrl', 'EmbedUntrackedSources', 'IncludeSymbols', 'SymbolPackageFormat', 'DocumentationFile'
    foreach ($file in $projectFiles | Where-Object { $_.Name -like '*.csproj' -or $_.Name -in 'Directory.Build.props', 'Directory.Packages.props' }) {
        $text = Get-Content -LiteralPath $file.Full -Raw
        $repeated = @($elements | Where-Object { $text -match "<$_[\s>]" })
        if ($text -match '<Package(Reference|Version)\b[^>]*\bInclude\s*=\s*"Microsoft\.SourceLink\.GitHub"') { $repeated += 'Microsoft.SourceLink.GitHub' }
        if ($repeated.Count) {
            [pscustomobject]@{ Kind = 'RepeatedSettings'; Message = "$($file.Path) repeats settings build/ProjectTemplate.props makes: $($repeated -join ', '). Delete them, or keep one only to differ from the template on purpose." }
        }
    }

    foreach ($file in $files | Where-Object { $_.Name -like '*.sln' }) {
        $folder = if ($file.Path.Contains('/')) { $file.Path.Substring(0, $file.Path.LastIndexOf('/') + 1) } else { '' }
        if (($file.Path.Split('/').Count -le 3) -and -not ($files | Where-Object { $_.Name -like '*.slnx' -and $_.Path -eq "$folder$($_.Name)" })) {
            $name = [IO.Path]::GetFileNameWithoutExtension($file.Name)
            [pscustomobject]@{ Kind = 'Solution'; Message = "$($file.Path) is a .sln where the template and current SDKs use .slnx: run dotnet sln $($file.Path) migrate, delete the .sln, and rename $name.sln.DotSettings to $name.slnx.DotSettings if it exists." }
        }
    }

    $bomExtensions = '.cs', '.csproj', '.props', '.targets', '.slnx', '.json', '.md', '.mdx', '.yml', '.yaml', '.xml', '.txt', '.editorconfig'
    $withBom = [Collections.Generic.List[string]]::new()
    foreach ($file in $files | Where-Object { [IO.Path]::GetExtension($_.Name) -in $bomExtensions }) {
        $bytes = [byte[]]::new(3)
        try {
            $stream = [IO.File]::Open($file.Full, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
            try { $read = $stream.Read($bytes, 0, 3) } finally { $stream.Dispose() }
        }
        catch [IO.IOException], [UnauthorizedAccessException] {
            Write-Verbose "Skipped $($file.Path), which can't be read for a byte order mark: $($_.Exception.Message)"
            continue
        }
        if ($read -eq 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $withBom.Add($file.Path) }
    }
    if ($withBom.Count) {
        $listed = ($withBom | Select-Object -First 5) -join ', '
        if ($withBom.Count -gt 5) { $listed += ", and $($withBom.Count - 5) more" }
        [pscustomobject]@{ Kind = 'ByteOrderMark'; Message = "$($withBom.Count) file(s) start with a UTF-8 byte order mark, which the template's encoding rule (UTF-8 without BOM) forbids: $listed. Save them without it." }
    }

    $rootProjects = @($files | Where-Object { $_.Name -like '*.csproj' -and -not $_.Path.Contains('/') })
    if ($rootProjects.Count) {
        [pscustomobject]@{ Kind = 'RootProject'; Message = "$($rootProjects.Name -join ', ') $(if ($rootProjects.Count -eq 1) { 'is' } else { 'are' }) at the repository root: move each project into src/ (a test project into tests/), as the template's layout has it." }
    }
}

# Whether Directory.Build.props, or a project file under the current folder, already sets
# PackageValidationBaselineVersion.
# tools/adopt/Adoption.psm1 in the template has a deliberate copy of this function, not shared code: this script runs on
# its own, from an older template's copy. Change both together; tests/Test-LibraryRelease.ps1 keeps the two equal.
function Test-PackageValidationBaseline {
    if ((Test-Path -LiteralPath Directory.Build.props -PathType Leaf) -and (Get-Content -LiteralPath Directory.Build.props -Raw) -match 'PackageValidationBaselineVersion') { return $true }
    $root = (Get-Location).ProviderPath
    @(Get-ChildItem -LiteralPath . -Filter *.csproj -File -Recurse -ErrorAction SilentlyContinue | Where-Object { [IO.Path]::GetRelativePath($root, $_.FullName) -notmatch '(^|[\\/])(bin|obj|node_modules|artifacts|\.git|\.claude)[\\/]' -and (Get-Content -LiteralPath $_.FullName -Raw) -match 'PackageValidationBaselineVersion' }).Count -gt 0
}

# Whether the project is pre-release (ADR-0015): Get-PreReleaseAnswer says untracked, and no tag merged into HEAD is a
# stable version, v1.2.3 or 1.2.3 with a major version of 1 or more. A pre-release project sets no package validation
# baseline before its first stable release (ADR-0157).
# When git can't list the tags, it returns $false, so the baseline is still named.
# tools/adopt/Adoption.psm1 in the template has a deliberate copy of this function, not shared code: this script runs on
# its own, from an older template's copy. Change both together; tests/Test-LibraryRelease.ps1 keeps the two equal.
function Test-PreReleaseProject {
    if ((Get-PreReleaseAnswer) -ne 'untracked') { return $false }
    $tags = @(git tag --list --merged HEAD 2>$null)
    if ($LASTEXITCODE) { return $false }
    -not @($tags | Where-Object { $_ -match '^v?([0-9]+)\.[0-9]+\.[0-9]+\z' -and $Matches[1] -notmatch '^0+$' }).Count
}

# A deliberate copy of tools/adopt/Adoption.psm1's Update-VersionFile: change both, or tests\Test-LibraryRelease.ps1
# fails.
function Update-VersionFile {
    $path = Join-Path (Get-Location) 'version.json'
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return }
    $text = [IO.File]::ReadAllText($path)
    $result = [pscustomobject]@{ Version = $null; Tag = $null; AssemblyVersion = $null; Precision = $null }
    $tag = @(git tag --list --merged HEAD 2>$null | Where-Object { $_ -match '^v?[0-9]+\.[0-9]+\.[0-9]+\z' } | Sort-Object { [version]($_ -replace '^v') }) | Select-Object -Last 1
    if ($tag) {
        $number = [version]($tag -replace '^v')
        $version = "$($number.Major).$($number.Minor).$($number.Build + 1)"
        $updated = [regex]::Replace($text, '(?m)^  "version": "[^"]*"', "  `"version`": `"$version`"")
        if ($updated -ne $text) { $text = $updated; $result.Version = $version; $result.Tag = $tag }
    }
    $shipped = $null
    if ((Test-Path -LiteralPath Directory.Build.props -PathType Leaf) -and (Get-Content -LiteralPath Directory.Build.props -Raw) -match '<AssemblyVersion>\s*([0-9]+(?:\.[0-9]+){1,3})\s*</AssemblyVersion>') { $shipped = $Matches[1] }
    if (-not $shipped) { $shipped = (Get-AssemblyVersionFloor).AssemblyVersion }
    if ($shipped) {
        $number = [version]$shipped
        $parts = @($number.Major, $number.Minor, [Math]::Max($number.Build, 0), [Math]::Max($number.Revision, 0))
        if ($parts[3] -gt 0) { $assembly = $parts -join '.'; $precision = 'revision' }
        elseif ($parts[2] -gt 0) { $assembly = $parts[0..2] -join '.'; $precision = 'build' }
        else { $assembly = $parts[0..1] -join '.'; $precision = 'minor' }
        $updated = $text.Replace('"assemblyVersion": { "precision": "major" }', "`"assemblyVersion`": { `"version`": `"$assembly`", `"precision`": `"$precision`" }")
        if ($updated -ne $text) { $text = $updated; $result.AssemblyVersion = $assembly; $result.Precision = $precision }
    }
    if ($result.Version -or $result.AssemblyVersion) { [IO.File]::WriteAllText($path, $text, [Text.UTF8Encoding]::new($false)) }
    $result
}

# The files, other than the template's own, that reference Nerdbank.GitVersioning, when build/ProjectTemplate.props
# references it too, as a library's does once version.json exists (the template's ADR-0138). Without that reference, as
# in a project that isn't a library, the project's own reference is its only one: nothing to name.
function Get-GitVersioningReference {
    if (-not (Test-Path -LiteralPath build/ProjectTemplate.props -PathType Leaf) -or (Get-Content -LiteralPath build/ProjectTemplate.props -Raw) -notmatch '<PackageReference\s+Include="Nerdbank\.GitVersioning"') { return }
    $found = foreach ($file in @(git ls-files -- '*.props' '*.targets' '*.csproj') | Where-Object { $_ -ne 'build/ProjectTemplate.props' }) {
        $text = Get-Content -LiteralPath $file -Raw
        if ($file -eq 'Directory.Packages.props') {
            if ([regex]::Matches($text, '<PackageVersion\s+Include="Nerdbank\.GitVersioning"').Count -gt 1) { $file }
        }
        elseif ($text -match '<PackageReference\s+Include="Nerdbank\.GitVersioning"') { $file }
    }
    @($found) | Sort-Object
}

# The project's own build scripts that run CSharpier's check, which build/dod.ps1 runs in its Format stage
# once .config/dotnet-tools.json names CSharpier (ADR-0148): such a wrapper checks the formatting twice. Only a command
# that runs the check counts, found through PowerShell's parser, so a comment, comment-based help or a string that names
# it doesn't. A script with a syntax error is searched as far as the parser recovers, without a warning, since a broken
# wrapper fails on its own.
function Get-CSharpierWrapper([string[]]$TemplateFiles) {
    if (-not (Test-Path -LiteralPath .config/dotnet-tools.json -PathType Leaf) -or (Get-Content -LiteralPath .config/dotnet-tools.json -Raw) -notmatch '(?i)csharpier') { return }
    foreach ($file in @(Get-ChildItem -LiteralPath build -Filter *.ps1 -File -ErrorAction SilentlyContinue | Sort-Object Name)) {
        $relative = "build/$($file.Name)"
        if ($relative -in $TemplateFiles) { continue }
        $script = [Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$null, [ref]$null)
        $run = $script.Find({
                param($node)
                if ($node -isnot [Management.Automation.Language.CommandAst]) { return $false }
                $words = @($node.CommandElements | ForEach-Object { if ($_ -is [Management.Automation.Language.StringConstantExpressionAst]) { $_.Value } else { '' } })
                $at = 0
                if ($words[0] -in 'dotnet', 'dotnet.exe') { $at = if ($words[1] -ceq 'tool' -and $words[2] -ceq 'run') { 3 } else { 1 } }
                $words.Count -ge $at + 2 -and $words[$at] -ceq 'csharpier' -and $words[$at + 1] -ceq 'check'
            }, $true)
        if ($run) { $relative }
    }
}

$project = (Resolve-Path -LiteralPath $Path).Path
# The update reads -TemplateClone with git -C once it has moved into the project's folder, so a relative path is
# resolved first, against the folder the update starts in, as -Path is.
if ($TemplateClone) {
    if (-not (Test-Path -LiteralPath $TemplateClone -PathType Container)) { throw "-TemplateClone names $TemplateClone, which is no folder from $((Get-Location).ProviderPath). Give it the folder of a clone of the template." }
    $TemplateClone = (Resolve-Path -LiteralPath $TemplateClone).ProviderPath
}
$ownClone = -not $TemplateClone
$scratch = Join-Path ([IO.Path]::GetTempPath()) "project-template-update-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
# Copier keeps a template it reads over a URL as a mirror in the user's cache and adds a worktree of it for each
# render, so updates running at once on one PC race on the mirror's worktree entries (#687). This run's mirror lives
# in $scratch, which the finally deletes after it puts COPIER_CACHE_DIR back. It is set before the hand-over, so the
# version handed over to, an older one too, keeps its mirror apart as well.
$copierCacheBefore = $env:COPIER_CACHE_DIR
$outputEncoding = [Console]::OutputEncoding
$restoreExclude = $false
Push-Location -LiteralPath $project
try {
    $env:COPIER_CACHE_DIR = Join-Path $scratch 'copier-cache'
    # Read Git's output as UTF-8, so file contents and diffs keep their characters.
    try { [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false) } catch { Write-Verbose "Couldn't set the console's output encoding: $_" }
    if (-not (Test-Path -LiteralPath .copier-answers.yml)) { throw "$project has no .copier-answers.yml, so it wasn't created from the template." }
    if (git status --porcelain) { throw "$project has uncommitted changes. Commit or stash them first." }
    # The keys this run's -Data was given, before the update adds its own: Invoke-TemplateRender drops them when an
    # older version refuses their values.
    $requestedData = @($Data.Keys)
    # copier.yml's license validator refuses a NuGet library without a license: stop before anything changes, naming
    # the -Data that gives one.
    $nugetAnswer = if ($Data.ContainsKey('nuget_package')) { "$($Data['nuget_package'])" } else { Get-Answer 'nuget_package' }
    $licenseAnswer = if ($Data.ContainsKey('license')) { "$($Data['license'])" } else { Get-Answer 'license' }
    # The contributions answer before the update: blank for a project from before the question, which takes its default.
    $contributionsBefore = Get-Answer 'contributions'
    $carriedLicense = Get-PackageLicenseAnswer
    if ($carriedLicense) {
        $Data['license'] = $carriedLicense
        $licenseAnswer = $carriedLicense
        "The license answer is blank: the update takes $carriedLicense from package_license, which template v0.63.0 replaced with license, and records it as the license answer."
    }
    # A package manager -Data moves takes along the build and test commands that hold the old one's defaults.
    $managerBefore = Get-Answer 'package_manager'
    $movedCommands = Get-ManagerCommandAnswer
    foreach ($key in $movedCommands.Keys) {
        $Data[$key] = $movedCommands[$key]
        "$key held the default of the package manager the project leaves, so the update moves it to '$($movedCommands[$key])' with package_manager (the template's ADR-0203)."
    }
    if ($nugetAnswer -eq 'true' -and -not "$licenseAnswer".Trim()) { throw "A NuGet package needs a license, and $project publishes NuGet packages without a license answer. Run the update with the SPDX license expression its packages carry: .\.template\Update-Project.ps1 -Data @{ license = '<SPDX expression, such as MIT or Apache-2.0>' }" }
    $head = git rev-parse HEAD
    $from = Get-Answer '_commit'
    $src = Get-Answer '_src_path'
    # The template moved from polewskm/project-template to NCodeGroup/project-template. A project whose answers still
    # name the old address moves over with this update, so it stops depending on GitHub's redirect. Only the _src_path
    # line changes, written after the hand-over, and the update commits it with everything else. Get-TemplateUpdate.ps1
    # reads the same old address for the weekly notice; change both together.
    $movedSource = 'https://github.com/NCodeGroup/project-template.git'
    $oldSource = $null
    if ($src -match '^https://github\.com/polewskm/project-template(?:\.git)?/?$') {
        $oldSource = $src
        $src = $movedSource
    }
    # A project created from a local clone of the template names that folder, which no other PC has. When it isn't here,
    # the update moves the project to the template's address: the origin of -TemplateClone when that is an address, else
    # NCodeGroup/project-template. Get-TemplateUpdate.ps1 reads such a folder the same way, and
    # Set-TemplateSource in the template's tools/adopt/Adoption.psm1 cleans a clone's origin with the same patterns
    # (tests/Test-Adoption.ps1 checks); change them together.
    $remoteAddress = '^(?:[A-Za-z][A-Za-z0-9+.-]+://|gh:|[^@/\\\s]+@[^:/\\\s]+:)'
    $localSource = $null
    if ($src -and $src -notmatch $remoteAddress -and -not (Test-Path -LiteralPath $src -PathType Container)) {
        $cloneOrigin = if ($TemplateClone) { "$(git -C $TemplateClone config --get remote.origin.url 2>$null)".Trim() }
        # An https origin can carry a user name and token, which the committed answers mustn't.
        $cloneOrigin = $cloneOrigin -replace '^(https?://)[^/@]*@', '$1'
        # CI and a PC without the SSH key can't read an SSH address, so a GitHub one becomes its https address.
        $cloneOrigin = $cloneOrigin -replace '^(?:git@github\.com:|ssh://git@github\.com/)', 'https://github.com/'
        $localSource = $src
        $src = if ($cloneOrigin -match $remoteAddress) { $cloneOrigin } else { $movedSource }
    }

    if ($ownClone) {
        $TemplateClone = Join-Path ([IO.Path]::GetTempPath()) "project-template-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
        # A full clone: Copier renders versions from it and can't clone a blob-filtered clone; the template is small.
        git clone --quiet --no-checkout -- $src $TemplateClone 2>$null
        if ($LASTEXITCODE) { throw "Can't read the project template at $src. Updating needs read access to it; for its owner, Git's credentials (gh auth setup-git). Without access the project still works as it is: only template updates are unavailable." }
    }
    $to = if ($Ref) { $Ref } else { Get-NewestTag $TemplateClone }
    if (-not $to) { throw "The template at $src has no version tags." }

    # The update commits, and the default branch may accept changes only through pull requests.
    $branch = git branch --show-current
    $defaultRef = git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>$null
    $originBranch = if ($branch -in 'main', 'master') { git rev-parse --quiet --verify "refs/remotes/origin/$branch" 2>$null }
    $default = if ($defaultRef) { $defaultRef -replace '^origin/' } elseif ($originBranch) { $branch }
    if ($branch -and $branch -eq $default -and -not $NoCommit) { throw "$project is on $branch, its default branch, and the update commits. Update on a branch of its own: git switch -c build/project-template-$to — or stage the update here with -NoCommit." }

    # Hand over to the target version's copy of this script when it differs, so the newest update logic runs.
    # git show, not git checkout: checkout doesn't fetch the file in a blob-filtered clone, but show does.
    if (-not $HandedOff) {
        $nextText = (git -C $TemplateClone show "${to}:template/.template/Update-Project.ps1" 2>$null) -join "`n"
        if (-not $LASTEXITCODE -and $nextText -and $nextText.TrimEnd() -ne [IO.File]::ReadAllText($PSCommandPath).Replace("`r`n", "`n").TrimEnd()) {
            New-Item -ItemType Directory -Force $scratch | Out-Null
            $next = Join-Path $scratch 'Update-Project.ps1'
            [IO.File]::WriteAllText($next, "$nextText`n", [Text.UTF8Encoding]::new($false))
            "Handing the update over to the $to version of Update-Project.ps1."
            & $next -Path $project -Ref $to -Data $Data -NoCommit:$NoCommit -TemplateClone $TemplateClone -HandedOff
            exit $LASTEXITCODE
        }
    }

    # copier recopy and the renders below check out the project's version, which Git for Windows refuses when a name
    # in it is one Windows can't hold, such as the uses_node file names of v0.69.0 to v0.75.0: stop before any of them
    # runs.
    if ($IsWindows) {
        $badPath = Get-WindowsCheckoutProblem $TemplateClone $from
        if ($badPath) { throw "This project is on template $from, which Git for Windows can't check out: it refuses the path $badPath. The update starts by resetting the template-owned files to $from, so it can't run on Windows. Update once from Linux, macOS or WSL, such as with pwsh ./.template/Update-Project.ps1 in WSL; later updates run on Windows again." }
    }

    $skipFrom = @(Get-TemplateList $TemplateClone $from '_skip_if_exists')
    $projectOwned = @($skipFrom | ForEach-Object { $_.TrimStart('/') })
    $skipTo = @(Get-TemplateList $TemplateClone $to '_skip_if_exists')
    $merged = @(Get-TemplateList $TemplateClone $from '_merged_files')
    $mergedTo = @(Get-TemplateList $TemplateClone $to '_merged_files')
    # Files the project owns (its project_owned_files answer), merged or template-owned: updates leave them alone and
    # show the template's change, as for project-owned files.
    # -Data wins, because this update records it, and a single file becomes the list the answer must be.
    if ($Data.ContainsKey('project_owned_files')) { $Data['project_owned_files'] = @($Data['project_owned_files'] | Where-Object { $_ } | Select-Object -Unique) }
    $ownedFiles = @(if ($Data.ContainsKey('project_owned_files')) { $Data['project_owned_files'] } else { Get-AnswerList 'project_owned_files' })
    # Checked against the version the update moves to, so a file that version first adds or merges can be owned from
    # this update on; the update's own files can't be.
    $ownable = @(Get-RenderedFile $TemplateClone $to | Where-Object { Test-OwnableName $_ })
    $notOwnable = @($ownedFiles | Where-Object { $_ -notin $ownable })
    if ($notOwnable) { throw "project_owned_files names $($notOwnable -join ', '), which template $to doesn't render or the update itself needs. It can name any file template $to renders except .copier-answers.yml, .template-version and the files in .template/." }
    # The answers the template's documents and release workflows follow, in $Data so the update and every render take
    # them; -Data wins.
    # nuget_publisher names a library's own NuGet publishing workflows, which keeps publish.yml, release-provenance.yml
    # and raise-baseline.yml out.
    if ((Get-Answer 'nuget_package') -eq 'true' -and -not $Data.ContainsKey('nuget_publisher')) { $Data['nuget_publisher'] = Get-NuGetPublisherAnswer }
    # The GitHub repository the origin remote names, read once for the README header, the visibility read and the CodeQL
    # note.
    $originRepository = Get-RepositoryAnswer
    # A library's README header links its badges to the repository (the template's ADR-0055): take it from the origin
    # remote when the answers and -Data have none.
    if ((Get-Answer 'nuget_package') -eq 'true' -and -not "$(Get-Answer 'repository')".Trim() -and -not $Data.ContainsKey('repository')) {
        if ($originRepository) { $Data['repository'] = $originRepository }
    }
    # The workflows and a library's README badges name the default branch (the template's ADR-0060): take it from
    # origin/HEAD when the answers and -Data have none. Main is copier.yml's default, which the answers don't record.
    if (-not "$(Get-Answer 'default_branch')".Trim() -and -not $Data.ContainsKey('default_branch')) {
        $defaultBranch = Get-DefaultBranch
        if ($defaultBranch -and $defaultBranch -cne 'main') { $Data['default_branch'] = $defaultBranch }
    }
    $releasePolicy = Get-ReleasePolicyAnswer
    if ($releasePolicy -and -not $Data.ContainsKey('release_policy')) { $Data['release_policy'] = $releasePolicy }
    # README.md, CONTRIBUTING.md and docs/replies.md word the maintainers policy by whether the repository is private
    # (the template's ADR-0052).
    # Copier writes one only when the project lacks it and never deleted it, and then the private_repository answer
    # comes from GitHub, unless -Data gives it.
    $visibility = $null
    $visibilityFiles = @()
    # The policy the update records: -Data's, the project's, else copier.yml's default; the template's Adopt-Project.ps1
    # works out the adoption's the same way. Change both together.
    $policyAnswer = if ($Data.ContainsKey('contributions')) { "$($Data['contributions'])" } elseif ("$contributionsBefore".Trim()) { "$contributionsBefore".Trim() } elseif ($nugetAnswer -eq 'true') { 'curated' } else { 'maintainers' }
    if ($policyAnswer -eq 'maintainers' -and -not $Data.ContainsKey('private_repository')) {
        $visibilityFiles = @('README.md', 'CONTRIBUTING.md', 'docs/replies.md' | Where-Object { -not (Test-Path -LiteralPath $_) -and -not (git log --diff-filter=D --format=%h -1 -- $_) })
        if ($visibilityFiles) {
            $visibility = Get-RepositoryVisibility $originRepository
            if ($null -ne $visibility.Private) { $Data['private_repository'] = $visibility.Private }
        }
    }
    # A merged file the project rewrote shares few lines with the template's render of it, so the template's changes to
    # it conflict in unrelated places (copier-org/copier#2759): suggest the project_owned_files answer. Only a file the
    # template changed can conflict. The answers file as it is now, before the update changes it, is what an older
    # version that refuses a -Data value renders with in its place (Invoke-TemplateRender).
    New-Item -ItemType Directory -Force $scratch | Out-Null
    $answersBefore = Join-Path $scratch 'answers-before.yml'
    Copy-Item -LiteralPath (Join-Path $project '.copier-answers.yml') -Destination $answersBefore
    $rewritten = @()
    $fromRendered = $null
    $renderedFrom = Join-Path $scratch 'rendered\from'
    if ($from -ne $to) {
        try {
            $changedMerged = @(foreach ($source in git -C $TemplateClone diff --name-only $from $to -- template/ 2>$null) {
                    $file = ConvertTo-ProjectName $source
                    if ($file -in $merged -and $file -notin $ownedFiles -and (Test-Path -LiteralPath $file -PathType Leaf)) { $file }
                })
            # A renamed template source, such as one that gained .jinja, lists its file under both names: keep each file
            # once.
            $changedMerged = @($changedMerged | Select-Object -Unique)
            if ($changedMerged) { $fromRendered = Invoke-TemplateRender $from $renderedFrom -AllowAnswerFallback }
            if ($fromRendered) { $rewritten = @(Get-RewrittenFile $changedMerged $renderedFrom) }
            elseif ($changedMerged) { Write-Warning "Skipped the rewritten-file suggestion: without template $from rendered, the update can't tell which merged files this project rewrote." }
        }
        catch {
            Write-Warning "Skipped the rewritten-file suggestion: checking for merged files this project rewrote failed: $_"
            $rewritten = @()
        }
    }
    # Written after the hand-over, whose script makes these moves itself and refuses uncommitted changes, and after
    # every check that can stop the update, so a stopped update leaves the answers as they were.
    if ($oldSource -or $localSource) {
        $answersFile = Join-Path $project '.copier-answers.yml'
        $answersText = [IO.File]::ReadAllText($answersFile)
        [IO.File]::WriteAllText($answersFile, [regex]::Replace($answersText, '(?m)^_src_path:[^\r\n]*(?:\r?\n[ \t]+[^\r\n]*)*', "_src_path: $src"), [Text.UTF8Encoding]::new($false))
        if ($oldSource) {
            "The template moved to $movedSource; .copier-answers.yml now names it."
        }
        else {
            ".copier-answers.yml named the template by $localSource, a folder that isn't on this PC; it now names $src, so the project updates from any PC."
        }
    }
    # Copier writes the template's .gitignore over the project's before merging the project's edits back, then passes
    # every path Git reports as ignored to one `git apply` command, and the update sets an adopted .gitignore's kept
    # lines aside while Copier merges. Keep the project's whole .gitignore, kept lines included, in force through
    # info/exclude from the reset to the end of the run, or a folder only it ignores, such as node_modules/, is staged
    # with the reset, or is listed file by file and overflows Windows' command line. The copy sits between marker lines,
    # so a run that was killed before restoring info/exclude is cleaned up here; the outer finally restores it.
    $infoExclude = git rev-parse --path-format=absolute --git-path info/exclude
    $beginCopy = '# Update-Project.ps1: the project''s .gitignore, in force while Copier updates'
    $endCopy = '# Update-Project.ps1: end of the .gitignore copy'
    $excludeBefore = if (Test-Path -LiteralPath $infoExclude) {
        [regex]::Replace([IO.File]::ReadAllText($infoExclude), "(?s)\n$([regex]::Escape($beginCopy))\n.*?\n$([regex]::Escape($endCopy))\n", '')
    }
    $restoreExclude = $true
    $projectIgnore = Join-Path $project '.gitignore'
    if (Test-Path -LiteralPath $projectIgnore) {
        New-Item -ItemType Directory -Force (Split-Path $infoExclude) | Out-Null
        [IO.File]::WriteAllText($infoExclude, "$excludeBefore`n$beginCopy`n$([IO.File]::ReadAllText($projectIgnore))`n$endCopy`n")
    }
    $versionFileNew = $false
    $resetCommit = $null
    $keptPins = @()
    try {
        # Reset the template-owned files to the project's current version; what changes was edited or deleted here. A
        # file the project owns is left out, so its copy is never overwritten.
        $exclude = foreach ($file in $projectOwned + $merged + $ownedFiles) { '--exclude', "/$file" }
        $recopyData = @(Get-OptInData) + @(Get-LicenseData)
        Invoke-Copier recopy --force --quiet --vcs-ref :current: @recopyData @exclude
        $reset = @(Get-Change)
        # A file that the project's version skips, which the target version doesn't skip, merge or let the project own,
        # was never updated: one the project's version listed under _skip_if_exists, such as NCodeGroup.png, or one it
        # skipped only through a name without a /, which Copier matches in every folder, such as
        # docs/decisions/project-template/README.md. Copier would carry the project's copy over as a local edit, so
        # reset it to the project's version, as the recopy does the other template-owned files, and the update replaces
        # it; after $reset, so it is listed as refreshed, not as an edit. Compared by bytes, since a file such as
        # NCodeGroup.png isn't text.
        $stale = @(Get-RenderedFile $TemplateClone $from | Select-Object -Unique | Where-Object { (Test-CopierPattern $_ $skipFrom) -and -not (Test-CopierPattern $_ $skipTo) -and $_ -notin $merged -and $_ -notin $ownedFiles -and (Test-Path -LiteralPath $_ -PathType Leaf) })
        $refreshed = @()
        if ($stale) {
            if ($null -eq $fromRendered) { $fromRendered = Invoke-TemplateRender $from $renderedFrom -AllowAnswerFallback }
            if ($fromRendered) {
                $refreshed = @(foreach ($file in $stale) {
                        $src = Join-Path $renderedFrom $file
                        $dst = Join-Path $project $file
                        if ((Test-Path -LiteralPath $src -PathType Leaf) -and (Get-FileHash -LiteralPath $src).Hash -ne (Get-FileHash -LiteralPath $dst).Hash) { Copy-Item -LiteralPath $src -Destination $dst -Force; $file }
                    })
            }
            else { Write-Warning "Skipped refreshing $($stale -join ', '): without template $from rendered, the update can't reset them." }
        }
        # The template's Adopt-Project.ps1 ends these files with the repository's own lines under a "# Kept from …"
        # comment. Set them aside while Copier merges, so a template change to the file's last lines can't conflict with
        # them or take them into its conflict.
        $keptLines = @{}
        $droppedTextRules = @()
        foreach ($file in '.gitignore', '.gitattributes', '.editorconfig') {
            if ($file -notin $merged -or $file -in $ownedFiles -or -not (Test-Path -LiteralPath $file)) { continue }
            $text = [IO.File]::ReadAllText((Join-Path $project $file))
            $match = [regex]::Match($text, "(?m)^# Kept from this repository's own \S+ when it adopted the project template\r?$")
            if (-not $match.Success) { continue }
            $templatePart = $text.Substring(0, $match.Index).TrimEnd("`r", "`n")
            $keptLines[$file] = $text.Substring($templatePart.Length)
            # The template's Adopt-Project.ps1 leaves a catch-all text rule, such as "* text eol=lf", out of the lines
            # it keeps (Merge-AdoptedFile in the template's tools/adopt/Adoption.psm1), because Git uses the last rule
            # that matches and the rule would override the template's binary rules. A project adopted before it did
            # still has the rule: leave it out here too, and say so below. A deliberate copy of that pattern; change
            # both together.
            if ($file -eq '.gitattributes') {
                $keptSplit = $keptLines[$file] -split "`n"
                $catchAll = @($keptSplit | Where-Object { $_ -match '^\*\s+text(?:=auto)?(?:\s+eol=lf)?\s*$' })
                if ($catchAll) { $keptLines[$file] = ($keptSplit | Where-Object { $_ -notin $catchAll }) -join "`n"; $droppedTextRules = @($catchAll | ForEach-Object Trim) }
            }
            [IO.File]::WriteAllText((Join-Path $project $file), "$templatePart`n")
        }
        Add-UpdateChange $scratch
        $resetCommitted = [bool](git diff --cached --name-only)
        if ($resetCommitted) { git commit -q --no-verify -m 'Reset template-owned files'; if ($LASTEXITCODE) { throw 'Committing the reset failed.' }; $resetCommit = git rev-parse HEAD }

        $copierArgs = @('update', '--defaults', '--quiet', '--vcs-ref', $to)
        foreach ($k in $Data.Keys) { $copierArgs += '--data', "$k=$(ConvertTo-CopierValue $Data[$k])" }
        $copierArgs += @(Get-OptInData)
        $copierArgs += @(Get-LicenseData)
        # A project-owned file the project deleted stays deleted; Copier would otherwise create it again.
        $deleted = $projectOwned | Where-Object { -not (Test-Path -LiteralPath $_) -and (git log --diff-filter=D --format=%h -1 -- $_) }
        foreach ($file in $deleted) { $copierArgs += '--exclude', "/$file" }
        # A library whose own workflow already pushes NuGet packages gets no publish.yml, which would push them a second
        # time.
        $publishers = @(if ((Get-Answer 'nuget_package') -eq 'true') { Get-NuGetPublisher })
        $publishLeftOut = $publishers.Count -gt 0 -and -not (Test-Path -LiteralPath .github/workflows/publish.yml) -and '.github/workflows/publish.yml' -notin @($deleted)
        if ($publishLeftOut) { $copierArgs += '--exclude', '/.github/workflows/publish.yml' }
        # A project whose own workflow already runs CodeQL on pull_request gets no codeql.yml, which would analyze each
        # commit a second time under the same categories (the template's ADR-0047).
        $codeqlWorkflows = @(Get-CodeQLWorkflow)
        $codeqlLeftOut = $codeqlWorkflows.Count -gt 0 -and -not (Test-Path -LiteralPath .github/workflows/codeql.yml) -and '.github/workflows/codeql.yml' -notin @($deleted)
        if ($codeqlLeftOut) { $copierArgs += '--exclude', '/.github/workflows/codeql.yml' }
        # A project with a dev container of its own keeps it alone, without the template's dev container files beside it
        # (the template's ADR-0062).
        $devContainer = Get-DevContainerLeftOut @($deleted)
        foreach ($file in $devContainer.Files) { $copierArgs += '--exclude', "/$file" }
        # A file the project owns, merged or template-owned, stays as it is; its template change is shown below.
        foreach ($file in $ownedFiles) { $copierArgs += '--exclude', "/$file" }
        $versionFileNew = -not (Test-Path -LiteralPath version.json) -and 'version.json' -notin @($deleted)
        Invoke-Copier @copierArgs

        # Put the kept lines back at the end, after any conflict.
        foreach ($file in $keptLines.Keys) {
            $full = Join-Path $project $file
            if (Test-Path -LiteralPath $full) { [IO.File]::WriteAllText($full, [IO.File]::ReadAllText($full).TrimEnd("`r", "`n") + $keptLines[$file]) }
        }

        # Each block the template owns in a library's README.md and package readmes is the template's, and every other
        # line the project's (the template's ADR-0055 and ADR-0061): render each again from the answers. -Render adds no
        # block: a file without the markers is left as it is, and so is one with only one of them; Get-ReadmeNote names
        # what it lacks.
        $readmeCheck = Join-Path $project '.template/Test-Readme.ps1'
        if (Test-Path -LiteralPath $readmeCheck) {
            $actions = $env:GITHUB_ACTIONS
            try {
                $env:GITHUB_ACTIONS = $null
                & (Get-Process -Id $PID).Path -NoProfile -File $readmeCheck -Root $project -Render | Out-Null
                $code = $LASTEXITCODE
            }
            finally { $env:GITHUB_ACTIONS = $actions }
            if ($code) { throw "Rendering the template's blocks of README.md again failed: .template/Test-Readme.ps1 -Render exited with code $code." }
        }

        # Put back each action pin the project moved past the new version's (Restore-NewerPin, #495), so the update
        # never downgrades one.
        if ($resetCommit) {
            $keptPins = @(foreach ($change in $reset) { if ($change.Kind -eq 'modified') { Restore-NewerPin $change.File $resetCommit $head } })
        }

        # Drop the reset commit but keep its changes, and any conflict, in the index and the working tree.
        if ($resetCommitted) { git update-ref HEAD $head; if ($LASTEXITCODE) { throw 'Removing the reset commit failed.' } }
    }
    catch {
        git reset -q --hard $head; git clean -fdq
        throw
    }

    # version.json this update added starts after the newest release (Update-VersionFile, ADR-0138).
    $versionFile = if ($versionFileNew -and (Test-Path -LiteralPath version.json -PathType Leaf)) { Update-VersionFile }
    $conflicts = @(git diff --name-only --diff-filter=U)
    if (-not $conflicts) {
        Add-UpdateChange $scratch
        # Executable on Linux and macOS; Windows doesn't record the bit on its own.
        if (Test-Path -LiteralPath .githooks/pre-push) { git update-index --chmod=+x .githooks/pre-push }
    }
    else {
        # git add -A or git add -u would mark the conflicted files resolved, conflict markers and all, so stage every
        # other change to a tracked file by name, as the update left it: the files the reset changed, whose index
        # otherwise keeps the reset's version, and the files Copier changed or deleted, whose deletion a commit that
        # stages only the files that still exist would otherwise leave out. A list file, as in Add-NewFile, so a long
        # list can't overflow Windows' command line.
        $unmerged = @((git -c core.quotePath=false diff --name-only --diff-filter=U -z) -split "`0" | Where-Object { $_ })
        $restage = @((git -c core.quotePath=false diff --name-only --no-renames -z) -split "`0" | Where-Object { $_ -and $_ -notin $unmerged } | Select-Object -Unique)
        if ($restage) {
            New-Item -ItemType Directory -Force $scratch | Out-Null
            $list = Join-Path $scratch 'restage.txt'
            [IO.File]::WriteAllText($list, ($restage -join "`0"), [Text.UTF8Encoding]::new($false))
            git --literal-pathspecs add -u --pathspec-from-file=$list --pathspec-file-nul
            if ($LASTEXITCODE) { throw 'Staging the update around its conflicts failed.' }
        }
        # The files the update added are staged too, so git add -u after the conflicts are resolved stages the whole
        # update.
        Add-NewFile $scratch
    }
    # Enable the template's versioned hooks in this clone, unless it already has a hooks path or runs hooks another way
    # (Get-GitHooksSetup): then warn with how to run them.
    if (Test-Path -LiteralPath .githooks) {
        $hooksSetup = Get-GitHooksSetup
        if ($hooksSetup.HooksPath) { git config core.hooksPath .githooks }
        elseif ($hooksSetup.Note) { Write-Warning $hooksSetup.Note }
    }
    $projectOwnedChanged = @(if ($from -ne $to) {
            $changedOwned = @(foreach ($source in git -C $TemplateClone diff --name-only $from $to -- template/ 2>$null) {
                    $file = ConvertTo-ProjectName $source
                    if (((Test-CopierPattern $file $skipTo) -or $file -in $ownedFiles) -and (Test-Path -LiteralPath $file)) { [pscustomobject]@{ File = $file; Source = $source } }
                })
            # A renamed template source lists its file twice: show the file once, with every source.
            foreach ($group in $changedOwned | Group-Object File) { [pscustomobject]@{ File = $group.Name; Source = @($group.Group | ForEach-Object Source) } }
        })

    # A success ends with exit 0, not return, which would hand a caller that runs this with & the exit code of the last
    # git command, such as git apply --check's 1 for a hunk the project lacks.
    if (-not (git status --porcelain)) { "Already up to date: template $to."; if ($requestedData.Count) { "-Data changed no answer: .copier-answers.yml already held each value it gives, so no file was rendered again. A file those answers gate keeps the version it was rendered from, which is older than template $to when a merge, not an update, moved the _commit in .copier-answers.yml." }; Get-ReleasePolicyNote; Get-LicenseWarning; Get-BadgeReminder; Get-ReadmeNote; Get-ImmutableReleaseNote $false; Get-CodeReviewNote $originRepository; Get-CodeQLVisibilityNote $originRepository; exit 0 }
    # The files the template owns in this project, which a project's own check reads rather than keep a list of its own
    # that drifts: each file template $to renders that the project has, but the files it skips or merges and those the
    # project owns, one per line in ordinal order. It is written and staged before the listing, which then names it as
    # it names every other file the update stages; the list leaves itself out, as a file no template version renders.
    [string[]]$templateOwned = @(Get-RenderedFile $TemplateClone $to | Where-Object { -not $_.Contains('{') -and $_ -notin $mergedTo -and $_ -notin $ownedFiles -and -not (Test-CopierPattern $_ $skipTo) -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -Unique)
    [Array]::Sort($templateOwned, [StringComparer]::Ordinal)
    [IO.File]::WriteAllText((Join-Path (Get-Location).ProviderPath '.template/template-owned.txt'), ((@($templateOwned) + '') -join "`n"), [Text.UTF8Encoding]::new($false))
    git add -- .template/template-owned.txt
    if ($LASTEXITCODE) { throw 'Staging .template/template-owned.txt failed.' }
    $changes = @(Get-Change)
    "Template $from -> ${to}:"
    $changes | Sort-Object Kind, File | ForEach-Object { '  {0,-9} {1}' -f $_.Kind, $_.File }
    # A file the update leaves as the project had it lost nothing, such as a local edit the new version also makes or a
    # deleted file it also deletes: list only the files that differ from the commit the update started from.
    # An edited file whose every changed line the update keeps lost nothing either (Test-EditKept), such as a pin bump
    # the new version also makes beside changes of its own (#488).
    $differs = @((git -c core.quotePath=false diff --name-only --no-renames -z $head) -split "`0" | Where-Object { $_ })
    $edited = @($reset | Where-Object { $_.Kind -ne 'added' -and $_.File -in $differs -and -not ($_.Kind -eq 'modified' -and $resetCommit -and (Test-EditKept $_.File $resetCommit $head)) } | ForEach-Object File)
    $restored = @($reset | Where-Object { $_.Kind -eq 'added' -and $_.File -in $differs } | ForEach-Object File)
    $refreshed = @($refreshed | Where-Object { $_ -in $differs })
    if ($edited) { ''; 'Local edits discarded — these files are the template''s; make the change in a project file instead:'; $edited | ForEach-Object { "  $_" } }
    if ($keptPins) { ''; 'Kept — action pins this project moved past the template''s, such as a Dependabot bump; the template''s older pin would downgrade them:'; $keptPins | ForEach-Object { "  $($_.File): $($_.Action) $($_.Kept), where the template pins $($_.Template)" } }
    if ($restored) { ''; 'Restored — these files are the template''s, so the project can''t delete them:'; $restored | ForEach-Object { "  $_" } }
    if ($droppedTextRules) { ''; "Left out of the lines .gitattributes kept from this repository at adoption: its catch-all text rule ($($droppedTextRules -join '; ')). Git uses the last rule that matches, so the rule overrode the template's binary rules, such as *.png binary and *.ico binary, and git add dropped the CR of each CR LF pair in a binary file it staged. Check the binary files committed while the rule applied, and replace any that no longer open." }
    if ($refreshed) { ''; 'Refreshed — these files are the template''s, but earlier template versions never updated them; a local edit to one is discarded, so make the change in a project file instead:'; $refreshed | ForEach-Object { "  $_" } }
    $shown = @()
    if ($projectOwnedChanged) {
        # Render both versions with the project's answers, so the diffs show what the project would get, not Jinja.
        New-Item -ItemType Directory -Force $scratch | Out-Null
        $renderedTo = Join-Path $scratch 'rendered\to'
        $rendered = $(if ($null -ne $fromRendered) { $fromRendered } else { Invoke-TemplateRender $from $renderedFrom -AllowAnswerFallback }) -and (Invoke-TemplateRender $to $renderedTo)
        $empty = Join-Path $scratch 'empty'
        [IO.File]::WriteAllText($empty, '')
        $shown = foreach ($changed in $projectOwnedChanged) {
            if ($rendered) {
                $old = Join-Path $renderedFrom $changed.File
                $new = Join-Path $renderedTo $changed.File
                $diff = git diff --no-index --no-color --unified=1 -- $(if (Test-Path -LiteralPath $old) { $old } else { $empty }) $(if (Test-Path -LiteralPath $new) { $new } else { $empty })
                $title = "  $($changed.File):"
            }
            else {
                $diff = git -C $TemplateClone diff --no-color --unified=1 $from $to -- $changed.Source
                $title = "  $($changed.File), from the template source $($changed.Source -join ', '), which Copier couldn't render with this project's answers:"
            }
            # Leave out a hunk the project's file already has, and mark one whose lines it holds elsewhere; a file left
            # with none isn't shown.
            $hunk = @(
                $current = @()
                foreach ($line in @($diff | Where-Object { $_ -is [string] }) + '@@') {
                    if ($line.StartsWith('@@')) {
                        if ($current) { $(if ($rendered) { Get-UnheldHunk $changed.File $current $scratch $new } else { $current }) | ForEach-Object { "    $_" } }
                        $current = @()
                    }
                    if ($current -or $line.StartsWith('@@')) { $current += $line }
                }
            )
            if ($hunk) { [pscustomobject]@{ Title = $title; Lines = $hunk; File = $changed.File } }
        }
        if ($shown) {
            ''
            "The template changed these project-owned files since ${from}. They weren't touched; copy over what you want:"
            foreach ($file in $shown) { ''; $file.Title; $file.Lines }
        }
    }

    # A conflict in a file the target version owns, neither merged nor project-owned there, comes from the project's own
    # copy of it, such as a build/dod.ps1 the template now adds: the project_owned_files answer keeps that copy.
    $ownedConflicts = @()
    if ($conflicts) {
        $ownedConflicts = @($conflicts | Where-Object { $_ -in $ownable -and $_ -notin $mergedTo -and -not (Test-CopierPattern $_ $skipTo) })
    }
    $ownedCommand = "  .\.template\Update-Project.ps1 -Data @{ project_owned_files = $((@($ownedFiles) + $rewritten + $ownedConflicts | Select-Object -Unique | ForEach-Object { "'$_'" }) -join ', ') }"
    if ($rewritten) {
        ''
        "These merged files share less than half their lines with the template's version, so the project seems to have replaced them, and the template's changes to them can conflict in unrelated places:"
        $rewritten | ForEach-Object { "  $_" }
        if (-not $ownedConflicts) { "To make them project-owned, so updates leave them alone and show the template's changes instead, run the update with (after abandoning it with git reset --hard; git clean -fd if it stops with a conflict below):"; $ownedCommand }
    }
    if ($ownedConflicts) {
        ''
        "These files are template-owned in ${to}, and this project has its own version of each, so they conflict:"
        $ownedConflicts | ForEach-Object { "  $_" }
        "To keep the project's versions, make them project-owned$(if ($rewritten) { ', with the merged files above,' }) so updates leave them alone and show the template's changes instead. Abandon this update with git reset --hard; git clean -fd, then run:"
        $ownedCommand
    }

    # A library release built with a higher AssemblyVersion than build/ProjectTemplate.props pins
    # (Get-AssemblyVersionFloor), in a library without version.json, whose assemblyVersion holds it instead.
    $floor = if (-not (Test-Path -LiteralPath version.json)) { Get-AssemblyVersionFloor }
    if ($floor) {
        ''
        "$($floor.Tag) was released with AssemblyVersion $($floor.AssemblyVersion), and build/ProjectTemplate.props gives every $($floor.Major).x release $($floor.Major).0.0.0, which an application compiled against $($floor.AssemblyVersion) can't load. Until the next major version, set it in Directory.Build.props, after the import of build/ProjectTemplate.props (ADR-0136):"
        "  <PropertyGroup><AssemblyVersion>$($floor.AssemblyVersion)</AssemblyVersion></PropertyGroup>"
    }
    if ($versionFile) {
        ''
        $versionLine = 'Added version.json, which Nerdbank.GitVersioning now builds every assembly''s and package''s version from (the template''s ADR-0138, in docs/decisions/project-template/).'
        $versionLine += if ($versionFile.Version) { " Its version is $($versionFile.Version), the patch after $($versionFile.Tag): the next plan with a Release: line sets it to that release's version." } else { ' Its version is 0.1.0, as the project has no release tag yet.' }
        if ($versionFile.AssemblyVersion) { $versionLine += " Its assemblyVersion is $($versionFile.AssemblyVersion) with precision $($versionFile.Precision), the AssemblyVersion the current major version's releases need; the change that starts the next major version sets it to { `"precision`": `"major`" }." }
        $versionLine
    }
    if ((Test-Path -LiteralPath version.json) -and (Test-Path -LiteralPath Directory.Build.props -PathType Leaf) -and (Get-Content -LiteralPath Directory.Build.props -Raw) -match '<AssemblyVersion[\s>]') {
        ''
        'Directory.Build.props sets AssemblyVersion, which version.json''s assemblyVersion sets once Nerdbank.GitVersioning builds the project (the template''s ADR-0138): delete it from Directory.Build.props.'
    }
    # A library with its own NuGet publishing workflow (Get-NuGetPublisher).
    if ($publishLeftOut) {
        ''
        "Left out .github/workflows/publish.yml: $($publishers -join ', ') already push NuGet packages, and a published release would run both. To publish through publish.yml instead, with nuget.org trusted publishing, delete $($publishers -join ', ') and run the update again. The update also leaves out release-provenance.yml and raise-baseline.yml, which only publish.yml calls, deleting them where an earlier update added them, and renders the documents it adds, and the template changes it shows, with $($publishers -join ', ') in place of publish.yml (the nuget_publisher answer)."
    }
    elseif ($publishers.Count -gt 0 -and (Test-Path -LiteralPath .github/workflows/publish.yml)) {
        ''
        "Both .github/workflows/publish.yml and $($publishers -join ', ') push NuGet packages, so a published release runs both. Keep one: delete publish.yml, or move the publishing into it and delete the others."
    }
    # A project whose own workflow runs CodeQL (Get-CodeQLWorkflow).
    if ($codeqlLeftOut) {
        ''
        "Left out .github/workflows/codeql.yml: $($codeqlWorkflows -join ', ') already run CodeQL on pull requests, and two CodeQL workflows would analyze each commit twice under the same categories. To run CodeQL through the template's codeql.yml instead, which analyzes every pull request, a fork's too (the template's ADR-0044, in docs/decisions/project-template/), delete $($codeqlWorkflows -join ', ') and run the update again."
    }
    # A project with a dev container of its own (Get-DevContainerLeftOut).
    if ($devContainer.Files) {
        ''
        "Left out $($devContainer.Files -join ' and '): the project's own dev container, $($devContainer.Configs -join ', '), stays as it is, and the update adds none of the template's beside it (the template's ADR-0062, in docs/decisions/project-template/). Its setup can run .template/Initialize-DevContainer.ps1, which installs the project's tools and packages as .github/workflows/copilot-setup-steps.yml does.$(if ('.devcontainer/Dockerfile' -in $devContainer.Files) { ' Without a .devcontainer/Dockerfile of the project''s own, delete the docker entry for /.devcontainer from .github/dependabot.yml.' }) To take the template's dev container instead, delete $($devContainer.Configs -join ', ') and run the update again."
    }
    # A library's publish.yml without the trigger tag-release.yml starts it with: a release that workflow publishes
    # would ship no packages.
    if ((Test-Path -LiteralPath .github/workflows/tag-release.yml) -and (Test-Path -LiteralPath .github/workflows/publish.yml) -and @(Get-WorkflowEvents (Get-Content -LiteralPath .github/workflows/publish.yml -Raw)) -notcontains 'workflow_dispatch') {
        ''
        '.github/workflows/publish.yml has no workflow_dispatch trigger. .github/workflows/tag-release.yml publishes each release with the workflow''s token, which starts no other workflow, so it starts publish.yml through workflow_dispatch, and until publish.yml has that trigger, a release ships no packages. Add the trigger with a required tag input to its on: section, read the tag from inputs.tag when the run has no release, and check out refs/tags/<tag>, as the publish.yml the project template gives a .NET library on GitHub does (the template''s ADR-0137, which such a library has in docs/decisions/project-template/).'
    }
    Get-ReleasePolicyNote
    Get-PublisherDispatchNote
    Get-ReleaseWorkflowNote
    Get-ReleaseFollowerNote
    Get-CiCallNote
    Get-CiJobNote
    Get-CiPermissionNote
    Get-CalledWorkflowPermissionNote
    Get-ReleaseLineDocNote
    Get-CodeQLVisibilityNote $originRepository
    $offered = [bool]@($shown | Where-Object { $_.File -eq 'SECURITY.md' } | ForEach-Object Lines | Where-Object { $_ -match '^\s*\+Releases are immutable' }).Count
    Get-ImmutableReleaseNote $offered
    Get-CodeReviewNote $originRepository
    # A publish.yml that doesn't call one of the release follow-ups, or either (ADR-0151): they no longer start on
    # workflow_run, so a release misses what each one it doesn't call makes.
    $publishText = if (Test-Path -LiteralPath .github/workflows/publish.yml) { Get-Content -LiteralPath .github/workflows/publish.yml -Raw } else { '' }
    if ($publishText -and (((Test-Path -LiteralPath .github/workflows/release-provenance.yml) -and $publishText -notmatch '(?m)^\s+uses:\s*\./\.github/workflows/release-provenance\.yml\s*(#.*)?$') -or ((Test-Path -LiteralPath .github/workflows/raise-baseline.yml) -and $publishText -notmatch '(?m)^\s+uses:\s*\./\.github/workflows/raise-baseline\.yml\s*(#.*)?$'))) {
        ''
        '.github/workflows/publish.yml doesn''t call .github/workflows/release-provenance.yml or .github/workflows/raise-baseline.yml, or both, which no longer start on workflow_run, since GitHub starts none for the run tag-release.yml starts: until it calls each, no release gets the provenance or the baseline pull request the missing one makes. Add the provenance and baseline jobs of the template''s publish.yml (the template''s ADR-0151). To attest an earlier release while its Publish packages run''s artifact is kept (14 days): gh workflow run release-provenance.yml -f tag=<tag> -f run-id=<run id>'
    }
    # A library without a package validation baseline (ADR-0147): name the published version to set, except in a
    # pre-release project, which sets none before its first stable release (ADR-0157).
    if ((Get-Answer 'nuget_package') -eq 'true') {
        if (-not (Test-PackageValidationBaseline) -and -not (Test-PreReleaseProject)) {
            foreach ($published in @(Get-PublishedPackageVersion)) {
                Write-Warning "$($published.Id) is published on nuget.org at $($published.Version). The template now validates every pack against the last published package (ADR-0147): set <PackageValidationBaselineVersion>$($published.Version)</PackageValidationBaselineVersion> in Directory.Build.props after the import, or in the project's file."
            }
        }
    }
    # The stale NuGet logistics of an older library (ADR-0149): named, never fixed.
    $logistics = @(if ((Get-Answer 'nuget_package') -eq 'true') { Get-NuGetLogistics })
    if ($logistics.Count) {
        ''
        'Stale NuGet logistics, which the template now makes or checks itself:'
        foreach ($finding in $logistics) { "  - $($finding.Message)" }
        'To fix them in the repository, run:'
        "  /plan-migration Bring the NuGet logistics up to the template: $(($logistics.Kind | Select-Object -Unique) -join ', ')"
    }
    Get-PackageMetadataNote @(if ((Get-Answer 'nuget_package') -eq 'true') { Get-PackageMetadataDrift })
    # A project that has just turned the C# formatter on: the files IDE0073 now fails (Get-CSharpFileWithoutHeader).
    if ($Data.ContainsKey('csharp_format') -and (Get-Answer 'csharp_format') -eq 'true') {
        $headerless = @(Get-CSharpFileWithoutHeader)
        if ($headerless.Count -gt 0) {
            ''
            "csharp_format is on, and $($headerless.Count) C# file$(if ($headerless.Count -ne 1) { 's' }) don't start with the header .editorconfig sets (file_header_template): IDE0073 is a warning, which fails the build, for each. Rewrite each once, as the template's ADR-0148 describes: replace its old header, such as a #region Copyright Preamble block, with the header's lines as // comments, and drop a UTF-8 byte order mark. $(($headerless | Select-Object -First 5) -join ', ')$(if ($headerless.Count -gt 5) { ', ...' })"
        }
    }
    $wrappers = @(Get-CSharpierWrapper $ownable)
    if ($wrappers.Count -gt 0) {
        ''
        "These build scripts of the project's own run dotnet csharpier check, which build/dod.ps1 already runs in its Format stage now that .config/dotnet-tools.json names CSharpier (the template's ADR-0148): $($wrappers -join ', '). Drop that check from them, and update any comment or decision record of the project's that says build/dod.ps1 doesn't check the formatting."
    }
    if (Test-Path -LiteralPath version.json) {
        # Nerdbank.GitVersioning ignores -p:Version, and without PublicRelease it adds a -g<commit> suffix.
        if ((Test-Path -LiteralPath .github/workflows/publish.yml) -and (Get-Content -LiteralPath .github/workflows/publish.yml -Raw) -notmatch 'PublicRelease=true') {
            ''
            '.github/workflows/publish.yml packs without -p:PublicRelease=true. Nerdbank.GitVersioning takes each package''s version from version.json and ignores -p:Version, and without PublicRelease it adds a -g<commit> suffix, so the check that every package has the tag''s version stops each release before it publishes. Add -p:PublicRelease=true to its dotnet test and dotnet pack commands, as the publish.yml the project template gives a .NET library on GitHub does (the template''s ADR-0138, in docs/decisions/project-template/).'
        }
        Get-GitVersioningWorkflowNote
        $gitVersioning = @(Get-GitVersioningReference)
        if ($gitVersioning.Count -gt 0) {
            ''
            "These files reference Nerdbank.GitVersioning, which build/ProjectTemplate.props references too, as a library's does once version.json exists (the template's ADR-0138): $($gitVersioning -join ', '). A second reference fails the build (NU1504, NU1506): delete the project's own PackageReference of it, and its own PackageVersion of it in Directory.Packages.props, keeping the template's."
        }
    }

    Get-AttributionCheckNote $changes
    Get-CodeQLWorkflowNote $changes $originRepository
    Get-BaselineNote $originRepository (Get-Answer 'repository')
    Get-DevContainerNote $changes
    Get-PowerShellFloorNote
    Get-ChangelogEntriesNote $changes $ownable
    Get-ContributionsNote $contributionsBefore
    Get-PackageManagerNote $managerBefore
    if ($visibility -and $null -eq $visibility.Private) { $written = @($visibilityFiles | Where-Object { Test-Path -LiteralPath $_ }); if ($written) { Get-VisibilityNote $visibility.Reason $written } }
    Get-LicenseWarning
    Get-BadgeReminder
    Get-ReadmeNote

    # Version tags the changelog has no section for, such as releases from before it started (Get-ChangelogBackfill).
    $backfill = Get-ChangelogBackfill
    if ($backfill.Range -ne '-') {
        ''
        "Version tags without a section in $($backfill.File): $($backfill.Range). To give the changelog the project's full release history, in the repository, run:"
        "  /plan-migration Backfill $($backfill.File) from the releases $($backfill.Range)"
    }
    $message = "Update from project-template $to"
    if ($conflicts) {
        ''
        "$($conflicts.Count) file(s) conflict: the template and this project changed the same lines. In each, keep the right lines and delete the <<<<<<<, ======= and >>>>>>> marker lines. Then:"
        '  git add -u'
        '  git diff --cached --check     # prints any marker you missed'
        "  git commit -m `"$message`""
        'To abandon the update instead: git reset --hard; git clean -fd'
        exit 1
    }
    if ($NoCommit) { ''; "Staged for review: git diff --cached, then git commit -m `"$message`""; exit 0 }
    git commit -q -m $message
    if ($LASTEXITCODE) { throw 'The commit failed.' }
    ''
    "Committed `"$message`". Review it with: git show --stat"
    exit 0
}
finally {
    if ($restoreExclude) {
        if ($null -eq $excludeBefore) { Remove-Item -LiteralPath $infoExclude -Force -ErrorAction SilentlyContinue }
        else { [IO.File]::WriteAllText($infoExclude, $excludeBefore) }
    }
    Pop-Location
    try { [Console]::OutputEncoding = $outputEncoding } catch { Write-Verbose "Couldn't restore the console's output encoding: $_" }
    if ($ownClone -and $TemplateClone -and (Test-Path -LiteralPath $TemplateClone)) { Remove-Item -LiteralPath $TemplateClone -Recurse -Force -ErrorAction SilentlyContinue }
    $env:COPIER_CACHE_DIR = $copierCacheBefore
    if (Test-Path -LiteralPath $scratch) { Remove-Item -LiteralPath $scratch -Recurse -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $scratch) { Write-Warning "Couldn't delete the update's temporary folder, which holds Copier's copy of the template; delete it by hand: $scratch" }
}
