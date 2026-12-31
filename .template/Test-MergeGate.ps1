# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Check, part by part, that a merge: auto repository's merge gate is complete.

.DESCRIPTION
    A repository whose AGENTS.md Landing section says merge: auto can land through auto-merge only while its merge gate
    (the template's ADR-0064) is complete. This script reads the gate and prints one line per part, as
    "merge gate: <part>: <state>", with " (<detail>)" when there is one. The parts, in order: pull requests required,
    force pushes refused, deletion refused, stale approvals dismissed on push, every conversation resolved, one
    approval, of the last push, no bypass actor, merge queue, required checks on an up-to-date branch, one required
    check per job the template renders, for the check the e2e_check answer names and for each check the required_checks
    answer names, code scanning by CodeQL, the review bot's approver, secret scanning, secret scanning push protection
    and allow auto-merge. Each part is present, missing, not readable (the token can't see it) or not required (a
    private repository runs no CodeQL). Required checks on an up-to-date branch is present where the ruleset requires
    an up-to-date branch, and also beside a merge queue that merges one pull request at a time, which tests each pull
    request on the default branch as it merges (the template's ADR-0904).

    A repository that wasn't made from the template, whose .copier-answers.yml has neither _src_path nor stack, needs
    only the checks that file names, and one whose file names none is missing the required checks part (the template's
    ADR-0932). A ruleset that requires more checks than those is no fault.

    The last line is the summary: "merge gate: complete", "merge gate: incomplete (<n> missing: <parts>[; <m> not
    readable: <parts>])", "merge gate: unreadable (<why>)", "merge gate: unenforceable (<why>)" for a repository whose
    plan gives it no ruleset, or "merge gate: not required (<why>)" under merge: person, the default when the line is
    missing. The exit code is 0 for complete or not required, 1 for incomplete or unenforceable, and 2 for unreadable:
    nothing missing, but something not readable.

    It warns (Write-Warning, the exit code unchanged) when AGENTS.md's Landing section says release: none and the
    container_dockerfile answer names a Dockerfile: no release publishes the images then, and the template renders no
    publish-image.yml (the template's ADR-0074). It warns the same way for a helm_chart answer that names charts, and
    when .copier-answers.yml can't be read, since it can't say then whether a release would publish either (the
    template's ADR-0076).

    It only reads. It reads every file from the default branch through gh's REST API, so GH_TOKEN or a gh login must
    reach the repository; the rulesets of the organization that apply to the default branch count too.

.PARAMETER Repository
    The repository as owner/name. Defaults to GH_REPO, then to the clone's origin remote.

.PARAMETER WithoutAutoMerge
    Leaves out the allow auto-merge part, for tools/Set-RepositoryBaseline.ps1, which turns it on once every other part
    is present.

.PARAMETER Merge
    Checks the gate as merge: auto, whatever AGENTS.md says, and reads no AGENTS.md: for
    tools/Set-RepositoryBaseline.ps1, which sets up the gate before the pull request that says merge: auto lands.
    Takes auto only, and not with -Landing or -KeepIssue, which follow AGENTS.md.

.PARAMETER Landing
    For the landing stage, before it turns on auto-merge: exits 1 unless the gate is complete, whatever else it finds,
    and adds the part no open merge-gate issue and, with -PullRequest, the part the pull request's Release: line.
    The landing stage runs the default branch's copy of this script, which reads the default branch's files, so a
    template update that brings a new required check, such as Code review pin, is judged by the gate as it was before
    the update and can land. Once it merges, the gate reports that check as missing, and no run lands another pull
    request, until tools/Set-RepositoryBaseline.ps1 requires it.

.PARAMETER PullRequest
    With -Landing only: the number of the pull request the landing stage is about to land. Where the approver's secret
    can't be read, as from a Claude Code cloud session whose proxy refuses GitHub's environment secrets, the review
    bot's approver is present when the newest review by ncode-review-approver[bot] on that pull request approves its
    head commit, which only a set-up approver can give; the part's detail names that evidence and why the secret
    couldn't be read (the template's ADR-0091). A secret GitHub answers 404 for stays missing.
    The pull request's Release: line is present when the description's line names the version the root version.json
    holds at the pull request's head, and missing when it names another, since .template/Publish-Release.ps1 tags no
    merge whose version.json holds another version than that line (the template's ADR-0945). A line with a prerelease
    label such as -alpha is missing too, since that script refuses it, and so is one that starts with a version but
    isn't major.minor.patch alone, such as 1.2 or 1.2.3 (patch), since that script reads it as no line. Both are missing
    with or without a version.json. The part is not required when the description has no line that starts with a
    version, AGENTS.md's Landing section says release: none, or the line is major.minor.patch and the head has no
    version.json.
    With such a major.minor.patch line there is one more part, no other landing pull request with the same release. It
    is missing while another open pull request into the default branch names that version and has auto-merge on or is in
    the merge queue, since the release workflow tags a version once (the template's ADR-0969).

.PARAMETER KeepIssue
    For the merge-gate workflow: keeps one open merge-gate issue while a part is missing or the gate is unenforceable,
    and closes every open one when the gate is complete or not required, or when the only parts it can't read are ones
    the workflow's token never sees (the approver's secret, secret scanning's settings, "Allow auto-merge" and a
    ruleset's bypass list). Exits 0 once the issue is kept, and 1, writing nothing, when it can't read the repository,
    AGENTS.md or any other part; a failed issue call throws. Not with -Landing.

.EXAMPLE
    ./.template/Test-MergeGate.ps1 -Repository NCodeGroup/Buffers
#>

[CmdletBinding()]
param([string]$Repository = $env:GH_REPO, [switch]$WithoutAutoMerge, [switch]$Landing, [switch]$KeepIssue, [string]$Merge, [int]$PullRequest)

$ErrorActionPreference = 'Stop'
if ($Landing -and $KeepIssue) { throw 'Pass -Landing or -KeepIssue, not both.' }
# -Merge takes auto only, compared case-sensitively below, which a ValidateSet, ignoring case, wouldn't do. The script
# reads it into $mergeValue and never assigns it: variable names ignore case, so a local named merge would be -Merge.
if ($PSBoundParameters.ContainsKey('Merge') -and $Merge -cne 'auto') { throw '-Merge takes auto only.' }
if ($Merge -and ($Landing -or $KeepIssue)) { throw 'Pass -Merge without -Landing and -KeepIssue: they follow what AGENTS.md says.' }
if ($PSBoundParameters.ContainsKey('PullRequest') -and -not $Landing) { throw 'Pass -PullRequest with -Landing only: it names the pull request the landing stage lands.' }
if ($PSBoundParameters.ContainsKey('PullRequest') -and $PullRequest -lt 1) { throw '-PullRequest takes a pull request number, 1 or more.' }

# With -Landing or -KeepIssue, every exit that isn't 0 is 1.
function Get-ExitCode([int]$Code) { if (($Landing -or $KeepIssue) -and $Code) { 1 } else { $Code } }

# Calls GitHub's REST API through gh and returns the HTTP status and the body, read from the response's own status line
# (--include), so stderr stays out of the body. A call that got no response has no status.
# tools/Set-RepositoryBaseline.ps1 has the same function; a change to one belongs in both.
function Invoke-HostApi([string]$Path) {
    $lines = @(& gh api --include $Path 2>$null)
    $status = $null
    if ($lines.Count -and $lines[0] -cmatch '^HTTP/\S+\s+([0-9]{3})\b') { $status = [int]$Matches[1] }
    $blank = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if (-not $lines[$i].Trim()) { $blank = $i; break } }
    $body = if ($blank -ge 0 -and $blank -lt $lines.Count - 1) { $lines[($blank + 1)..($lines.Count - 1)] -join "`n" } else { '' }
    [pscustomobject]@{ Status = $status; Body = $body }
}

# An answer of GitHub's REST API as objects. ConvertFrom-Json takes JSON whose end is missing, such as [{"number": 11,
# and answers what came before it, so .NET's parser, which refuses that, reads the text first. A text it refuses throws.
function ConvertFrom-HostJson {
    param([Parameter(ValueFromPipeline)][AllowEmptyString()][string]$Json)
    process {
        [System.Text.Json.JsonDocument]::Parse($Json).Dispose()
        $Json | ConvertFrom-Json -ErrorAction Stop
    }
}

# Why a call failed: the status and, when the answer has one, the API's message.
function Get-FailureReason($Response) {
    if ($null -eq $Response.Status) { return 'no response' }
    $message = try { "$(($Response.Body | ConvertFrom-HostJson).message)" } catch { '' }
    "HTTP $($Response.Status)$(if ($message) { ": $message" })"
}

# The text of a file as the contents API answers it; $null when it isn't base64 UTF-8 text.
function Get-ContentText([string]$Body) {
    try {
        $answer = $Body | ConvertFrom-HostJson
        if ($answer.encoding -ne 'base64' -or $null -eq $answer.content) { return $null }
        [Text.UTF8Encoding]::new($false, $true).GetString([Convert]::FromBase64String(($answer.content -replace '\s', '')))
    }
    catch { $null }
}

# A file of the default branch: Missing for a 404, else its Text, or Why when it can't be read.
function Get-RepositoryFile([string]$File) {
    $read = Invoke-HostApi "repos/$Repository/contents/${File}?ref=$branch"
    if ($read.Status -eq 404) { return @{ Missing = $true; Text = $null; Why = $null } }
    if ($read.Status -ne 200) { return @{ Missing = $false; Text = $null; Why = "couldn't read ${File}: $(Get-FailureReason $read)" } }
    $text = Get-ContentText $read.Body
    if ($null -eq $text) { return @{ Missing = $false; Text = $null; Why = "couldn't read ${File}: the contents API sent no base64 UTF-8 text" } }
    @{ Missing = $false; Text = $text; Why = $null }
}

# Whether the newest review by NCode Review's approver app on a pull request approves its head commit: Approved and
# Head (the head's short SHA), or Why it doesn't count. The login ends in [bot], which only the GitHub App of that name
# holds, and the review must be a Bot's. A read that fails counts as no approval.
function Get-ApproverApproval([int]$Number) {
    $pull = Invoke-HostApi "repos/$Repository/pulls/$Number"
    if ($pull.Status -ne 200) { return @{ Approved = $false; Why = "couldn't read #${Number}: $(Get-FailureReason $pull)" } }
    $head = try { "$(($pull.Body | ConvertFrom-HostJson).head.sha)" } catch { '' }
    if ($head -cnotmatch '^[0-9a-f]{40}\z') { return @{ Approved = $false; Why = "#${Number}'s answer names no head commit" } }
    $reviews = [Collections.Generic.List[object]]::new()
    for ($page = 1; ; $page++) {
        $read = Invoke-HostApi "repos/$Repository/pulls/$Number/reviews?per_page=100&page=$page"
        if ($read.Status -ne 200) { return @{ Approved = $false; Why = "couldn't read #${Number}'s reviews: $(Get-FailureReason $read)" } }
        # Assigned inside try, since a try's output unrolls an empty list to nothing.
        try { $batch = @($read.Body | ConvertFrom-HostJson) }
        catch { return @{ Approved = $false; Why = "#${Number}'s reviews aren't JSON" } }
        foreach ($review in $batch) { $reviews.Add($review) }
        if ($batch.Count -lt 100) { break }
    }
    $approver = @($reviews | Where-Object { $_.user -and "$($_.user.login)" -ceq 'ncode-review-approver[bot]' -and "$($_.user.type)" -ceq 'Bot' })
    if (-not $approver.Count) { return @{ Approved = $false; Why = "ncode-review-approver[bot] hasn't reviewed #$Number" } }
    $newest = $approver[-1]
    if ("$($newest.state)" -cne 'APPROVED' -or "$($newest.commit_id)" -cne $head) {
        return @{ Approved = $false; Why = "ncode-review-approver[bot]'s newest review of #$Number is $($newest.state) at $("$($newest.commit_id)".Substring(0, [Math]::Min(7, "$($newest.commit_id)".Length))), not an approval of its head $($head.Substring(0, 7))" }
    }
    @{ Approved = $true; Head = $head.Substring(0, 7) }
}

# The Landing section's merge value, by the rule workflow/Get-PlanState.ps1 reads every Landing key with (the last line
# counts); tools/Set-RepositoryBaseline.ps1 and tools/Get-AdoptionChecklist.ps1 hold the same function, and
# tests/Test-MergeGate.ps1 checks the three are the same text.
function Get-MergeValue([string]$Text) {
    $value = 'person'
    $inLanding = $false
    foreach ($line in $Text -split '\r?\n') {
        if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
        if ($inLanding -and $line -match '^## ') { break }
        if ($inLanding -and $line -match '^- merge:\s*(\S.*)$') {
            $value = $Matches[1].Trim()
            if ($value -match '^`(.+)`$' -or $value -match '^"(.+)"$') { $value = $Matches[1].Trim() }
            $value = ($value -split '\s+')[0]
        }
    }
    $value
}

# The Landing section's release value, none without the line, as .template/Publish-Release.ps1 reads it.
function Get-ReleaseValue([string]$Text) {
    $inLanding = $false
    foreach ($line in $Text -split '\r?\n') {
        if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
        if ($inLanding -and $line -match '^## ') { break }
        if ($inLanding -and $line -match '^- release:\s*(.*?)\s*$') { return ($Matches[1] -replace '^"(.*)"$', '$1') }
    }
    'none'
}

# Whether an active branch ruleset applies to the default branch: it names ~DEFAULT_BRANCH, ~ALL or the branch, and its
# exclude doesn't name the branch (the template's ADR-0064).
function Test-OnBranch($Ruleset, [string]$Branch) {
    if ($Ruleset.target -ne 'branch' -or $Ruleset.enforcement -ne 'active') { return $false }
    $include = @($Ruleset.conditions.ref_name.include)
    $exclude = @($Ruleset.conditions.ref_name.exclude)
    if ($exclude -contains "refs/heads/$Branch" -or $exclude -contains '~DEFAULT_BRANCH') { return $false }
    [bool]($include -contains '~DEFAULT_BRANCH' -or $include -contains '~ALL' -or $include -contains "refs/heads/$Branch")
}

# A write through gh's REST API; a call that exits non-zero throws. Stderr is kept for the failure message only, so a
# warning can't spoil the JSON the call returns.
function Invoke-GhWrite([string[]]$Arguments) {
    $answer = @(& gh api @Arguments 2>&1)
    $exitCode = $LASTEXITCODE
    $stderr = @($answer | Where-Object { $_ -is [Management.Automation.ErrorRecord] } | ForEach-Object { "$_" })
    $stdout = @($answer | Where-Object { $_ -isnot [Management.Automation.ErrorRecord] })
    if ($exitCode) { throw "gh api $($Arguments -join ' ') failed: $((@($stderr) + @($stdout)) -join ' ')" }
    $stdout -join "`n"
}

# The open merge-gate issues, oldest first, without pull requests; a read that fails throws.
# One page of 100 is enough: -KeepIssue keeps at most one open, -Landing needs only one to refuse, and a later run
# closes any past the first page.
function Get-OpenGateIssues {
    $read = Invoke-HostApi "repos/$Repository/issues?labels=merge-gate&state=open&per_page=100"
    if ($read.Status -ne 200) { throw "couldn't read the open merge-gate issues: $(Get-FailureReason $read)" }
    $items = try { @($read.Body | ConvertFrom-HostJson) } catch { throw "couldn't read the open merge-gate issues: an answer that is not JSON" }
    @($items | Where-Object { $_ -and -not $_.PSObject.Properties['pull_request'] } | Sort-Object { [int]$_.number })
}

# -KeepIssue, when nothing is missing: comments on and closes every open merge-gate issue.
function Close-GateIssues([string]$Comment) {
    $open = @(Get-OpenGateIssues)
    if (-not $open.Count) { Write-Output 'No merge-gate issue is open.'; return }
    foreach ($issue in $open) {
        $null = Invoke-GhWrite @("repos/$Repository/issues/$($issue.number)/comments", '-f', "body=$Comment")
        $null = Invoke-GhWrite @('-X', 'PATCH', "repos/$Repository/issues/$($issue.number)", '-f', 'state=closed', '-f', 'state_reason=completed')
        Write-Output "Closed #$($issue.number)."
    }
}

# -KeepIssue, when a part is missing or the gate is unenforceable: leaves one open merge-gate issue that lists them.
function Set-GateIssue([string[]]$MissingLines, [string[]]$UnreadableLines) {
    $body = (@(
            'The merge gate that merge: auto needs is incomplete, so nothing lands through auto-merge in this repository until it is complete again (the template''s ADR-0064). The merge-gate workflow checks it every week and after each change to the default branch''s workflows, and closes this issue once nothing is missing.'
            ''
            '## Missing'
            ''
        ) + $MissingLines + @(
            ''
            '## Not readable with the workflow''s token'
            ''
        ) + $(if ($UnreadableLines.Count) { $UnreadableLines } else { @('- Nothing.') }) + @(
            ''
            "Run ``tools/Set-RepositoryBaseline.ps1 -Repo $Repository -WhatIf`` from a clone of NCodeGroup/project-template to see every part with an admin's token, then without ``-WhatIf`` to set what it can."
        )) -join "`n"
    $open = @(Get-OpenGateIssues)
    $same = @($open | Where-Object { ("$($_.body)" -replace "`r`n", "`n").TrimEnd() -ceq $body })
    if ($same.Count) { Write-Output "#$($same[0].number) already lists what is missing."; return }
    $file = New-TemporaryFile
    try {
        [IO.File]::WriteAllText($file.FullName, $body + "`n", [Text.UTF8Encoding]::new($false))
        if ($open.Count) {
            $null = Invoke-GhWrite @('-X', 'PATCH', "repos/$Repository/issues/$($open[0].number)", '-F', "body=@$($file.FullName)")
            Write-Output "Updated #$($open[0].number)."
            return
        }
        if ((Invoke-HostApi "repos/$Repository/labels/merge-gate").Status -eq 404) {
            $null = Invoke-GhWrite @("repos/$Repository/labels", '-f', 'name=merge-gate', '-f', 'color=B60205', '-f', 'description=A part of the merge gate is missing')
        }
        $created = Invoke-GhWrite @("repos/$Repository/issues", '-f', 'title=The merge gate is incomplete', '-F', "body=@$($file.FullName)", '-f', 'labels[]=merge-gate')
        $url = try { "$(($created | ConvertFrom-Json -ErrorAction Stop).html_url)" } catch { '' }
        Write-Output "Opened $(if ($url) { $url } else { "an issue in $Repository" })."
    }
    finally {
        Remove-Item -LiteralPath $file.FullName -Force -ErrorAction SilentlyContinue
        if (Test-Path -LiteralPath $file.FullName) { Write-Warning "Couldn't remove the temporary file $($file.FullName)." }
    }
}
$closedComment = 'The merge gate is complete, so this issue is done. The merge-gate workflow opens a new one if a part goes missing.'

if (-not $Repository) {
    $remote = "$(git -C (Split-Path -Parent $PSScriptRoot) remote get-url origin 2>$null)".Trim()
    if ($remote -match 'github\.com[/:]([^/]+/[^/]+?)(?:\.git)?/?$') { $Repository = $Matches[1] }
}
# A name can start with a dot, as an organization's .github does, but is never . or .., which would leave the
# repos/<owner>/<name> path. -cnotmatch, because a case-insensitive match takes the Kelvin sign (U+212A) for a K.
if (-not $Repository -or $Repository -cnotmatch '^[A-Za-z0-9][A-Za-z0-9-]{0,38}/(?!\.\.?\z)[A-Za-z0-9._][A-Za-z0-9._-]{0,99}\z') { throw 'Pass -Repository <owner/name>.' }

$infoRead = Invoke-HostApi "repos/$Repository"
$info = if ($infoRead.Status -eq 200) { try { $infoRead.Body | ConvertFrom-HostJson } catch { $null } }
if (-not $info -or -not $info.default_branch) {
    $why = if ($infoRead.Status -eq 200) { 'an answer that is not JSON with a default branch' } else { Get-FailureReason $infoRead }
    Write-Output "merge gate: unreadable (couldn't read repos/${Repository}: $why)"
    exit (Get-ExitCode 2)
}
$branch = "$($info.default_branch)"

$mergeValue = $Merge
if (-not $Merge) {
    $agents = Get-RepositoryFile 'AGENTS.md'
    if ($agents.Why) { Write-Output "merge gate: unreadable ($($agents.Why))"; exit (Get-ExitCode 2) }
    $mergeValue = if ($agents.Missing) { 'person' } else { Get-MergeValue $agents.Text }
    if (-not $agents.Missing -and (Get-ReleaseValue $agents.Text) -ceq 'none') {
        $answers = Get-RepositoryFile '.copier-answers.yml'
        if ($answers.Why) { Write-Warning "AGENTS.md's Landing section says release: none, but .copier-answers.yml couldn't be read ($($answers.Why)), so this check can't say whether a release would publish the project's container images or Helm charts (the template's ADR-0074 and ADR-0076)." }
        if ($answers.Text -match '(?m)^container_dockerfile:[ \t]*[''"]?[^\s''"#]') {
            Write-Warning "AGENTS.md's Landing section says release: none, so no release publishes the container images the container_dockerfile answer names: the template renders no .github/workflows/publish-image.yml under it, and the Container image check runs alone. To publish them from each release, change the line to - release: tag+release and run ./.template/Update-Project.ps1 (the template's ADR-0074)."
        }
        if ($answers.Text -match '(?m)^helm_chart:[ \t]*[''"]?[^\s''"#]') {
            Write-Warning "AGENTS.md's Landing section says release: none, so no release publishes the Helm charts the helm_chart answer names: the template renders no .github/workflows/publish-chart.yml under it, and the Helm chart check runs alone. To publish them from each release, change the line to - release: tag+release and run ./.template/Update-Project.ps1 (the template's ADR-0076)."
        }
    }
}
if ($mergeValue -cne 'auto') {
    $says = if ($mergeValue -ceq 'person') { 'merge: person' } else { "merge: $mergeValue, which is neither person nor auto, so the repository lands as under merge: person" }
    $outside = if ($Landing) { '; nothing lands through auto-merge outside merge: auto' } else { '' }
    Write-Output "merge gate: not required (AGENTS.md's Landing section says $says$outside)"
    if ($KeepIssue) { Close-GateIssues "AGENTS.md's Landing section doesn't say merge: auto, so the merge gate isn't required and this issue is done."; exit 0 }
    exit $(if ($Landing) { 1 } else { 0 })
}

# The rulesets: every one read in full, or why they couldn't be.
$rulesetsWhy = $null
$rulesets = @()
$list = Invoke-HostApi "repos/$Repository/rulesets"
if ($list.Status -eq 403 -and (Get-FailureReason $list) -like '*Upgrade to GitHub*') {
    $unenforceable = "$(Get-FailureReason $list); a repository whose plan gives it no ruleset can't require any part of the gate, so it can't say merge: auto, and a person merges its pull requests; the template's ADR-0064 and ADR-0056"
    Write-Output "merge gate: unenforceable ($unenforceable)"
    if ($KeepIssue) { Set-GateIssue @("- $unenforceable") @(); exit 0 }
    exit 1
}
$summaries = @()
if ($list.Status -eq 200) {
    try { $summaries = @($list.Body | ConvertFrom-HostJson) } catch { $rulesetsWhy = "couldn't read the rulesets: an answer that is not JSON" }
}
else { $rulesetsWhy = "couldn't read the rulesets: $(Get-FailureReason $list)" }
if (-not $rulesetsWhy) {
    foreach ($summary in $summaries) {
        $one = Invoke-HostApi "repos/$Repository/rulesets/$($summary.id)"
        $full = if ($one.Status -eq 200) { try { $one.Body | ConvertFrom-HostJson } catch { $null } }
        if ($full) { $rulesets += $full; continue }
        $rulesetsWhy = "couldn't read ruleset $($summary.id): $(if ($one.Status -eq 200) { 'an answer that is not JSON' } else { Get-FailureReason $one })"
        break
    }
}
$applying = @($rulesets | Where-Object { Test-OnBranch $_ $branch })
$rules = @($applying | ForEach-Object { @($_.rules) } | Where-Object { $_ })

$parts = [System.Collections.Generic.List[object]]::new()
function Add-Part([string]$Name, [string]$State, [string]$Detail = '', [bool]$TokenBlind = $false) {
    $parts.Add([pscustomobject]@{ Name = $Name; State = $State; Detail = $Detail; TokenBlind = $TokenBlind })
}
# A ruleset part: not readable when the rulesets weren't, present when $Present, else missing with the usual detail.
function Add-RulesetPart([string]$Name, [bool]$Present, [string]$Fix = 'tools/Set-RepositoryBaseline.ps1 sets it') {
    if ($rulesetsWhy) { Add-Part $Name 'not readable' $rulesetsWhy }
    elseif ($Present) { Add-Part $Name 'present' }
    else { Add-Part $Name 'missing' "no active ruleset on $branch has it; $Fix" }
}
# The jobs the template renders for the repository, the end-to-end check its e2e_check answer names and, once each, the
# checks its required_checks answer names, from its .copier-answers.yml (the template's ADR-0064 and ADR-0903). A file
# with neither _src_path nor stack says the repository wasn't made from the template, so the template renders no job.
function Get-RequiredContexts([string]$AnswersText) {
    function Read-Answer([string]$Key) {
        # Copier folds a long answer onto indented lines after its first, which YAML joins with a space.
        $line = [regex]::Match($AnswersText, "(?m)^${Key}:[ \t]*([^\r\n]*(?:\r?\n[ \t]+[^\r\n]*)*)")
        if ($line.Success) { (($line.Groups[1].Value -replace '[ \t]*\r?\n[ \t]+', ' ') -replace '\s+#.*$', '').Trim().Trim('"', "'") }
    }
    $contexts = @()
    # Copier writes _src_path and the template always asks for stack, so a file with neither is one a repository not
    # made from the template wrote for the baseline, and the template renders no job for it (ADR-0932).
    if ($AnswersText -cmatch '(?m)^(_src_path|stack):') {
        $contexts += 'build-and-test', 'Markdown checks', 'Dependency review'
        if ((Read-Answer 'stack') -ceq 'dotnet' -and (Read-Answer 'nuget_package') -ceq 'true') { $contexts += 'reproducible-build' }
        if ((Read-Answer 'contributions') -ceq 'open') { $contexts += 'Check sign-off' }
        if (Read-Answer 'container_dockerfile') { $contexts += 'Container image' }
        if (Read-Answer 'helm_chart') { $contexts += 'Helm chart' }
        if ((Read-Answer 'code_review') -ceq 'true') { $contexts += 'Code review pin' }
    }
    $e2e = Read-Answer 'e2e_check'
    if ($e2e) { $contexts += $e2e }
    # A comma written twice, ,, is a comma in a check's name; each other comma separates two names.
    foreach ($check in @([regex]::Matches("$(Read-Answer 'required_checks')", '(?:[^,]|,,)+') | ForEach-Object { $_.Value.Replace(',,', ',').Trim() } | Where-Object { $_ })) {
        if ($contexts -cnotcontains $check) { $contexts += $check }
    }
    $contexts
}
# Every item of the list GitHub's REST API answers at $Path, which ends in ? or &, a page of 100 at a time. Why says
# what went wrong with a read that failed or answered no list.
function Read-HostList([string]$Path) {
    $items = [System.Collections.Generic.List[object]]::new()
    for ($page = 1; ; $page++) {
        $read = Invoke-HostApi "${Path}per_page=100&page=$page"
        if ($read.Status -ne 200) { return @{ Items = @(); Why = Get-FailureReason $read } }
        if (-not $read.Body.TrimStart().StartsWith('[')) { return @{ Items = @(); Why = 'an answer that is no list' } }
        try { $batch = @($read.Body | ConvertFrom-HostJson) }
        catch { return @{ Items = @(); Why = "an answer that isn't JSON" } }
        foreach ($item in $batch) { $items.Add($item) }
        if ($batch.Count -lt 100) { return @{ Items = $items.ToArray(); Why = '' } }
    }
}
# No other open pull request into the default branch that is landing names $Version, as $Pattern reads a Release: line
# (the template's ADR-0969): the release workflow would tag it for the first merge and fail for the second. GitHub
# reports no auto-merge on a pull request in the merge queue, so its newest queue event says whether it is there.
function Add-SameReleasePart([int]$Number, [string]$Version, [string]$Pattern) {
    $name = 'no other landing pull request with the same release'
    $open = Read-HostList "repos/$Repository/pulls?state=open&"
    if ($open.Why) { Add-Part $name 'not readable' "couldn't read the open pull requests: $($open.Why)"; return }
    foreach ($other in $open.Items) {
        if ($other.number -eq $Number -or "$($other.base.ref)" -cne $branch) { continue }
        $named = [regex]::Match("$($other.body)", $Pattern).Groups['version'].Value
        if (($named -replace '^v') -cne ($Version -replace '^v')) { continue }
        $how = 'has auto-merge on'
        if ($null -eq $other.auto_merge) {
            $read = Read-HostList "repos/$Repository/issues/$($other.number)/events?"
            if ($read.Why) { Add-Part $name 'not readable' "couldn't read #$($other.number)'s events: $($read.Why)"; return }
            $queue = @($read.Items | Where-Object { "$($_.event)" -cin 'added_to_merge_queue', 'removed_from_merge_queue' })
            if (-not $queue.Count -or $queue[-1].event -cne 'added_to_merge_queue') { continue }
            $how = 'is in the merge queue'
        }
        Add-Part $name 'missing' "#$($other.number) $how and names the release $Version too: wait until it merges, then give #$Number the next version"
        return
    }
    Add-Part $name 'present'
}
# The pull request's Release: line, read as .template/Publish-Release.ps1 reads it, against version.json at its head. A
# read that fails leaves the part not readable: only a 404 that says Not Found means the head has no version.json.
function Add-ReleaseLinePart([int]$Number) {
    $name = "the pull request's Release: line"
    if ((Get-ReleaseValue $agents.Text) -ceq 'none') { Add-Part $name 'not required' "AGENTS.md's Landing section says release: none"; return }
    $read = Invoke-HostApi "repos/$Repository/pulls/$Number"
    if ($read.Status -ne 200) { Add-Part $name 'not readable' "couldn't read #${Number}: $(Get-FailureReason $read)"; return }
    $pull = try { $read.Body | ConvertFrom-HostJson } catch { $null }
    $sha = "$($pull.head.sha)"
    if ($sha -cnotmatch '^[0-9a-f]{40}\z') { Add-Part $name 'not readable' "#${Number}'s answer names no head commit"; return }
    # The patterns of $labelled, $released and $unread here, of Get-PlannedRelease in .template/Publish-Release.ps1 and
    # of Get-RequestRelease in .template/Get-PlanState.ps1 each hold the shape of a Release: line: change them together.
    $labelled = [regex]::Match("$($pull.body)", '(?mi)^Release:[ \t]*(?<version>v?[0-9]+\.[0-9]+\.[0-9]+-[0-9A-Za-z.-]+)[ \t]*\r?$')
    if ($labelled.Success) { Add-Part $name 'missing' "#${Number}'s description says Release: $($labelled.Groups['version'].Value), a version with a prerelease label, which the release workflow refuses after the merge: write major.minor.patch"; return }
    # The shape $labelled reads above, without a prerelease label, and $unread below reads more loosely.
    $released = '(?mi)^Release:[ \t]*(?<version>v?[0-9]+\.[0-9]+\.[0-9]+)[ \t]*\r?$'
    $line = [regex]::Match("$($pull.body)", $released)
    if (-not $line.Success) {
        # .template/Publish-Release.ps1 reads such a line as none, so the merge wouldn't release the version it names.
        # It is a line that neither $labelled nor $released above matches.
        $unread = [regex]::Match("$($pull.body)", '(?mi)^Release:[ \t]*(?<text>(?:v[0-9]|[0-9]+\.[0-9])[^\r\n]*)')
        if ($unread.Success) { Add-Part $name 'missing' "#${Number}'s description says Release: $($unread.Groups['text'].Value.Trim()), which the release workflow reads as no Release: line: write major.minor.patch and nothing after it" }
        else { Add-Part $name 'not required' "#${Number}'s description has no Release: line" }
        return
    }
    Add-SameReleasePart $Number $line.Groups['version'].Value $released
    $head = $sha.Substring(0, 7)
    $file = Invoke-HostApi "repos/$Repository/contents/version.json?ref=$sha"
    if ($file.Status -eq 404 -and (Get-FailureReason $file) -ceq 'HTTP 404: Not Found') { Add-Part $name 'not required' "#${Number}'s head $head has no version.json"; return }
    if ($file.Status -ne 200) { Add-Part $name 'not readable' "couldn't read version.json at #${Number}'s head ${head}: $(Get-FailureReason $file)"; return }
    $held = try { "$((Get-ContentText $file.Body | ConvertFrom-HostJson).version)" } catch { '' }
    if (-not $held) { Add-Part $name 'not readable' "version.json at #${Number}'s head $head names no version"; return }
    $said = $line.Groups['version'].Value
    if ($held -ceq ($said -replace '^v')) { Add-Part $name 'present' }
    else { Add-Part $name 'missing' "#${Number}'s description says Release: $said, but version.json at its head $head holds ${held}: change the one that is wrong, since the release workflow tags no merge where the two differ" }
}
function Get-RuleParameters([string]$Type) { @($rules | Where-Object { $_.type -eq $Type } | ForEach-Object { $_.parameters }) }

$pullRequests = @(Get-RuleParameters 'pull_request')
Add-RulesetPart 'pull requests required' ([bool]@($rules | Where-Object type -eq 'pull_request').Count)
Add-RulesetPart 'force pushes refused' ([bool]@($rules | Where-Object type -eq 'non_fast_forward').Count)
Add-RulesetPart 'deletion refused' ([bool]@($rules | Where-Object type -eq 'deletion').Count)
Add-RulesetPart 'stale approvals dismissed on push' ([bool]@($pullRequests | Where-Object { $_.dismiss_stale_reviews_on_push -eq $true }).Count)
Add-RulesetPart 'every conversation resolved' ([bool]@($pullRequests | Where-Object { $_.required_review_thread_resolution -eq $true }).Count)
Add-RulesetPart 'one approval, of the last push' ([bool]@($pullRequests | Where-Object { [int]$_.required_approving_review_count -ge 1 -and $_.require_last_push_approval -eq $true }).Count) "tools/Set-RepositoryBaseline.ps1 requires it once NCode Review's approver is set up"

# A ruleset answer without bypass_actors, which GitHub sends to someone who can't edit the ruleset, is never present.
if ($rulesetsWhy) { Add-Part 'no bypass actor' 'not readable' $rulesetsWhy }
elseif (-not $applying.Count) { Add-Part 'no bypass actor' 'missing' "no active ruleset on $branch has it; tools/Set-RepositoryBaseline.ps1 sets it" }
else {
    $withActors = @($applying | Where-Object { $_.PSObject.Properties['bypass_actors'] -and @($_.bypass_actors).Count })
    $without = @($applying | Where-Object { -not $_.PSObject.Properties['bypass_actors'] })
    if ($withActors.Count) { Add-Part 'no bypass actor' 'missing' "'$($withActors[0].name)' lets $(@($withActors[0].bypass_actors).Count) actor(s) bypass it" }
    elseif ($without.Count) { Add-Part 'no bypass actor' 'not readable' "GitHub shows a ruleset's bypass actors only to someone who can edit it" $true }
    else { Add-Part 'no bypass actor' 'present' }
}

Add-RulesetPart 'merge queue' ([bool]@($rules | Where-Object type -eq 'merge_queue').Count)
# A merge queue that merges one pull request at a time tests each on the default branch as it merges, so it stands in
# for the up-to-date requirement (the template's ADR-0904).
$oneAtATime = [bool]@(Get-RuleParameters 'merge_queue' | Where-Object { [int]$_.max_entries_to_merge -eq 1 }).Count
Add-RulesetPart 'required checks on an up-to-date branch' ($oneAtATime -or [bool]@(Get-RuleParameters 'required_status_checks' | Where-Object { $_.strict_required_status_checks_policy -eq $true }).Count) 'run tools/Set-RepositoryBaseline.ps1 with -RequireChecks'

# GitHub Actions' app id: a required check counts only when the ruleset requires it from the app that reports it.
$actionsAppId = 15368
# Part 10: the jobs the template renders, each required from GitHub Actions (the template's ADR-0064).
$answers = Get-RepositoryFile '.copier-answers.yml'
if ($answers.Why) { Add-Part 'required checks' 'not readable' $answers.Why }
elseif ($answers.Missing) {
    Add-Part 'required checks' 'not readable' "no .copier-answers.yml names the repository's checks, so the gate can't tell which it needs"
}
else {
    $contexts = @(Get-RequiredContexts $answers.Text)
    if (-not $contexts.Count) { Add-Part 'required checks' 'missing' '.copier-answers.yml names no check: name them in its required_checks answer' }
    $checks = @(Get-RuleParameters 'required_status_checks' | ForEach-Object { @($_.required_status_checks) } | Where-Object { $_ })
    foreach ($context in $contexts) {
        $name = "required check $context"
        if ($rulesetsWhy) { Add-Part $name 'not readable' $rulesetsWhy; continue }
        $found = @($checks | Where-Object { $_.context -ceq $context })
        if (-not $found.Count) {
            Add-Part $name 'missing' "not required; run tools/Set-RepositoryBaseline.ps1 -Repo $Repository from a project-template clone, which requires each check .copier-answers.yml implies once its job is on $branch; when CI runs that job under another name, rename the job to $context, and require $context before merging the rename, since its pull request can't report the old name"
        }
        elseif (@($found | Where-Object { $_.integration_id -eq $actionsAppId }).Count) { Add-Part $name 'present' }
        else {
            $id = $found[0].integration_id
            Add-Part $name 'missing' "required from $(if ($null -eq $id) { 'any app, not GitHub Actions' } else { "app $id" })"
        }
    }
}

if ($info.private) { Add-Part 'code scanning by CodeQL' 'not required' "CodeQL runs only in a public repository; the template's ADR-0056" }
else {
    $codeQL = @(Get-RuleParameters 'code_scanning' | Where-Object { @($_.code_scanning_tools | ForEach-Object { $_.tool }) -contains 'CodeQL' })
    Add-RulesetPart 'code scanning by CodeQL' ([bool]$codeQL.Count)
}

# Part 12: the review bot's approver, which needs the workflow's inputs and the environment's secret.
$review = Get-RepositoryFile '.github/workflows/code-review.yml'
if ($review.Why) { Add-Part "the review bot's approver" 'not readable' $review.Why }
elseif ($review.Missing) { Add-Part "the review bot's approver" 'missing' 'no .github/workflows/code-review.yml' }
elseif ($review.Text -notmatch '(?m)^[ \t]+approve:[ \t]*["'']?true["'']?[ \t]*(?:#[^\r\n]*)?\r?$' -or $review.Text -notmatch '(?m)^[ \t]+approver-private-key:[ \t]*(?:"[^"\r\n]+"|''[^''\r\n]+''|[^\s#"''])') {
    Add-Part "the review bot's approver" 'missing' "code-review.yml doesn't pass approve: true and approver-private-key"
}
else {
    $secret = Invoke-HostApi "repos/$Repository/environments/code-review/secrets/NCODE_REVIEW_APPROVER_PRIVATE_KEY"
    if ($secret.Status -eq 200) { Add-Part "the review bot's approver" 'present' }
    elseif ($secret.Status -eq 404 -and $KeepIssue) {
        # GitHub may answer a token without the secrets permission 404 rather than 403.
        Add-Part "the review bot's approver" 'not readable' "the workflow's token can't tell a missing NCODE_REVIEW_APPROVER_PRIVATE_KEY from one it may not see; tools/Set-RepositoryBaseline.ps1 and the landing stage read it with a maintainer's token" $true
    }
    elseif ($secret.Status -eq 404) { Add-Part "the review bot's approver" 'missing' 'its code-review environment has no NCODE_REVIEW_APPROVER_PRIVATE_KEY: run tools/Enable-CodeReview.ps1 -ApproverPrivateKeyPath from NCodeGroup/code-review' }
    elseif ($PullRequest) {
        # The secret can't be read, as from a session whose proxy refuses environment secrets: the approver's approval
        # of the head being landed shows it is set up (the template's ADR-0091).
        $evidence = Get-ApproverApproval $PullRequest
        if ($evidence.Approved) { Add-Part "the review bot's approver" 'present' "ncode-review-approver[bot] approved #$PullRequest's head $($evidence.Head); the secret couldn't be read: $(Get-FailureReason $secret)" }
        else { Add-Part "the review bot's approver" 'not readable' "couldn't read the approver's secret: $(Get-FailureReason $secret); $($evidence.Why)" $true }
    }
    else { Add-Part "the review bot's approver" 'not readable' "couldn't read the approver's secret: $(Get-FailureReason $secret)" $true }
}

# Parts 13 and 14: secret scanning, as the repository's answer shows it to an admin.
$analysis = $info.PSObject.Properties['security_and_analysis']
foreach ($pair in @(@('secret scanning', 'secret_scanning'), @('secret scanning push protection', 'secret_scanning_push_protection'))) {
    $setting = if ($analysis -and $analysis.Value) { $analysis.Value.PSObject.Properties[$pair[1]] }
    if (-not $setting -or -not $setting.Value) { Add-Part $pair[0] 'not readable' 'GitHub shows it to an admin only' $true }
    elseif ("$($setting.Value.status)" -eq 'enabled') { Add-Part $pair[0] 'present' }
    else { Add-Part $pair[0] 'missing' 'tools/Set-RepositoryBaseline.ps1 turns it on in a public repository' }
}

# Part 15: "Allow auto-merge", which the baseline turns on only once every other part is present.
if (-not $WithoutAutoMerge) {
    $autoMerge = $info.PSObject.Properties['allow_auto_merge']
    if (-not $autoMerge -or $null -eq $autoMerge.Value) { Add-Part 'allow auto-merge' 'not readable' 'GitHub shows it only to someone who may change it' $true }
    elseif ($autoMerge.Value -eq $true) { Add-Part 'allow auto-merge' 'present' }
    else { Add-Part 'allow auto-merge' 'missing' 'tools/Set-RepositoryBaseline.ps1 turns it on once every other part is present' }
}

# Part 16, only with -Landing: no open merge-gate issue.
if ($Landing) {
    try {
        $issues = @(Get-OpenGateIssues)
        if ($issues.Count) { Add-Part 'no open merge-gate issue' 'missing' "#$($issues[0].number) is open: $($issues[0].html_url)" }
        else { Add-Part 'no open merge-gate issue' 'present' }
    }
    catch { Add-Part 'no open merge-gate issue' 'not readable' $_.Exception.Message }
}

# Part 17, only with -Landing and -PullRequest: the description's Release: line.
if ($Landing -and $PullRequest) { Add-ReleaseLinePart $PullRequest }

foreach ($part in $parts) { Write-Output "merge gate: $($part.Name): $($part.State)$(if ($part.Detail) { " ($($part.Detail))" })" }
$missing = @($parts | Where-Object State -eq 'missing')
$unreadable = @($parts | Where-Object State -eq 'not readable')
if ($missing.Count) {
    $text = "$($missing.Count) missing: $(($missing.Name) -join ', ')"
    if ($unreadable.Count) { $text += "; $($unreadable.Count) not readable: $(($unreadable.Name) -join ', ')" }
    Write-Output "merge gate: incomplete ($text)"
    if ($KeepIssue) {
        Set-GateIssue @($missing | ForEach-Object { "- $($_.Name)$(if ($_.Detail) { ": $($_.Detail)" })" }) @($unreadable | ForEach-Object { "- $($_.Name)$(if ($_.Detail) { ": $($_.Detail)" })" })
        exit 0
    }
    exit 1
}
if ($unreadable.Count) {
    Write-Output "merge gate: unreadable ($($unreadable.Count) not readable: $(($unreadable.Name) -join ', '))"
    # Closing an issue says the gate is complete (the template's ADR-0064), which only a read the workflow's token can
    # never make may leave unsaid.
    if ($KeepIssue) {
        $seen = @($unreadable | Where-Object { -not $_.TokenBlind })
        if (-not $seen.Count) { Close-GateIssues $closedComment; exit 0 }
        Write-Output "Left any open merge-gate issue as it is: the workflow's token should read $(($seen.Name) -join ', '), but couldn't, so this run can't tell whether the gate is complete."
        exit 1
    }
    exit (Get-ExitCode 2)
}
Write-Output 'merge gate: complete'
if ($KeepIssue) { Close-GateIssues $closedComment }
exit 0
