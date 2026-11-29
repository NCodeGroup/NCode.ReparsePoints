# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Check that a .NET library's README.md opens with the template's header block and follows its section layout.

.DESCRIPTION
    From the project template; template updates replace this file (the template's ADR-0055). A .NET library's README.md
    (stack dotnet, nuget_package true in .copier-answers.yml) opens with a header the template renders from the answers
    between the lines <!-- template:readme-header --> and <!-- /template:readme-header -->: the package icon, the title,
    the description and one row of badges, NuGet version and downloads, CI, target framework, documentation, license,
    OpenSSF Scorecard and OpenSSF Best Practices, each only when its answer is set. The block is the template's, and
    every update renders it again; every other line of README.md is the project's. Below it come a few paragraphs on
    what the library is for, then ## Installation, ## Quick start and ## Usage, the project's own sections, and
    ## Project.

    The check names each gap on a line of its own, "README.md: <gap>": no README.md, no block, a block that differs
    from what the answers render, a blank repository answer, which leaves the header without its CI, target framework,
    license and Scorecard badges, a missing section, and sections out of order. A heading inside a ``` or ~~~ fence
    doesn't count: a fence closes only on a line that holds a run of its character at least as long as the one that
    opened it, and one that never closes runs to the end of the file. It exits 1 when there is a gap, else 0; with -WarnOnly it prints each gap as a warning and exits 0.
    Outside a .NET library there is nothing to check.

    With -Fix, it renders the block again between its markers, or puts it at the top of a README.md that has none,
    and leaves a README.md alone whose markers aren't one opening line followed by one closing line, naming that gap,
    keeping every other line, the file's line endings and its final newline, then prints the gaps left and exits 0.
    template/README.md.jinja renders the same lines for a new library; the template's tests/Test-Readme.ps1 checks that
    the two agree.

.PARAMETER Root
    The repository root. Defaults to the folder above this script's.

.PARAMETER Fix
    Render the header block again, or add it at the top of README.md.

.PARAMETER WarnOnly
    Print each gap as a warning and exit 0, as CI does for one template release before a gap fails it.

.EXAMPLE
    ./.template/Test-Readme.ps1

.EXAMPLE
    ./.template/Test-Readme.ps1 -Fix
#>
[CmdletBinding()]
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [switch]$Fix,
    [switch]$WarnOnly
)
$ErrorActionPreference = 'Stop'
$Root = [IO.Path]::GetFullPath($Root)
$begin = '<!-- template:readme-header -->'
$end = '<!-- /template:readme-header -->'
$sections = 'Installation', 'Quick start', 'Usage', 'Project'

# An answer from .copier-answers.yml. PyYAML, which writes the file, folds a long value over several lines, each
# continuation line indented, and quotes some values: the lines are joined with one space and the quotes removed.
function Get-Answer([string]$Key) {
    $answers = Join-Path $Root '.copier-answers.yml'
    if (-not (Test-Path -LiteralPath $answers)) { return }
    $lines = @(Get-Content -LiteralPath $answers)
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch "^${Key}:(?:\s+(.*?))?\s*$") { continue }
        $parts = @($Matches[1])
        for ($j = $i + 1; $j -lt $lines.Count -and $lines[$j] -match '^\s+\S' -and $lines[$j] -notmatch '^\s*-\s'; $j++) { $parts += $lines[$j].Trim() }
        $value = ($parts | Where-Object { $_ }) -join ' '
        if ($value.Length -ge 2 -and $value.StartsWith("'") -and $value.EndsWith("'")) { return $value.Substring(1, $value.Length - 2).Replace("''", "'") }
        if ($value.Length -ge 2 -and $value.StartsWith('"') -and $value.EndsWith('"')) { return $value.Substring(1, $value.Length - 2).Replace('\"', '"').Replace('\\', '\') }
        return $value
    }
}

# The header's lines, as template/README.md.jinja renders them: change both together.
function Get-ReadmeHeader {
    $name = Get-Answer 'project_name'
    $description = Get-Answer 'project_description'
    $icon = Get-Answer 'package_icon'
    $author = Get-Answer 'author_name'
    $repository = Get-Answer 'repository'
    $docs = Get-Answer 'docs_url'
    $mainProject = Get-Answer 'main_project'
    $license = Get-Answer 'license'
    $bestPractices = Get-Answer 'best_practices_project'
    $id = "$mainProject" -replace '^.*/|\.csproj$', ''
    $begin
    if ($icon) {
        '<p align="center">'
        "  <img src=`"$icon`" alt=`"$author`" width=`"96`" height=`"96`">"
        '</p>'
        ''
    }
    "<h1 align=`"center`">$name</h1>"
    if ($description) {
        ''
        '<p align="center">'
        "  $description"
        '</p>'
    }
    ''
    '<p align="center">'
    "  <a href=`"https://www.nuget.org/packages/$id/`"><img alt=`"NuGet version`" src=`"https://img.shields.io/nuget/v/${id}?logo=nuget`"></a>"
    "  <a href=`"https://www.nuget.org/packages/$id/`"><img alt=`"NuGet downloads`" src=`"https://img.shields.io/nuget/dt/${id}?logo=nuget`"></a>"
    if ($repository) {
        "  <a href=`"https://github.com/$repository/actions/workflows/ci.yml?query=branch%3Amain`"><img alt=`"CI`" src=`"https://github.com/$repository/actions/workflows/ci.yml/badge.svg?branch=main`"></a>"
        $raw = [uri]::EscapeDataString("https://raw.githubusercontent.com/$repository/main/$mainProject")
        "  <a href=`"https://www.nuget.org/packages/$id#supportedframeworks-body-tab`"><img alt=`"Target framework`" src=`"https://img.shields.io/badge/dynamic/xml?url=$raw&query=%2F%2FTargetFramework%20%7C%20%2F%2FTargetFrameworks&label=target&logo=dotnet&color=512BD4`"></a>"
    }
    if ($docs) {
        # shields.io reads - and _ as separators, so a host's own are doubled.
        $host_ = ($docs -replace '^https?://|/.*$', '').Replace('-', '--').Replace('_', '__')
        "  <a href=`"$docs`"><img alt=`"Documentation`" src=`"https://img.shields.io/badge/docs-$host_-512BD4`"></a>"
    }
    if ($repository -and $license -cin 'Apache-2.0', 'MIT', 'Proprietary') {
        "  <a href=`"LICENSE.txt`"><img alt=`"License`" src=`"https://img.shields.io/github/license/$repository`"></a>"
    }
    if ($repository) {
        "  <a href=`"https://scorecard.dev/viewer/?uri=github.com/$repository`"><img alt=`"OpenSSF Scorecard`" src=`"https://api.scorecard.dev/projects/github.com/$repository/badge`"></a>"
    }
    if ($bestPractices) {
        "  <a href=`"https://www.bestpractices.dev/projects/$bestPractices`"><img alt=`"OpenSSF Best Practices`" src=`"https://www.bestpractices.dev/projects/$bestPractices/badge`"></a>"
    }
    '</p>'
    $end
}

# Where README.md's header markers are: State none without either marker, pair for one opening marker line and one
# closing marker line after it, with their indexes, and broken for anything else, such as a lone or a doubled marker.
function Get-MarkerState([string[]]$Lines) {
    $opening = @(for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i] -ceq $begin) { $i } })
    $closing = @(for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i] -ceq $end) { $i } })
    if (-not $opening.Count -and -not $closing.Count) { return [pscustomobject]@{ State = 'none' } }
    if ($opening.Count -eq 1 -and $closing.Count -eq 1 -and $closing[0] -gt $opening[0]) { return [pscustomobject]@{ State = 'pair'; First = $opening[0]; Last = $closing[0] } }
    [pscustomobject]@{ State = 'broken' }
}

# The gaps in README.md's lines, each a phrase that follows "README.md: ".
function Get-ReadmeGap([string[]]$Lines, [string[]]$Header) {
    $markers = Get-MarkerState $Lines
    $first = $markers.First
    $last = $markers.Last
    if ($markers.State -eq 'none') {
        "has no template header block: $begin … $end at its top; ./.template/Test-Readme.ps1 -Fix adds it"
    }
    elseif ($markers.State -eq 'broken') {
        "its header markers aren't one $begin line followed by one $end line; put them back, then ./.template/Test-Readme.ps1 -Fix renders the block again"
    }
    elseif (($Lines[$first..$last] -join "`n") -cne ($Header -join "`n")) {
        'its header block differs from what the answers render; ./.template/Test-Readme.ps1 -Fix renders it again'
    }
    if (-not (Get-Answer 'repository')) {
        "the repository answer is blank, so the header has no CI, target framework, license or Scorecard badge: run .\.template\Update-Project.ps1 -Data @{ repository = '<Owner/Name>' }"
    }
    $found = [Collections.Generic.List[string]]::new()
    # A fence opens with a run of three or more ` or ~ and closes on a line that holds only a run of the same character at
    # least as long, as CommonMark has it; one that never closes runs to the end of the file.
    $fence = $null
    foreach ($line in $Lines) {
        if ($fence) {
            if ($line -match '^\s{0,3}(`{3,}|~{3,})\s*$' -and $Matches[1][0] -eq $fence.Char -and $Matches[1].Length -ge $fence.Length) { $fence = $null }
            continue
        }
        if ($line -match '^\s{0,3}(`{3,}|~{3,})') {
            $fence = @{ Char = $Matches[1][0]; Length = $Matches[1].Length }
            continue
        }
        if ($line -cmatch '^## (.+?)\s*$' -and $Matches[1] -cin $sections) { $found.Add($Matches[1]) }
    }
    foreach ($section in $sections) { if ($section -cnotin $found) { "has no ## $section section" } }
    $order = @($found | Select-Object -Unique)
    $expected = @($sections | Where-Object { $_ -cin $order })
    if (($order -join "`n") -cne ($expected -join "`n")) {
        "its sections ## Installation, ## Quick start, ## Usage and ## Project aren't in that order"
    }
}

if ((Get-Answer 'stack') -ne 'dotnet' -or (Get-Answer 'nuget_package') -ne 'true') {
    'Not a .NET library: README.md has no layout to check.'
    exit 0
}

$readme = Join-Path $Root 'README.md'
$header = @(Get-ReadmeHeader)
$prefix = if ($WarnOnly) { if ($env:GITHUB_ACTIONS -eq 'true') { '::warning::' } else { 'Warning: ' } } elseif ($env:GITHUB_ACTIONS -eq 'true') { '::error::' } else { '' }
if (-not (Test-Path -LiteralPath $readme -PathType Leaf)) {
    "${prefix}README.md: is missing"
    exit $(if ($WarnOnly -or $Fix) { 0 } else { 1 })
}
$text = Get-Content -LiteralPath $readme -Raw
if ($null -eq $text) { $text = '' }
$lines = @($text -split '\r?\n')
# A final newline leaves one empty string after the split.
$finalNewline = $text.EndsWith("`n")
if ($finalNewline) { $lines = @($lines | Select-Object -SkipLast 1) }

if ($Fix) {
    $newline = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $markers = Get-MarkerState $lines
    # Markers that aren't a pair leave no block to render again: the file stays as it is, and the gap says so.
    if ($markers.State -ne 'broken') {
        $first = $markers.First
        $last = $markers.Last
        $fixed = if ($markers.State -eq 'pair') {
            @(if ($first -gt 0) { $lines[0..($first - 1)] }) + $header + @(if ($last -lt $lines.Count - 1) { $lines[($last + 1)..($lines.Count - 1)] })
        }
        else { $header + @('') + $lines }
        $out = ($fixed -join $newline) + $(if ($finalNewline -or $markers.State -eq 'none') { $newline } else { '' })
        [IO.File]::WriteAllText($readme, $out, [Text.UTF8Encoding]::new($false))
        $lines = $fixed
    }
}

$gaps = @(Get-ReadmeGap $lines $header)
foreach ($gap in $gaps) { "${prefix}README.md: $gap" }
if (-not $gaps.Count) { 'README.md follows the .NET library layout.' }
exit $(if ($gaps.Count -and -not $WarnOnly -and -not $Fix) { 1 } else { 0 })
