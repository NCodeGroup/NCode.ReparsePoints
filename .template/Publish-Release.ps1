# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Tag and publish the release the changelog's newest section names, once the remote has no tag for it.

.DESCRIPTION
    .github/workflows/tag-release.yml, the Tag and publish release workflow, runs this on each push to main when
    AGENTS.md's Landing section says release: tag or tag+release, so a plan's release is tagged and published as soon as
    its pull request merges, with nothing left for a person or an agent to run. That includes a plan landed from a
    Claude Code cloud session, whose GitHub proxy refuses a tag push and GitHub's GraphQL API, which `gh release create`
    uses. It reads and publishes the release through GitHub's REST API, so it runs in such a session too.

    GitHub can delay or drop the push event that starts the workflow, so it also runs every hour, and a run that no push
    started finds the release's commit with -Find (the template's ADR-0016).

    It reads the release, changelog and pre-release lines of the ## Landing section of AGENTS.md, as Get-PlanState.ps1
    does. release: none publishes nothing, tag pushes the tag alone, and tag+release also publishes the GitHub release.
    The version is the changelog's newest release heading, `## [<number>] - <date>`, with a v before the number, as
    /ship-plan names it, unless the remote's version tags have no v. Its section, without the heading, is the release's
    notes: up to the next `## ` heading or the link reference definitions that end a Keep a Changelog file. When the
    merged pull request's description also has a `Release:` line, which /ship-plan writes, that names another version,
    it fails. It also fails, tagging nothing, when the `Release:` line carries a prerelease label such as -alpha or
    -rc.1: a release's version is major.minor.patch with no label (the template's ADR-0075), and a changelog heading
    with a label tags nothing. When the commit has a version.json whose version isn't the release's, or that Git can't
    read, it fails without tagging. With pre-release: untracked and no release heading, the version is the pull
    request's `Release:` line and the notes are the `## [Unreleased]` section. With no such line, or with pre-release:
    tracked and no release heading, it publishes nothing and leaves the release to /ship-plan. The merged pull request
    is the one GitHub's commits/<sha>/pulls endpoint returns whose merge_commit_sha is -Commit. A pull request without a
    Release: line, such as a plan's that changes nothing a release ships, tags and publishes nothing once the newest
    section's release is done, its tag on the remote and its GitHub release published, and its changelog entries wait
    under ## [Unreleased] for the next release. When that earlier release's tag or GitHub release is still missing, such
    as after its own run failed, a later merge's run tags or publishes it, as any run does.

    It tags -Commit, the commit the pull request merged as, with an annotated tag, and only when the version is newer
    than every version tag the remote has, so an edit to an older section tags nothing. It's safe to run again: a tag
    the remote has is never moved and a release GitHub has is never changed, so /ship-plan run after the merge finds
    both done, and a run that stopped after the tag publishes the release the next time. -WhatIf says what it would do
    and pushes and publishes nothing.

    Where the commit has changelog.d/README.md and the merged pull request has a `Release:` line, the push releases the
    plan's entry files instead of a changelog section (the template's ADR-0081). The version is the one a tag on the
    commit already has; else the `Release:` version, when it is newer than every version tag; else the newest version
    tag raised as /ship-plan raises a plan's version: patch, else minor, else major. The notes are each
    changelog.d/<name>.md that the previous version tag's commit lacks, plus each line `## [Unreleased]` gained since
    that tag, merged under one heading per group in Keep a Changelog order. A shallow clone fetches that tag's commit.
    When the newest section of the changelog has no tag yet, that section is released as before.

    A merge whose pull request has a `Release:` line and that a later release's commit contains, as after its own run
    was cancelled, gets no tag of its own: that later release is its release, the lowest version tag on the remote whose
    commit contains it (the template's ADR-0963). The script says so and, with release: tag+release, publishes that
    version's GitHub release when it is missing. A shallow clone fetches the history it lacks to tell, unless the commit
    is still the remote's newest, and a read of it that fails stops the script without tagging.

    GitHub refuses a release whose description is longer than 125,000 characters. When the notes are longer, as a
    pre-release project's whole [Unreleased] catalog can be, the release's description links the notes' section of the
    changelog at the tag, <web>/blob/<tag>/<changelog>#<anchor>, and says why, and the notes are attached as
    release-notes-<tag>.md: the release is drafted, given the file and then published, since an immutable release
    refuses a file attached after it is published (the template's ADR-0028). When attaching or publishing fails, it
    deletes the draft, so the next run publishes the release. It reads the repository's web address for that link
    before it tags, so a release it can't publish leaves no tag.

    Each read of GitHub, of a merged pull request, a release, the repository's address or a workflow's runs, that fails
    without a 4xx status, such as with a 5xx error GitHub gives for a moment or a network error, is made again, up to
    three reads in all (see -RetryPause), so one such failure doesn't stop the release; a 4xx answer fails at once.

    When GitHub refuses the tag because the default branch has moved on to a commit that changes a workflow file, which
    the workflow's token may not do, it fails naming the file and the commands that tag the commit from a person's
    clone, after which Re-run failed jobs, or /ship-plan, finishes the release.

    A .NET library's publishing workflow runs on a published release, but a release made with the workflow's
    GITHUB_TOKEN starts no other workflow. So after it publishes a release, it starts each workflow the nuget_publisher
    answer in .copier-answers.yml names, a library's own, or else .github/workflows/publish.yml, when the project has
    it, with a workflow_dispatch event on the tag, passing the tag as the tag input when the workflow declares one. It
    fails, naming the trigger, when one of them has no workflow_dispatch trigger, and naming the answer when a workflow
    the answer names doesn't exist. Where the project builds a container image, it also starts
    .github/workflows/publish-image.yml the same way, with the tag as input, and fails naming the trigger when it has
    none (the template's ADR-0071). Where the project has no publish-image.yml but builds Helm charts, it starts
    .github/workflows/publish-chart.yml instead, the same way; with both, publish-image.yml starts publish-chart.yml
    itself once every image is recorded (the template's ADR-0076).

    A re-run of the job, which GitHub numbers as a later attempt in GITHUB_RUN_ATTEMPT, finds the release an earlier
    attempt published: it starts each of these workflows that has no run on the tag yet, as its read of the workflow's
    runs on the tag says, so a re-run after a dispatch that failed publishes the packages. A read of the runs that fails
    stops it, naming the call.

    With -Fold it moves the entry files that releases published into the changelog instead (see -Fold), and with -Notes
    it writes a version's notes to a file (see -Notes).

.PARAMETER Commit
    The commit to tag: in the workflow, the commit the push made main point to.

.PARAMETER Remote
    The remote whose tags count and that gets the tag.

.PARAMETER Gh
    The gh command that reads and publishes the release; the tests pass a stand-in.

.PARAMETER Policy
    Print the release policy, none, tag or tag+release, from the release line of the ## Landing section of AGENTS.md,
    none when AGENTS.md or the line is missing, and exit without reading the changelog, calling gh or tagging. It fails
    on any other value. .github/workflows/tag-release.yml runs it in a job that can only read, and runs the job that
    tags and publishes only for tag or tag+release.

.PARAMETER Sign
    Sign the tag, with git tag -s and the signing program Git is set up with, such as the gitsign that tag-release.yml
    sets up in a public repository (the template's ADR-0028). Without it the tag is annotated and unsigned.

.PARAMETER Find
    Print the commit to tag and publish for a run that no push started, the hourly run or one started by hand, or
    nothing when there is none, and exit without tagging or publishing; every other line goes to the host. The commit
    landed the release the changelog's newest section names at -Commit, the default branch's newest commit: the first
    commit on its first-parent history whose newest section is that version, or, when a pull request was rebased onto
    the branch, the commit that pull request merged as. It is never a later commit, so nothing merged after a release is
    released under its version. In a pre-release project with no release section, it is the newest commit, among the
    last 100 on the first-parent history and back to the newest version tag, whose merged pull request has a Release:
    line. In a project with changelog.d/README.md, a release whose version has no section tag yet is found the same way,
    and its number is the one a push would give it: the version the pull request names, raised past a version tag
    another plan took first (the template's ADR-0081). It prints nothing when that version is tagged, and with
    release: tag+release published, or a newer version is tagged. It counts the clone's own tags, which a checkout with
    fetch-depth: 0 holds, since the job that runs it keeps no token. A release that a later commit on the first-parent
    history reverted before it was tagged, a commit whose message says This reverts commit <the release's commit>, as
    git revert and GitHub's Revert button write it, sends nothing to the output stream, with or without -RequireCommit,
    and a message to the host names the commit that reverted it.

.PARAMETER RequireCommit
    With -Find, name the release's commit only when it is -Commit itself, and otherwise fail naming the version, the
    commit and how a person tags it. .github/workflows/tag-release.yml passes it, since its test job tests only the
    run's own commit and it never tags a commit it didn't test.

.PARAMETER Fold
    Fold the entry files that releases published into the changelog (the template's ADR-0081), and exit without tagging
    or publishing, under any release policy. Each version tag merged into HEAD that has changelog.d/README.md and no
    release heading in the changelog, and that isn't below 1.0.0 in a pre-release: untracked project or in a changelog
    whose release headings name a stable version and none below it, gets a section, `## [<number>] - <date>` dated by
    the tagged commit, with the notes its release published, placed in version order above the first older section, with
    its link line. An entry file edited since its release is folded with the text it has now, and the published notes
    stay as they are. The entry files it took in and the `## [Unreleased]` lines it took in are deleted. It writes the
    working tree and commits nothing, so a person runs it in a pull request of its own. -WhatIf prints the releases and
    files and changes nothing. It prints `Nothing to fold.` when there is none.
    Without the changelog, it creates one, with the preamble and ## [Unreleased] a new changelog gets and, under
    pre-release: untracked, the pre-release line, once it has something to fold into it.
    Under release: none, where no merge releases anything, it also folds each entry file no release published, one HEAD
    has and the commit of the newest version tag merged into HEAD lacks (a tag below 1.0.0 doesn't count in a
    pre-release: untracked project), into ## [Unreleased], merged with the entries there under one heading per group,
    in the order the files reached the branch, and deletes it (the template's ADR-0087).
    Without AGENTS.md it runs as under release: none.

.PARAMETER Notes
    Write the notes of this version, v1.2.3 or 1.2.3, to -OutFile, and exit without tagging or publishing, under any
    release policy (the template's ADR-0087). It reads at the commit of the version's tag when the clone has it, else at
    -Commit. The notes are the version's changelog section with the entry files that the previous version tag's commit
    lacks and the lines `## [Unreleased]` gained since that tag; without a section they are those alone; in a
    pre-release: untracked project whose changelog has no release section they are all of `## [Unreleased]` and every
    entry file. Without changelog.d/README.md they are the section, or such a pre-release project's `## [Unreleased]`.
    It counts the clone's own tags, which a checkout with fetch-depth: 0 holds, and it fails when the notes are empty.
    A project's own publishing workflow, or a person releasing by hand, reads a release's notes this way rather than
    from the changelog alone, which lacks the entries still in changelog.d/.
    Without AGENTS.md it runs as under release: none.

.PARAMETER OutFile
    The file -Notes writes, UTF-8 without a byte order mark, with LF line endings and one line feed at its end.

.PARAMETER RetryPause
    The seconds to wait before a read of GitHub that failed without a 4xx status is made again, as the description says,
    and twice that before the third and last read. The tests pass 0.

.EXAMPLE
    ./.template/Publish-Release.ps1 -Commit $env:GITHUB_SHA

.EXAMPLE
    ./.template/Publish-Release.ps1 -Find -Commit $env:GITHUB_SHA

.EXAMPLE
    ./.template/Publish-Release.ps1 -Find -RequireCommit -Commit $env:GITHUB_SHA

.EXAMPLE
    ./.template/Publish-Release.ps1 -WhatIf

.EXAMPLE
    ./.template/Publish-Release.ps1 -Policy

.EXAMPLE
    ./.template/Publish-Release.ps1 -Fold

.EXAMPLE
    ./.template/Publish-Release.ps1 -Notes v1.2.3 -OutFile release-notes.md
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Commit = 'HEAD',
    [string]$Remote = 'origin',
    [string]$Gh = 'gh',
    [switch]$Policy,
    [switch]$Sign,
    [switch]$Find,
    [switch]$RequireCommit,
    [switch]$Fold,
    [string]$Notes,
    [string]$OutFile,
    [ValidateRange(0, 600)]
    [int]$RetryPause = 10
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# What a version tag and an entry file look like, for every reader in this script (the template's ADR-0081).
$versionTagPattern = '^v?[0-9]+\.[0-9]+\.[0-9]+\z'
$entryFilePattern = '^changelog\.d/[^/]+\.md\z'
$entryMarker = 'changelog.d/README.md'

# GitHub refuses a release whose description is longer than this many characters (#728).
$releaseBodyLimit = 125000
$releaseBodyLimitText = $releaseBodyLimit.ToString('N0', [cultureinfo]::InvariantCulture)

# A message for the person reading the log: with -Find every message goes to the host, since the workflow reads the
# success stream as the commit; otherwise it goes to the success stream, as always.
function Write-Note([string]$Text) { if ($Find) { Write-Host $Text } else { $Text } }

# The value of each `- <key>: <value>` line in the ## Landing section of AGENTS.md, without the quotes around a value.
function Get-LandingPolicy([string[]]$Lines) {
    $landing = @{}
    $inLanding = $false
    foreach ($line in $Lines) {
        if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
        if ($inLanding -and $line -match '^## ') { break }
        if ($inLanding -and $line -match '^- (?<key>[a-z-]+):\s*(?<value>.*?)\s*$') {
            $landing[$Matches.key] = $Matches.value -replace '^"(.*)"$', '$1'
        }
    }
    $landing
}

# The changelog's newest release section, or, with -Number, the section of that version: its number, its heading's text
# and its notes, without the heading and the blank lines around them.
function Get-NewestRelease([string[]]$Lines, [string]$Number = '') {
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -notmatch '^## \[(?<number>[^\]]+)\]' -or $Matches.number -eq 'Unreleased' -or ($Number -and ($Matches.number -replace '^v') -ne $Number)) { continue }
        $number = $Matches.number
        $notes = [Collections.Generic.List[string]]::new()
        for ($j = $i + 1; $j -lt $Lines.Count -and $Lines[$j] -notmatch '^## ' -and $Lines[$j] -notmatch '^\[[^\]]+\]:\s'; $j++) {
            $notes.Add($Lines[$j])
        }
        return [pscustomobject]@{ Number = $number; Heading = ($Lines[$i] -replace '^##\s+'); Notes = (($notes -join "`n").Trim()) }
    }
    $null
}

# The lines after `## [Unreleased]` up to the next `## ` heading or the link reference definitions, without the blank
# lines around them.
function Get-UnreleasedNotes([string[]]$Lines) {
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -notmatch '^## \[Unreleased\]') { continue }
        $notes = [Collections.Generic.List[string]]::new()
        for ($j = $i + 1; $j -lt $Lines.Count -and $Lines[$j] -notmatch '^## ' -and $Lines[$j] -notmatch '^\[[^\]]+\]:\s'; $j++) {
            $notes.Add($Lines[$j])
        }
        return (($notes -join "`n").Trim())
    }
    ''
}

# The index of the changelog's ## [Unreleased] line in $Lines, or -1.
function Find-UnreleasedHeading($Lines) {
    for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i] -match '^## \[Unreleased\]') { return $i } }
    -1
}

# GitHub's anchor for a Markdown heading's text.
function Get-HeadingAnchor([string]$Text) {
    ($Text.Trim().ToLowerInvariant() -replace '[^\p{L}\p{M}\p{N}\p{Pc} -]', '') -replace ' ', '-'
}

# What a gh call captured with 2>&1 wrote: Out is its stdout alone, All is everything, for error messages.
function Split-GhOutput([object[]]$Output) { [pscustomobject]@{ Out = (@($Output | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } | ForEach-Object { "$_" }) -join "`n"); All = (@($Output | ForEach-Object { "$_" }) -join "`n") } }

# One read of GitHub: gh api $Arguments, its exit code as Code and what Split-GhOutput makes of its output. GitHub can
# fail one read with a 5xx error, or a network error can stop it, and answer the next one: a read that fails without a
# 4xx status is made again, up to $readLimit reads in all, $RetryPause seconds apart and twice that before the third. A
# 4xx answer fails at once. The help's description and -RetryPause say three reads, so a change of $readLimit changes
# them too. Only a read goes through here: a write that failed may still have been made.
$readLimit = 3
function Invoke-GhRead([string[]]$Arguments) {
    for ($attempt = 1; ; $attempt++) {
        $answer = @(& $Gh api @Arguments 2>&1)
        $code = $LASTEXITCODE
        $split = Split-GhOutput $answer
        if (-not $code -or $attempt -ge $readLimit -or $split.All -cmatch '\(HTTP 4[0-9]{2}\)') { return [pscustomobject]@{ Code = $code; Out = $split.Out; All = $split.All } }
        Start-Sleep -Seconds ($RetryPause * $attempt)
    }
}

# The pull request that merged as $Sha and the version of its `Release:` line, or $null when it has none.
function Get-PlannedRelease([string]$Sha) {
    $read = Invoke-GhRead @("repos/{owner}/{repo}/commits/$Sha/pulls")
    if ($read.Code) { throw "Can't read the pull request that merged as ${Sha}: $($read.All)" }
    $pull = @(@(ConvertFrom-Json $read.Out) | Where-Object { $_.PSObject.Properties['merge_commit_sha'] -and $_.merge_commit_sha -eq $Sha }) | Select-Object -First 1
    if (-not $pull -or -not $pull.PSObject.Properties['body'] -or -not $pull.body) { return $null }
    if ($pull.body -match '(?m)^Release:[ \t]*(?<version>v?[0-9]+\.[0-9]+\.[0-9]+-[0-9A-Za-z.-]+)[ \t]*\r?$') {
        throw "Pull request #$($pull.number) says Release: $($Matches.version), a version with a prerelease label: a release's version is major.minor.patch, such as $($Matches.version -replace '-.*$'), with no label (the template's ADR-0075). Correct the line in the pull request's description, then run the workflow again."
    }
    if ($pull.body -notmatch '(?m)^Release:[ \t]*(?<version>v?[0-9]+\.[0-9]+\.[0-9]+)[ \t]*\r?$') { return $null }
    [pscustomobject]@{ Number = $pull.number; Version = $Matches.version }
}

# The tag names the remote has, or an error when it can't be read.
function Get-RemoteTag([string]$Name) {
    $refs = @(& git ls-remote --tags --refs $Name)
    if ($LASTEXITCODE) { throw "Can't read the tags of $Name (git ls-remote exited $LASTEXITCODE)." }
    @($refs | ForEach-Object { if ($_ -match '\trefs/tags/(?<tag>.+)$') { $Matches.tag } })
}

# The lines of the changelog at commit $Sha, or $null when that commit has no changelog.
function Get-ChangelogAt([string]$Sha) {
    $path = $changelogName -replace '\\', '/'
    $listed = @(& git ls-tree --name-only $Sha -- $path)
    if ($LASTEXITCODE) { throw "Can't read the tree of $Sha (git ls-tree exited $LASTEXITCODE)." }
    if (-not $listed.Count) { return $null }
    $shown = @(& git show "${Sha}:$path" 2>&1)
    $code = $LASTEXITCODE
    if ($code) { throw "Can't read $path at $Sha (git show exited ${code}): $((Split-GhOutput $shown).All)" }
    , @($shown | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } | ForEach-Object { "$_" })
}

# Whether the commit $Sha has changelog.d/README.md, the file that makes a project write its changelog entries to files
# of their own (the template's ADR-0081).
function Test-EntryLayout([string]$Sha) {
    & git cat-file -e "${Sha}:$entryMarker" 2>$null
    $LASTEXITCODE -eq 0
}

# Each tag name of the remote, compared case-sensitively, with the commit it names: an annotated tag's `^{}` line, which
# names its commit, overrides the tag object's line.
function Get-RemoteTagCommit {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseLiteralInitializerForHashtable', '', Justification = 'Tag names are case-sensitive, and a literal @{} is not.')]
    param([string]$Name, [string[]]$Refs)
    if ($PSBoundParameters.ContainsKey('Refs')) { $refs = $Refs } else {
        $refs = @(& git ls-remote --tags $Name)
        if ($LASTEXITCODE) { throw "Can't read the tags of $Name (git ls-remote exited $LASTEXITCODE)." }
    }
    $commits = [hashtable]::new([StringComparer]::Ordinal)
    foreach ($ref in $refs) { if ("$ref" -cmatch '^(?<sha>[^\t]+)\trefs/tags/(?<tag>.+)\z' -and $Matches.tag -notlike '*^{}') { $commits[$Matches.tag] = $Matches.sha } }
    foreach ($ref in $refs) { if ("$ref" -cmatch '^(?<sha>[^\t]+)\trefs/tags/(?<tag>.+)\^\{\}\z') { $commits[$Matches.tag] = $Matches.sha } }
    $commits
}

# The lowest version tag of the remote, with the commit it names, whose commit contains $Sha without being it, or $null
# when no tag's does or $Sha has a version tag of its own. $Tags maps each tag to its commit, as Get-RemoteTagCommit
# gives them. The remote's newest commit has nothing after it, so that common case fetches nothing. Get-PlanState.ps1's
# Get-ContainingTag keeps the same rule (the template's ADR-0963): change both together.
function Get-ContainingTag([string]$Sha, [hashtable]$Tags) {
    $names = @($Tags.Keys | Where-Object { $_ -cmatch $versionTagPattern } | Sort-Object { [version]($_ -replace '^v') })
    if (-not $names.Count -or @($names | Where-Object { $Tags[$_] -eq $Sha }).Count) { return $null }
    $head = @(& git ls-remote $Remote HEAD)
    if ($LASTEXITCODE) { throw "Can't read the newest commit of $Remote (git ls-remote exited $LASTEXITCODE), so whether a later release contains $Sha can't be told: nothing is tagged." }
    if ("$head".StartsWith("$Sha`t")) { return $null }
    $shallow = (& git rev-parse --is-shallow-repository) -ceq 'true'
    $lacking = @($names | Where-Object { & git cat-file -e "$($Tags[$_])^{commit}" 2>$null; $LASTEXITCODE })
    if ($shallow -or $lacking.Count) {
        $options = @(if ($shallow) { '--unshallow' })
        $fetched = @(& git fetch --quiet --no-tags @options $Remote HEAD @($lacking | ForEach-Object { "refs/tags/$_" }) 2>&1)
        if ($LASTEXITCODE) { throw "Can't fetch the history of $Remote (git fetch exited $LASTEXITCODE), so whether a later release contains $Sha can't be told: nothing is tagged. $((Split-GhOutput $fetched).All)" }
    }
    foreach ($name in $names) {
        & git merge-base --is-ancestor $Sha $Tags[$name] 2>$null
        $code = $LASTEXITCODE
        if ($code -eq 0) { return [pscustomobject]@{ Tag = $name; Commit = $Tags[$name] } }
        if ($code -ne 1) { throw "Can't tell whether the release $name contains $Sha (git merge-base exited $code): nothing is tagged." }
    }
    $null
}

# The version tag with the highest version below $Number, or $null.
function Get-PreviousVersionTag([string]$Number, [string[]]$Tags) {
    $below = @($Tags | Where-Object { $_ -cmatch $versionTagPattern -and [version]($_ -replace '^v') -lt [version]$Number })
    if (-not $below.Count) { return $null }
    $below | Sort-Object { [version]($_ -replace '^v') } | Select-Object -Last 1
}

# The number a merge's release takes: the version tag the commit has already; else the pull request's version, when it
# is newer than every version tag; else the newest version tag raised as the plan raised its own version (patch, else
# minor, else major), as workflow/Get-PlanState.ps1's renumber does.
function Get-EntryVersion([string]$Sha, [string]$Planned, [hashtable]$TagCommits) {
    $versionTags = @($TagCommits.Keys | Where-Object { $_ -cmatch $versionTagPattern })
    $here = @($versionTags | Where-Object { $TagCommits[$_] -eq $Sha })
    if ($here.Count) { return ($here | Sort-Object { [version]($_ -replace '^v') } | Select-Object -Last 1) -replace '^v' }
    if (-not $versionTags.Count) { return $Planned }
    $newest = [version](($versionTags | Sort-Object { [version]($_ -replace '^v') } | Select-Object -Last 1) -replace '^v')
    $plan = [version]$Planned
    if ($plan -gt $newest) { return $Planned }
    $raised = if ($plan.Build -gt 0) { [version]::new($newest.Major, $newest.Minor, $newest.Build + 1) }
    elseif ($plan.Minor -gt 0) { [version]::new($newest.Major, $newest.Minor + 1, 0) }
    else { [version]::new($newest.Major + 1, 0, 0) }
    "$($raised.Major).$($raised.Minor).$($raised.Build)"
}

# The lines under `## [Unreleased]`, without the headings, each with the Keep a Changelog group above it ('' for none).
function Get-UnreleasedEntry([string[]]$Lines) {
    if (-not $Lines) { return @() }
    $entries = [Collections.Generic.List[object]]::new()
    $inSection = $false
    $heading = ''
    foreach ($line in $Lines) {
        if ($line -match '^## \[Unreleased\]') { $inSection = $true; continue }
        if (-not $inSection) { continue }
        if ($line -match '^## ' -or $line -match '^\[[^\]]+\]:\s') { break }
        if ($line -cmatch '^### (?<group>Added|Changed|Deprecated|Removed|Fixed|Security)\s*$') { $heading = $Matches.group; continue }
        if ($line -match '^###\s') { $heading = ''; continue }
        if ($line -match '^\s*$') { continue }
        $entries.Add([pscustomobject]@{ Heading = $heading; Line = $line })
    }
    $entries.ToArray()
}

# Entry texts under one heading per group: the loose lines before a text's first `### <group>` heading, then each group
# in Keep a Changelog order, its lines in the order given.
function Merge-ChangelogGroup([string[]]$Texts) {
    $order = @('Added', 'Changed', 'Deprecated', 'Removed', 'Fixed', 'Security')
    $loose = [Collections.Generic.List[string]]::new()
    $groups = [Collections.Specialized.OrderedDictionary]::new()
    foreach ($text in $Texts) {
        $current = $null
        foreach ($line in @("$text" -split '\r?\n')) {
            if ($line -cmatch '^### (?<group>.+?)\s*$') {
                $current = $Matches.group
                if (-not $groups.Contains($current)) { $groups[$current] = [Collections.Generic.List[string]]::new() }
                continue
            }
            if ($line -match '^\s*$') { continue }
            if ($null -eq $current) { $loose.Add($line) } else { $groups[$current].Add($line) }
        }
    }
    $blocks = [Collections.Generic.List[string]]::new()
    if ($loose.Count) { $blocks.Add($loose -join "`n") }
    $names = @($order | Where-Object { $groups.Contains($_) }) + @($groups.Keys | Where-Object { $_ -cnotin $order })
    foreach ($name in $names) {
        if ($groups[$name].Count) { $blocks.Add("### $name`n`n$($groups[$name] -join "`n")") }
    }
    ($blocks -join "`n`n").Trim()
}

# Orders entry files by when they reached the branch: the first-parent commit of $Sha's history, after the tag
# $Previous when it is given, that added each, oldest first. A shallow clone, as the release workflow's push run
# checks out, is deepened first; files the history doesn't place keep their name order, after the others.
function Get-EntryOrder([string]$Sha, [string]$Previous, [string[]]$Files) {
    if ($Files.Count -lt 2) { return , $Files }
    if ((& git rev-parse --is-shallow-repository) -ceq 'true') {
        $fetched = @(& git fetch --quiet --unshallow $Remote 2>&1)
        if ($LASTEXITCODE) {
            Write-Warning "Can't fetch the history of $Sha from $Remote, so its entry files are listed by name: $((Split-GhOutput $fetched).All)"
            $global:LASTEXITCODE = 0
            return , $Files
        }
    }
    $range = if ($Previous) { "refs/tags/$Previous..$Sha" } else { $Sha }
    $added = @(& git -c core.quotePath=false log --first-parent --diff-merges=first-parent --no-renames --reverse --diff-filter=A --name-only '--format=' $range -- changelog.d/)
    if ($LASTEXITCODE) { throw "Can't read the history of $Sha (git log exited $LASTEXITCODE), so its entry files can't be ordered." }
    $ordered = [Collections.Generic.List[string]]::new()
    foreach ($name in $added) { if ($Files -ccontains $name -and -not $ordered.Contains($name)) { $ordered.Add($name) } }
    foreach ($name in $Files) { if (-not $ordered.Contains($name)) { $ordered.Add($name) } }
    , $ordered.ToArray()
}

# The notes of a merge that released entry files: each entry file of $Sha that the commit of the tag $Previous lacks,
# and each line `## [Unreleased]` gained since that tag, merged under one heading per group; -All takes every entry file
# and every Unreleased line. The tag's commit is fetched, one commit deep, when a shallow clone lacks it.
# Entry files come in the order they reached the branch (Get-EntryOrder). With -Current, as the fold calls it, an entry
# file the checkout still holds is read there, so an edit made after the release isn't lost with the file.
function Get-EntryNotes([string]$Sha, [string]$Previous, [switch]$All, [switch]$Current) {
    if ($Previous) {
        & git rev-parse --verify --quiet "refs/tags/$Previous^{commit}" | Out-Null
        if ($LASTEXITCODE) {
            & git fetch --quiet --depth 1 $Remote "refs/tags/${Previous}:refs/tags/$Previous"
            if ($LASTEXITCODE) { throw "Can't fetch the tag $Previous from $Remote (git fetch exited $LASTEXITCODE), so the entry files it released can't be told from the merge's." }
        }
    }
    $since = $Previous -and -not $All
    $listEntries = {
        param([string]$At)
        $names = @(& git ls-tree --name-only $At -- changelog.d/)
        if ($LASTEXITCODE) { throw "Can't read the tree of $At (git ls-tree exited $LASTEXITCODE)." }
        @($names | Where-Object { $_ -cmatch $entryFilePattern -and $_ -cne $entryMarker })
    }
    $files = [string[]]@(& $listEntries $Sha)
    [Array]::Sort($files, [StringComparer]::Ordinal)
    $unreleased = @(Get-UnreleasedEntry (Get-ChangelogAt $Sha))
    if ($since) {
        $released = @(& $listEntries "refs/tags/$Previous")
        $files = [string[]]@($files | Where-Object { $released -cnotcontains $_ })
        $heldLines = @(Get-UnreleasedEntry (Get-ChangelogAt "refs/tags/$Previous") | ForEach-Object { $_.Line })
        $unreleased = @($unreleased | Where-Object { $heldLines -cnotcontains $_.Line })
    }
    $files = Get-EntryOrder $Sha $(if ($since) { $Previous } else { '' }) $files
    $texts = [Collections.Generic.List[string]]::new()
    foreach ($entry in $unreleased) { $texts.Add($(if ($entry.Heading) { "### $($entry.Heading)`n$($entry.Line)" } else { $entry.Line })) }
    foreach ($file in $files) {
        $here = Join-Path $root $file
        if ($Current -and (Test-Path -LiteralPath $here -PathType Leaf)) { $texts.Add("$(Get-Content -LiteralPath $here -Raw)"); continue }
        $shown = @(& git show "${Sha}:$file" 2>&1)
        $code = $LASTEXITCODE
        if ($code) { throw "Can't read $file at $Sha (git show exited ${code}): $((Split-GhOutput $shown).All)" }
        $texts.Add((@($shown | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } | ForEach-Object { "$_" }) -join "`n"))
    }
    [pscustomobject]@{
        Notes      = Merge-ChangelogGroup $texts.ToArray()
        Texts      = $texts.ToArray()
        Files      = $files
        Unreleased = @($unreleased | ForEach-Object { $_.Line })
    }
}

# Writes the notes of the release $Version to $Path, as -Notes describes (the template's ADR-0087).
function Write-VersionNote([string]$Version, [string]$Path) {
    if ($Version -cnotmatch '^v?(?<number>[0-9]+\.[0-9]+\.[0-9]+)\z') { throw "-Notes takes a release version such as v1.2.3 or 1.2.3, not '$Version'." }
    $number = $Matches.number
    $tags = @(& git tag --list)
    if ($LASTEXITCODE) { throw "Can't list the tags of this clone (git tag exited $LASTEXITCODE)." }
    $versionTags = @($tags | Where-Object { $_ -cmatch $versionTagPattern })
    $tag = @(("v$number", $number) | Where-Object { $tags -ccontains $_ }) | Select-Object -First 1
    $at = if ($tag) { "refs/tags/$tag" } else { $Commit }
    $sha = (& git rev-parse --verify --quiet "$at^{commit}")
    if ($LASTEXITCODE -or -not $sha) { throw "$at isn't a commit in this clone." }
    $lines = Get-ChangelogAt $sha
    $previous = Get-PreviousVersionTag $number $versionTags
    $section = if ($null -ne $lines) { Get-NewestRelease $lines $number }
    if ($section) {
        $text = $section.Notes
        if (Test-EntryLayout $sha) {
            $entry = Get-EntryNotes $sha $previous
            if ($entry.Files.Count -or $entry.Unreleased.Count) { $text = Merge-ChangelogGroup (@($section.Notes) + $entry.Texts) }
        }
    } elseif (Test-EntryLayout $sha) {
        $text = (Get-EntryNotes $sha $previous -All:($untracked -and -not ($null -ne $lines -and (Get-NewestRelease $lines)))).Notes
    } elseif ($untracked -and $null -ne $lines) {
        $text = Get-UnreleasedNotes $lines
    } else {
        throw "$changelogName at $sha has no section for $number, and the project keeps no entry files in changelog.d/: there are no notes to write."
    }
    if (-not "$text".Trim()) { throw "The notes for $number at $sha are empty: nothing to write." }
    # The notes keep the LF line endings of the text they come from and end with one line feed, on every platform.
    Set-Content -LiteralPath $Path -Value ($text.TrimEnd() + "`n") -Encoding utf8NoBOM -NoNewline
    "Wrote the notes of $number, read at $(if ($tag) { "the tag $tag" } else { $sha }), to $Path."
}

# Whether GitHub has the release for $Version, or an error when it can't be told.
function Test-GitHubRelease([string]$Version) {
    $read = Invoke-GhRead @("repos/{owner}/{repo}/releases/tags/$Version", '--silent')
    if (-not $read.Code) { return $true }
    # Only a 404 means no release; any other failure, such as a bad token or an outage, stops with gh's message.
    if ($read.All -notmatch 'HTTP 404') { throw "Can't tell whether GitHub has the release ${Version}: $($read.All)" }
    $false
}

# The commit a rebased pull request's last commit is when $Sha came from one; a merge commit's pull request names $Sha
# itself, and a commit no pull request merged stays as it is.
function Get-PullMergeCommit([string]$Sha, [string]$Tip) {
    $read = Invoke-GhRead @("repos/{owner}/{repo}/commits/$Sha/pulls")
    if ($read.Code) { throw "Can't read the pull request that merged ${Sha}: $($read.All)" }
    foreach ($pull in @(ConvertFrom-Json $read.Out)) {
        if (-not $pull.PSObject.Properties['merge_commit_sha'] -or $pull.merge_commit_sha -notmatch '^[0-9a-f]{40}\z') { continue }
        $merged = $pull.merge_commit_sha
        & git merge-base --is-ancestor $Sha $merged 2>$null
        $code = $LASTEXITCODE
        if ($code -eq 1) { continue }
        if ($code) { throw "Can't tell whether $Sha is an ancestor of $merged (git merge-base exited $code)." }
        & git merge-base --is-ancestor $merged $Tip 2>$null
        $code = $LASTEXITCODE
        if ($code -eq 1) { continue }
        if ($code) { throw "Can't tell whether $merged is an ancestor of $Tip (git merge-base exited $code)." }
        return $merged
    }
    $Sha
}

# The commit a run that no push started tags: the one that landed the newest release when its tag, or with
# release: tag+release its GitHub release, is missing; nothing, after saying why on the host, otherwise. The clone's own
# tags count.
function Find-ReleaseCommit([switch]$RequireCommit) {
    $tip = (& git rev-parse --verify --quiet "$Commit^{commit}")
    if ($LASTEXITCODE -or -not $tip) { throw "$Commit isn't a commit in this clone." }
    $lines = Get-ChangelogAt $tip
    if ($null -eq $lines) {
        if (-not (Test-EntryLayout $tip)) { Write-Host "$changelogName is missing: nothing to publish."; return }
        $lines = @()
    }
    $tags = Get-RemoteTag '.'
    $versionTags = @($tags | Where-Object { $_ -cmatch $versionTagPattern })
    $prefix = if ($versionTags.Count -and -not @($versionTags | Where-Object { $_ -like 'v*' }).Count) { '' } else { 'v' }
    $entries = Test-EntryLayout $tip
    $landed = $null
    $newest = Get-NewestRelease $lines
    if ($newest -and -not ($entries -and $tags -ccontains "$prefix$($newest.Number)")) {
        if ($newest.Number -notmatch '^[0-9]+\.[0-9]+\.[0-9]+\z') { Write-Host "$changelogName's newest release, $($newest.Number), isn't a release version such as 1.2.3: a release's version carries no prerelease label (the template's ADR-0075), so retitle the section to its version without one."; return }
        $number = $newest.Number
    } elseif ($untracked -or $entries) {
        # The tag objects and, through ^{}, the commits the version tags name.
        $tagRefs = @(& git ls-remote --tags .)
        if ($LASTEXITCODE) { throw "Can't read the tags of . (git ls-remote exited $LASTEXITCODE)." }
        $tagCommits = if ($entries) { Get-RemoteTagCommit '.' $tagRefs }
        $tagged = @($tagRefs | ForEach-Object { if ($_ -cmatch '^(?<sha>[^\t]+)\trefs/tags/v?[0-9]+\.[0-9]+\.[0-9]+(\^\{\})?$') { $Matches.sha } })
        $recent = @(& git rev-list --first-parent --max-count=100 $tip)
        if ($LASTEXITCODE) { throw "git rev-list couldn't list the history of $tip (exit $LASTEXITCODE)." }
        foreach ($sha in $recent) {
            $planned = Get-PlannedRelease $sha
            if ($planned) {
                $landed = $sha
                $number = if ($entries) { Get-EntryVersion $sha ($planned.Version -replace '^v') $tagCommits } else { $planned.Version -replace '^v' }
                break
            }
            if ($tagged -contains $sha) { break }
        }
        if ($null -eq $landed) {
            Write-Host "No pull request merged since the newest version tag, among the default branch's last 100 first-parent commits, has a Release: line: nothing to publish."
            return
        }
    } else {
        Write-Host "$changelogName has no release section yet: nothing to publish."
        return
    }
    $version = "$prefix$number"

    $newer = @($versionTags | Where-Object { [version]($_ -replace '^v') -ge [version]$number })
    if ($tags -cnotcontains $version -and $newer.Count) {
        Write-Host "The release is $version, but the clone has $(($newer | Sort-Object { [version]($_ -replace '^v') } | Select-Object -Last 1)) already: nothing to tag."
        return
    }
    if ($tags -ccontains $version -and ($release -eq 'tag' -or (Test-GitHubRelease $version))) {
        Write-Host "$version is tagged$(if ($release -eq 'tag+release') { ' and published' }) already: nothing to do."
        return
    }

    if ($null -eq $landed) {
        $landed = $tip
        $history = @(& git rev-list --first-parent $tip)
        if ($LASTEXITCODE) { throw "git rev-list couldn't list the history of $tip (exit $LASTEXITCODE)." }
        foreach ($sha in $history) {
            $at = Get-ChangelogAt $sha
            $section = if ($null -ne $at) { Get-NewestRelease $at }
            if (-not $section -or $section.Number -ne $number) { break }
            $landed = $sha
        }
        $landed = Get-PullMergeCommit $landed $tip
    }
    if ($landed -ne $tip) {
        # A release whose change a later commit on the default branch reverted was never tagged and never will be: the
        # run skips it rather than failing on it at every run until a newer release lands.
        $revert = @(& git rev-list --first-parent --fixed-strings --grep "This reverts commit $landed" "$landed..$tip")
        if ($LASTEXITCODE) { throw "Can't read the history from $landed to $tip (git rev-list exited $LASTEXITCODE), so whether a commit reverted the release $version can't be told." }
        if ($revert.Count) {
            Write-Host "The release $version landed in $landed, but $($revert[-1]) reverted it on the default branch before it was tagged: nothing is tagged or published."
            return
        }
    }
    if ($RequireCommit -and $landed -ne $tip) {
        $message = "The release $version landed in $landed, but the default branch has moved on to $tip since, and this run tags only the commit it tested, ${tip}: nothing is tagged or published."
        if ($tags -ccontains $version) {
            $message += " Run /ship-plan in the checkout of the plan that landed it, which publishes the GitHub release $version."
        } else {
            $message += " Run /ship-plan in the checkout of the plan that landed it, which tags $landed and does the rest, or tag it from a clone whose credentials may push tags: git fetch origin; git tag -a $version -m $version $landed; git push origin refs/tags/$version."
            if ($release -eq 'tag+release') { $message += ' Then run /ship-plan, which publishes the GitHub release.' }
        }
        throw $message
    }
    Write-Host "The release $version landed in ${landed}: tag and publish that commit."
    $landed
}

# The events a workflow's top-level on: key names, in order: one event (on: push), a list in brackets, the keys or items
# indented below it, or - items at its own indent, with quotes, comments and blank lines allowed. A mapping in braces,
# or no on: key, gives none.
# A copy of .template/Update-Project.ps1's, itself a copy of tools/Set-RepositoryBaseline.ps1's;
# tests/Test-PublishRelease.ps1 checks they match.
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
# .template/Update-Project.ps1 and publish-image.yml's check job hold copies, which tests/Test-UpdateNotes.ps1 and
# tests/Test-PublishImage.ps1 check match.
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

# The workflows that publish a .NET library's packages: those the nuget_publisher answer in .copier-answers.yml names, a
# library's own, whether or not they exist, or else the template's publish.yml when the project has it.
function Get-PackagePublisher([string]$Root) {
    $answers = Join-Path $Root '.copier-answers.yml'
    if (Test-Path -LiteralPath $answers) {
        foreach ($line in Get-Content -LiteralPath $answers) {
            if ($line -notmatch '^nuget_publisher:\s*(?<value>.*?)\s*$') { continue }
            $named = @($Matches.value.Trim("'", '"') -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
            if ($named.Count) { return $named }
            break
        }
    }
    @('.github/workflows/publish.yml' | Where-Object { Test-Path -LiteralPath (Join-Path $Root $_) -PathType Leaf })
}

# The template's workflow that publishes the project's container image, when the project has it (the template's
# ADR-0071), else the one that publishes its Helm charts, when it has that. publish-image.yml starts publish-chart.yml
# itself once every image is recorded (the template's ADR-0076), so only one of them is started here.
function Get-RegistryPublisher([string]$Root) {
    foreach ($workflow in '.github/workflows/publish-image.yml', '.github/workflows/publish-chart.yml') {
        if (Test-Path -LiteralPath (Join-Path $Root $workflow) -PathType Leaf) { return $workflow }
    }
}

# Moves what releases published as entry files into the changelog (the template's ADR-0081): a section for each version
# tag merged into HEAD whose entries are still in files, the entry files and `## [Unreleased]` lines it took in deleted,
# and the link lines; under release: none also each entry file no release published, into [Unreleased] (ADR-0087). It
# writes the working tree only.
function Invoke-ChangelogFold {
    [CmdletBinding(SupportsShouldProcess)]
    param()
    $path = Join-Path $root $changelogName
    if (-not (Test-Path -LiteralPath (Join-Path $root $entryMarker) -PathType Leaf)) { 'Nothing to fold.'; return }
    # The template renders no changelog, so a project that keeps entry files may have none yet: the fold starts one as
    # the planning commands do, with the pre-release line before [Unreleased] under pre-release: untracked, and writes
    # it only when it folds something into it.
    $created = -not (Test-Path -LiteralPath $path -PathType Leaf)
    $original = if (-not $created) { [IO.File]::ReadAllText($path) } else {
        (@('# Changelog', '', 'All notable changes to this project will be documented in this file.', '', 'The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).', '') +
            @(if ($untracked) { 'Until the first stable release, the [Unreleased] section describes the product as it is, not its changes.'; '' }) +
            @('## [Unreleased]', '')) -join "`n"
    }
    $newline = if ($original.Contains("`r`n")) { "`r`n" } else { "`n" }
    $lines = [Collections.Generic.List[string]]::new([string[]]@($original -split '\r?\n'))

    $merged = @(& git tag --list --merged HEAD)
    if ($LASTEXITCODE) { throw "Can't list the tags merged into HEAD (git tag exited $LASTEXITCODE)." }
    $versionTags = @($merged | Where-Object { $_ -cmatch $versionTagPattern } | Sort-Object { [version]($_ -replace '^v') })
    $listed = @($lines | ForEach-Object { if ($_ -cmatch '^## \[?v?(?<number>[0-9]+\.[0-9]+\.[0-9]+)\]?( - \S+)?( \[YANKED\])?\s*\z') { $Matches.number } })
    # A tag below 1.0.0 gets no section under pre-release: untracked, nor once the changelog's release headings name a
    # stable version and none below it, as after the plan that ended the pre-release moved its catalog into that
    # version's section.
    $stableFirst = @($listed | Where-Object { [version]$_ -ge [version]'1.0.0' }).Count -and -not @($listed | Where-Object { [version]$_ -lt [version]'1.0.0' }).Count

    $folds = [Collections.Generic.List[object]]::new()
    foreach ($tag in $versionTags) {
        $number = $tag -replace '^v'
        if ($listed -ccontains $number) { continue }
        if (($untracked -or $stableFirst) -and [version]$number -lt [version]'1.0.0') { continue }
        if (-not (Test-EntryLayout $tag)) { continue }
        $sha = (& git rev-parse "$tag^{commit}")
        if ($LASTEXITCODE) { throw "Can't read the commit of the tag $tag (git rev-parse exited $LASTEXITCODE)." }
        $date = (& git log -1 --format=%as $sha)
        if ($LASTEXITCODE) { throw "Can't read the date of $tag (git log exited $LASTEXITCODE)." }
        $previous = Get-PreviousVersionTag $number $versionTags
        $folds.Add([pscustomobject]@{ Number = $number; Tag = $tag; Previous = $previous; Date = "$date".Trim(); Entry = (Get-EntryNotes $sha $previous -Current) })
    }

    # Under release: none no merge releases an entry file, so the fold also takes in each one no version tag released:
    # one HEAD has and the newest counted version tag's commit lacks (the template's ADR-0087).
    $pending = @()
    if ($release -eq 'none') {
        $head = (& git rev-parse --verify HEAD)
        if ($LASTEXITCODE) { throw "Can't read HEAD (git rev-parse exited $LASTEXITCODE)." }
        $counted = @($versionTags | Where-Object { -not ($untracked -and [version]($_ -replace '^v') -lt [version]'1.0.0') })
        $newestTag = if ($counted.Count) { $counted[$counted.Count - 1] } else { '' }
        $atHead = @(& git ls-tree --name-only $head -- changelog.d/)
        if ($LASTEXITCODE) { throw "Can't read the tree of HEAD (git ls-tree exited $LASTEXITCODE)." }
        $released = @()
        if ($newestTag) {
            $released = @(& git ls-tree --name-only "refs/tags/$newestTag" -- changelog.d/)
            if ($LASTEXITCODE) { throw "Can't read the tree of $newestTag (git ls-tree exited $LASTEXITCODE)." }
        }
        $foldedFiles = @($folds | ForEach-Object { $_.Entry.Files })
        $pending = [string[]]@($atHead | Where-Object { $_ -cmatch $entryFilePattern -and $_ -cne $entryMarker -and $released -cnotcontains $_ -and $foldedFiles -cnotcontains $_ -and (Test-Path -LiteralPath (Join-Path $root $_) -PathType Leaf) })
        if ($pending.Count) { $pending = Get-EntryOrder $head $newestTag $pending }
    }
    if (-not $folds.Count -and -not $pending.Count) { 'Nothing to fold.'; return }

    $toDelete = @(@($folds | ForEach-Object { $_.Entry.Files }) + @($pending) | Select-Object -Unique | Where-Object { $_ -cne $entryMarker -and (Test-Path -LiteralPath (Join-Path $root $_) -PathType Leaf) })
    if ($folds.Count) {
        "Releases to fold into ${changelogName}: $(($folds | ForEach-Object { $_.Tag }) -join ', '); entry files to delete: $(if ($toDelete.Count) { $toDelete -join ', ' } else { 'none' })."
    }
    if ($pending.Count) {
        "Entry files no release published, to fold into the [Unreleased] section of ${changelogName}, since AGENTS.md's Landing section says release: none: $($pending -join ', ')."
    }

    # The lines under [Unreleased] that the folds took in.
    $taken = @($folds | ForEach-Object { $_.Entry.Unreleased })
    $at = Find-UnreleasedHeading $lines
    if ($at -ge 0 -and $taken.Count) {
        $end = $lines.Count
        for ($i = $at + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^## ' -or $lines[$i] -match '^\[[^\]]+\]:\s') { $end = $i; break } }
        $body = @($lines.GetRange($at + 1, $end - $at - 1) | Where-Object { $taken -cnotcontains $_ })
        $kept = [Collections.Generic.List[string]]::new()
        for ($i = 0; $i -lt $body.Count; $i++) {
            if ($body[$i] -match '^###\s') {
                $next = $i + 1
                while ($next -lt $body.Count -and $body[$next] -match '^\s*$') { $next++ }
                if ($next -ge $body.Count -or $body[$next] -match '^###\s') { continue }
            }
            if ($body[$i] -match '^\s*$' -and $kept.Count -and $kept[$kept.Count - 1] -match '^\s*$') { continue }
            $kept.Add($body[$i])
        }
        if (-not $kept.Count) { $kept.Add('') }
        $lines.RemoveRange($at + 1, $end - $at - 1)
        $lines.InsertRange($at + 1, $kept)
    }

    # Each section goes above the first release heading with a lower version, else above the first link definition, else
    # at the end.
    foreach ($fold in $folds) {
        $block = [Collections.Generic.List[string]]::new()
        $block.Add("## [$($fold.Number)] - $($fold.Date)")
        $block.Add('')
        if ($fold.Entry.Notes) {
            foreach ($line in @($fold.Entry.Notes -split '\r?\n')) { $block.Add($line) }
            $block.Add('')
        }
        $at = -1
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^## \[?v?(?<number>[0-9]+\.[0-9]+\.[0-9]+)\]?' -and [version]$Matches.number -lt [version]$fold.Number) { $at = $i; break }
        }
        if ($at -lt 0) {
            for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^\[[^\]]+\]:\s') { $at = $i; break } }
        }
        if ($at -lt 0) {
            while ($lines.Count -and $lines[$lines.Count - 1] -match '^\s*$') { $lines.RemoveAt($lines.Count - 1) }
            if ($lines.Count) { $lines.Add('') }
            $at = $lines.Count
        }
        $lines.InsertRange($at, $block)
    }

    # The link lines: [unreleased] compares from the newest folded tag, and each fold gets its own line.
    $unreleasedAt = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\[(?<label>unreleased)\]:\s*(?<web>\S+?)/compare/\S+\.\.\.HEAD\s*$') { $unreleasedAt = $i; break }
    }
    if ($unreleasedAt -ge 0 -and $folds.Count) {
        $label = $Matches.label
        $web = $Matches.web
        $listedVersions = @($lines | ForEach-Object { if ($_ -match '^\[v?(?<number>[0-9]+\.[0-9]+\.[0-9]+)\]:\s') { [version]$Matches.number } })
        $newest = $folds[$folds.Count - 1]
        if (-not $listedVersions.Count -or [version]$newest.Number -gt ($listedVersions | Sort-Object | Select-Object -Last 1)) {
            $lines[$unreleasedAt] = "[$label]: $web/compare/$($newest.Tag)...HEAD"
        }
        foreach ($fold in $folds) {
            $target = if ($fold.Previous) { "$web/compare/$($fold.Previous)...$($fold.Tag)" } else { "$web/releases/tag/$($fold.Tag)" }
            $at = -1
            for ($i = 0; $i -lt $lines.Count; $i++) {
                if ($lines[$i] -match '^\[v?(?<number>[0-9]+\.[0-9]+\.[0-9]+)\]:\s' -and [version]$Matches.number -lt [version]$fold.Number) { $at = $i; break }
            }
            if ($at -lt 0) {
                for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^\[[^\]]+\]:\s') { $at = $i + 1 } }
            }
            $lines.Insert($at, "[$($fold.Number)]: $target")
        }
    }

    if ($pending.Count) {
        $texts = @($pending | ForEach-Object { Get-Content -LiteralPath (Join-Path $root $_) -Raw })
        $at = Find-UnreleasedHeading $lines
        if ($at -lt 0) {
            for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^## ' -or $lines[$i] -match '^\[[^\]]+\]:\s') { $at = $i; break } }
            if ($at -lt 0) {
                while ($lines.Count -and $lines[$lines.Count - 1] -match '^\s*$') { $lines.RemoveAt($lines.Count - 1) }
                if ($lines.Count) { $lines.Add('') }
                $at = $lines.Count
            }
            $lines.InsertRange($at, [string[]]@('## [Unreleased]', ''))
        }
        $end = $lines.Count
        for ($i = $at + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^## ' -or $lines[$i] -match '^\[[^\]]+\]:\s') { $end = $i; break } }
        $merged = Merge-ChangelogGroup (@($lines.GetRange($at + 1, $end - $at - 1) -join "`n") + $texts)
        $lines.RemoveRange($at + 1, $end - $at - 1)
        $lines.InsertRange($at + 1, [string[]](@('') + @($merged -split '\r?\n') + @('')))
    }

    while ($lines.Count -and $lines[$lines.Count - 1] -match '^\s*$') { $lines.RemoveAt($lines.Count - 1) }
    if ($created) { "$changelogName doesn't exist yet: the fold creates it." }
    if ($PSCmdlet.ShouldProcess($changelogName, 'Fold')) {
        if ($created) { New-Item -ItemType Directory -Force -Path (Split-Path -Parent $path) | Out-Null }
        [IO.File]::WriteAllText($path, (($lines -join $newline) + $newline), [Text.UTF8Encoding]::new($false))
        foreach ($file in $toDelete) { Remove-Item -LiteralPath (Join-Path $root $file) }
        if ($folds.Count) { "Folded $($folds.Count) release(s) into $changelogName." }
        if ($pending.Count) { "Folded $($pending.Count) entry file(s) into the [Unreleased] section of $changelogName." }
    }
}

$root = (& git rev-parse --show-toplevel)
if ($LASTEXITCODE) { throw 'Run this in a clone of the repository.' }
$agents = Join-Path $root 'AGENTS.md'
if (-not (Test-Path -LiteralPath $agents) -and ($Policy -or -not ($Notes -or $Fold))) { if ($Policy) { 'none' } else { Write-Note 'AGENTS.md is missing, so there is no release policy: nothing to publish.' }; exit 0 }
$landing = if (Test-Path -LiteralPath $agents) { Get-LandingPolicy @(Get-Content -LiteralPath $agents) } else { @{} }
$release = if ($landing.ContainsKey('release')) { $landing['release'] } else { 'none' }
# Whether AGENTS.md's Landing section says pre-release: untracked; every path reads this one value.
$untracked = $landing.ContainsKey('pre-release') -and $landing['pre-release'] -eq 'untracked'
if ($release -notin 'none', 'tag', 'tag+release') { throw "AGENTS.md's Landing section says release: $release; use none, tag or tag+release." }
if ($Policy) { $release; exit 0 }
$changelogName = if ($landing.ContainsKey('changelog') -and $landing['changelog']) { $landing['changelog'] } else { 'CHANGELOG.md' }
if ($Notes) {
    if (-not $OutFile) { throw '-Notes needs -OutFile, the file to write the notes to.' }
    Write-VersionNote $Notes $OutFile
    exit 0
}
if ($Fold) { Invoke-ChangelogFold; exit 0 }
if ($release -eq 'none') { Write-Note "AGENTS.md's Landing section says release: none: nothing to publish."; exit 0 }

if ($Find) { $found = Find-ReleaseCommit -RequireCommit:$RequireCommit; if ($found) { $found }; exit 0 }
$changelog = Join-Path $root $changelogName
$sha = (& git rev-parse --verify --quiet "$Commit^{commit}")
if ($LASTEXITCODE -or -not $sha) { throw "$Commit isn't a commit in this clone." }
# A project that writes entry files can have no changelog yet: its entry release reads a missing one as empty.
if (-not (Test-Path -LiteralPath $changelog) -and -not (Test-EntryLayout $sha)) { "$changelogName is missing: nothing to publish."; exit 0 }
$lines = @(if (Test-Path -LiteralPath $changelog) { Get-Content -LiteralPath $changelog })
$planned = Get-PlannedRelease $sha
$newest = Get-NewestRelease $lines
# Exits that need no tags come first, so a run with nothing to publish never reads the remote.
if ($newest -and $newest.Number -notmatch '^[0-9]+\.[0-9]+\.[0-9]+\z') { "$changelogName's newest release, $($newest.Number), isn't a release version such as 1.2.3: a release's version carries no prerelease label (the template's ADR-0075), so retitle the section to its version without one."; exit 0 }
if (-not $newest -and -not ($planned -and ($untracked -or (Test-EntryLayout $sha)))) { if ($untracked) { "$changelogName has no release section and the merged pull request has no Release: line: nothing to publish." } else { "$changelogName has no release section yet: nothing to publish." }; exit 0 }
$tags = Get-RemoteTag $Remote
$versionTags = @($tags | Where-Object { $_ -cmatch $versionTagPattern })
$prefix = if ($versionTags.Count -and -not @($versionTags | Where-Object { $_ -like 'v*' }).Count) { '' } else { 'v' }

# A later release that contains this merge is the merge's own release, so the merge gets no tag: at most, that release's
# GitHub release is still to publish, from the notes of its own commit (the template's ADR-0963).
$containing = if ($planned) { Get-ContainingTag $sha (Get-RemoteTagCommit $Remote) }
if ($containing) {
    "The release $($containing.Tag) contains $sha, so it is this merge's release: nothing to tag."
    if ($release -eq 'tag') { exit 0 }
    if (Test-GitHubRelease $containing.Tag) { "GitHub has the release $($containing.Tag) already."; exit 0 }
    $sha = $containing.Commit
    $planned = [pscustomobject]@{ Number = ''; Version = $containing.Tag }
    $lines = Get-ChangelogAt $sha
    $newest = Get-NewestRelease $lines
    if ($newest -and $newest.Number -ne ($containing.Tag -replace '^v') -and -not ((Test-EntryLayout $sha) -and $tags -ccontains "$prefix$($newest.Number)")) {
        throw "$($containing.Tag) has no GitHub release, and $changelogName at its commit $sha names $($newest.Number) as the newest, so its notes can't be told: nothing is published. Publish that release by hand."
    }
}

$entryRelease = $planned -and (Test-EntryLayout $sha) -and -not ($newest -and $tags -cnotcontains "$prefix$($newest.Number)")
if ($entryRelease) {
    $number = if ($containing) { $planned.Version -replace '^v' } else { Get-EntryVersion $sha ($planned.Version -replace '^v') (Get-RemoteTagCommit $Remote) }
    $notes = (Get-EntryNotes $sha (Get-PreviousVersionTag $number $versionTags) -All:($untracked -and -not $newest)).Notes
    $source = 'its entry files in changelog.d'
    $anchor = ''
    $label = 'the entry files in changelog.d'
} elseif ($newest) {
    if ($planned -and ($planned.Version -replace '^v') -ne $newest.Number) {
        throw "Pull request #$($planned.Number) says Release: $($planned.Version), but $changelogName's newest release is $($newest.Number): make them agree, then run the workflow again."
    }
    $number = $newest.Number
    $notes = $newest.Notes
    if ((Test-EntryLayout $sha) -and $tags -cnotcontains "$prefix$($newest.Number)") {
        $entry = Get-EntryNotes $sha (Get-PreviousVersionTag $newest.Number $versionTags)
        if ($entry.Files.Count -or $entry.Unreleased.Count) { $notes = Merge-ChangelogGroup (@($newest.Notes) + $entry.Texts) }
    }
    $source = "its $changelogName section"
    $anchor = Get-HeadingAnchor $newest.Heading
    $label = "the $number section of $changelogName"
} elseif ($untracked -and $planned) {
    $number = $planned.Version -replace '^v'
    $notes = Get-UnreleasedNotes $lines
    $source = "the [Unreleased] section of $changelogName"
    $anchor = 'unreleased'
    $label = "the Unreleased section of $changelogName"
} elseif ($untracked) {
    "$changelogName has no release section and the merged pull request has no Release: line: nothing to publish."
    exit 0
} else {
    "$changelogName has no release section yet: nothing to publish."
    exit 0
}

$version = "$prefix$number"

# Notes too long for a release's description are linked there instead. The link's address is read before anything is
# tagged, so a release that can't be published leaves no tag.
$body = $notes
$assetName = $null
if ($release -eq 'tag+release' -and $notes.Length -gt $releaseBodyLimit) {
    $read = Invoke-GhRead @('repos/{owner}/{repo}', '--jq', '.html_url')
    $web = $read.Out.Trim()
    if ($read.Code -or $web -notmatch '^https?://\S+$') { throw "The notes for $version are longer than the $releaseBodyLimitText characters GitHub allows in a release's description, and the repository's web address, which the release would link them at, can't be read, so nothing is tagged: $($read.All)" }
    $changelogPath = (($changelogName -replace '\\', '/') -split '/' | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/'
    $assetName = "release-notes-$version.md"
    # /ship-plan's item 8 (workflow/templates/ship-plan.md) writes the same description and anchor, so a change here
    # changes it there too.
    $notesLink = if ($entryRelease) { "$web/tree/$version/changelog.d" } else { "$web/blob/$version/$changelogPath#$anchor" }
    $body = "The notes for $version are longer than the $releaseBodyLimitText characters GitHub allows in a release's description, so they are in [$label at $version]($notesLink) and in the attached $assetName."
}

if ($tags -ccontains $version) {
    "$Remote has the tag $version already."
} else {
    $newer = @($versionTags | Where-Object { [version]($_ -replace '^v') -ge [version]$number })
    if ($newer.Count) {
        "The release is $version, but $Remote has $(($newer | Sort-Object { [version]($_ -replace '^v') } | Select-Object -Last 1)) already: nothing to tag."
        exit 0
    }
    # A .NET library's packages take their version from version.json (ADR-0138): a tag whose commit holds another would
    # publish none.
    # Only a commit without the file skips the check; one whose file Git can't list or read stops the release, because a
    # tag is never moved.
    $listed = @(& git ls-tree --name-only $sha -- version.json)
    if ($LASTEXITCODE) { throw "git ls-tree couldn't list $sha (exit $LASTEXITCODE), so version.json can't be checked: nothing is tagged." }
    if ($listed -contains 'version.json') {
        $versionJson = & git show "${sha}:version.json" 2>$null
        if ($LASTEXITCODE) { throw "version.json at $sha can't be read (git show exited $LASTEXITCODE): nothing is tagged." }
        $held = try { "$((($versionJson -join "`n") | ConvertFrom-Json).version)" } catch { '' }
        if ($held -ne $number) { throw "version.json at $sha holds version '$held', but the release is ${number}: set its version to $number in a pull request, whose merge tags the release.$(if ($held -match '-') { ' A release''s version.json holds the release''s version exactly, without the prerelease label it may carry between releases (the template''s ADR-0075).' })" }
    }
    if ($PSCmdlet.ShouldProcess("$sha on $Remote", "Tag $version")) {
        $tagFlag = if ($Sign) { '-s' } else { '-a' }
        & git tag $tagFlag $version -m $version $sha
        if ($LASTEXITCODE) { throw "git tag $tagFlag $version exited $LASTEXITCODE." }
        $pushOutput = @(& git push $Remote "refs/tags/$version" 2>&1 | ForEach-Object { "$_" })
        if ($LASTEXITCODE) {
            $pushText = ($pushOutput -join [char]10).Trim()
            & git tag -d $version | Out-Null
            if ($LASTEXITCODE) { Write-Warning "Couldn't delete the local tag $version; delete it with git tag -d $version." }
            # Another run, or /ship-plan, may have pushed the same tag a moment ago; the release below still needs it.
            if (-not ((Get-RemoteTag $Remote) -ccontains $version)) {
                # GitHub refuses the workflow's token a new tag whose workflow files differ from the default branch's,
                # as after a later merge changes one (#653): a re-run can't fix that, so say how to finish the release.
                if ($pushText -match 'refusing to allow a GitHub App to create or update workflow') {
                    $file = if ($pushText -match 'create or update workflow `(?<file>[^`]+)`') { $Matches.file } else { 'a workflow file' }
                    throw "GitHub refused the tag $version for ${sha}: the default branch has moved on to a commit that changes $file, and this workflow's token can't push a tag whose workflow files differ from the default branch's, since a workflow's token can't hold the workflows permission. A re-run fails the same way. Nothing is tagged or published. To finish the release, run these from a clone whose credentials may change workflow files: git fetch $Remote; git tag -a $version -m $version $sha; git push $Remote refs/tags/$version.$(if ($Sign) { ' That tag is unsigned, though this run would have signed it.' }) Then choose Re-run failed jobs on this run, which finds the tag and does the rest, such as publishing the GitHub release. Or run /ship-plan, which tags and publishes what this run didn't. GitHub said: $pushText"
                }
                throw "Pushing the tag $version to $Remote failed: $pushText"
            }
            "$Remote got the tag $version from another run meanwhile."
        } else {
            "Tagged $sha as $version$(if ($Sign) { ', signed,' }) and pushed it to $Remote."
        }
    }
}

$publishedNow = $false
if ($release -eq 'tag+release') {
    # REST, not `gh release view` and `gh release create`, which use GraphQL: a Claude Code cloud session can run this
    # too.
    if (Test-GitHubRelease $version) {
        "GitHub has the release $version already."
    } elseif ($PSCmdlet.ShouldProcess($version, 'Publish the GitHub release')) {
        $bodyFile = New-TemporaryFile
        $notesFile = New-TemporaryFile
        try {
            Set-Content -LiteralPath $bodyFile -Value $body -Encoding utf8NoBOM -NoNewline
            if (-not $assetName) {
                & $Gh api 'repos/{owner}/{repo}/releases' -f "tag_name=$version" -f "name=$version" -F "body=@$bodyFile" --silent
                if ($LASTEXITCODE) { throw "Publishing the GitHub release $version failed (gh api exited $LASTEXITCODE)." }
                $publishedNow = $true
                "Published the GitHub release $version from $source."
            } else {
                # An immutable release refuses a file attached once it is published (the template's ADR-0028), so the
                # draft gets the notes first.
                Set-Content -LiteralPath $notesFile -Value $notes -Encoding utf8NoBOM -NoNewline
                $answer = @(& $Gh api 'repos/{owner}/{repo}/releases' -f "tag_name=$version" -f "name=$version" -F "body=@$bodyFile" -F draft=true 2>&1)
                $code = $LASTEXITCODE
                $split = Split-GhOutput $answer
                if ($code) { throw "Drafting the GitHub release $version failed (gh api exited ${code}): $($split.All)" }
                $draft = $null
                try { $draft = $split.Out | ConvertFrom-Json } catch { $draft = $null }
                if ($null -eq $draft -or -not $draft.PSObject.Properties['id'] -or -not $draft.PSObject.Properties['upload_url']) {
                    throw "GitHub drafted the release $version but its answer has no release id and upload address, so the draft may be left behind: delete it on the repository's Releases page, then run this again. The answer was: $($split.All)"
                }
                $upload = "$($draft.upload_url -replace '\{\?[^}]*\}$')?name=$([uri]::EscapeDataString($assetName))"
                $failure = $null
                $answer = @(& $Gh api --method POST -H 'Content-Type: text/markdown' $upload --input $notesFile --silent 2>&1)
                $code = $LASTEXITCODE
                $split = Split-GhOutput $answer
                if ($code) {
                    $failure = "Attaching $assetName to the draft release $version failed (gh api exited ${code}): $($split.All)"
                } else {
                    $answer = @(& $Gh api -X PATCH "repos/{owner}/{repo}/releases/$($draft.id)" -F draft=false --silent 2>&1)
                    $code = $LASTEXITCODE
                    $split = Split-GhOutput $answer
                    if ($code) { $failure = "Publishing the draft release $version failed (gh api exited ${code}): $($split.All)" }
                }
                if ($failure) {
                    $answer = @(& $Gh api -X DELETE "repos/{owner}/{repo}/releases/$($draft.id)" --silent 2>&1)
                    $code = $LASTEXITCODE
                    $split = Split-GhOutput $answer
                    if ($code) { throw "$failure Deleting the draft release $version (id $($draft.id)) failed too (gh api exited ${code}): $($split.All). Delete it on the repository's Releases page, then run this again." }
                    throw "$failure The draft is deleted, so the next run publishes the release."
                }
                $publishedNow = $true
                "Published the GitHub release $version from $source, whose notes are longer than the $releaseBodyLimitText characters GitHub allows in a release's description: its description links them, and $assetName holds them."
            }
        } finally {
            Remove-Item -LiteralPath $bodyFile, $notesFile -ErrorAction SilentlyContinue
        }
    }
}

# A release made with the workflow's GITHUB_TOKEN starts no other workflow, so a .NET library's publishing workflows,
# which run on a published release, and a project's publish-image.yml, which pushes its container image, or else its
# publish-chart.yml, which pushes its Helm charts, are started through workflow_dispatch (the template's ADR-0137,
# ADR-0071 and ADR-0076). A re-run of the job, which GitHub numbers as a later attempt in GITHUB_RUN_ATTEMPT, finds the
# release that an earlier attempt published before its dispatch failed: it starts each of those workflows that has no
# run on the tag yet, so the re-run publishes what the failed attempt didn't. A read of the runs that fails stops it.
$rerun = -not $publishedNow -and $release -eq 'tag+release' -and "$env:GITHUB_RUN_ATTEMPT" -match '^[0-9]+\z' -and [int]$env:GITHUB_RUN_ATTEMPT -gt 1
if ($publishedNow -or $rerun) {
    $untriggered = [Collections.Generic.List[string]]::new()
    $missing = [Collections.Generic.List[string]]::new()
    foreach ($workflow in @(Get-PackagePublisher $root) + @(Get-RegistryPublisher $root)) {
        $path = Join-Path $root $workflow
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { $missing.Add($workflow); continue }
        $text = Get-Content -LiteralPath $path -Raw
        if (@(Get-WorkflowEvents $text) -notcontains 'workflow_dispatch') { $untriggered.Add($workflow); continue }
        $name = Split-Path -Leaf $workflow
        if ($rerun) {
            $runsPath = "repos/{owner}/{repo}/actions/workflows/$name/runs?branch=$version&per_page=1"
            $read = Invoke-GhRead @($runsPath)
            if ($read.Code) { throw "Can't tell whether $name ran on the tag ${version}: gh api $runsPath failed (exit code $($read.Code)): $($read.All)" }
            $runs = $null
            try { $runs = $read.Out | ConvertFrom-Json } catch { $runs = $null }
            if ($null -eq $runs -or -not $runs.PSObject.Properties['total_count'] -or "$($runs.total_count)" -notmatch '^[0-9]+\z') {
                throw "Can't tell whether $name ran on the tag ${version}: gh api $runsPath answered with no run count: $($read.All)"
            }
            if ([int]$runs.total_count -gt 0) { "$name has run on the tag $version already."; continue }
        }
        if ($PSCmdlet.ShouldProcess($version, "Start $name")) {
            $dispatch = @('api', "repos/{owner}/{repo}/actions/workflows/$name/dispatches", '-f', "ref=$version")
            if (Test-DispatchTagInput $text) { $dispatch += '-f', "inputs[tag]=$version" }
            & $Gh @dispatch --silent
            if ($LASTEXITCODE) { throw "Starting $name for $version failed (gh api exited $LASTEXITCODE): re-run this job, which starts it once the release is published and it has no run on the tag, or run it from the Actions tab on the tag $version." }
            "Started $name for $version."
        }
    }
    $messages = @($missing | ForEach-Object { "Published the release $version, but $_, which the nuget_publisher answer in .copier-answers.yml names as this library's publishing workflow, doesn't exist, so nothing publishes its packages from it. Correct the answer, which .\.template\Update-Project.ps1 sets to the workflows that run nuget push, or restore the workflow, then run it from the Actions tab on the tag $version." }) + @($untriggered | ForEach-Object {
            if ($_ -eq '.github/workflows/publish.yml') {
                "Published the release $version, but .github/workflows/publish.yml has no workflow_dispatch trigger, so nothing publishes its packages: a release made with the workflow's token starts no other workflow. Add the trigger with a tag input, as the project template's publish.yml has it, then run Publish packages from the Actions tab with the tag $version."
            } elseif ($_ -eq '.github/workflows/publish-image.yml') {
                "Published the release $version, but .github/workflows/publish-image.yml has no workflow_dispatch trigger, so nothing publishes its container image: a release made with the workflow's token starts no other workflow. Add the trigger with a tag input, as the project template's publish-image.yml has it, then run Publish container image from the Actions tab with the tag $version."
            } elseif ($_ -eq '.github/workflows/publish-chart.yml') {
                "Published the release $version, but .github/workflows/publish-chart.yml has no workflow_dispatch trigger, so nothing publishes its Helm charts: a release made with the workflow's token starts no other workflow. Add the trigger with a tag input, as the project template's publish-chart.yml has it, then run Publish Helm charts from the Actions tab with the tag $version."
            } else {
                "Published the release $version, but $_, which the nuget_publisher answer in .copier-answers.yml names as this library's publishing workflow, has no workflow_dispatch trigger, so nothing publishes its packages: a release made with the workflow's token starts no other workflow. Add a workflow_dispatch trigger to it, reading the tag from inputs.tag or github.ref_name when the run has no release, then run it from the Actions tab on the tag $version."
            }
        })
    if ($messages.Count) { throw ($messages -join ' ') }
}
