# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Records each packable project's public API in its PublicAPI.Shipped.txt and PublicAPI.Unshipped.txt.

.DESCRIPTION
    From the project template; template updates replace this file. The build fails on a public symbol that neither file
    lists (RS0016) and on a listed symbol that no longer exists (RS0017), so a change to the public API is a reviewed
    line in the pull request. For each packable project in the repository, or the ones -Project names:

    - creates PublicAPI.Shipped.txt and PublicAPI.Unshipped.txt beside the project file when they are missing, each
      starting with "#nullable enable", so a new project starts tracking its API;
    - runs `dotnet format analyzers --diagnostics RS0016` to add the public symbols the files don't list yet to
      PublicAPI.Unshipped.txt, keeping every line the file already held, which dotnet format can drop, as it does for
      the earlier members of a C# 14 extension block;
    - lists the symbols the project's own build says no longer exist (RS0017), which dotnet format doesn't reliably
      remove: delete an unshipped line, or mark a shipped symbol removed with a "*REMOVED*" line in
      PublicAPI.Unshipped.txt. A referenced project's symbol is listed under that project, and when its errors stop
      the build, the script says so: run it again once that project builds;
    - adds the "*REMOVED*" line of each shipped entry that a new entry replaces by gaining or losing an
      ExperimentalAttribute's diagnostic ID, which the analyzer writes before each entry the attribute covers, as
      [<ID>]<entry>.

    With -Release, moves every PublicAPI.Unshipped.txt entry into PublicAPI.Shipped.txt instead, applying its
    "*REMOVED*" lines, so the next release's changes start from an empty PublicAPI.Unshipped.txt. Run it in the change
    that releases a version.

    A project is packable unless its name ends in .Tests or it sets IsPackable to false. A project file Git
    ignores, such as one a script leaves under artifacts, is a build's output and left out, unless -Project names it.
    When Git fails to say which ones it ignores, the script warns with Git's error and takes every project.

    It exits 0 when each project builds with its updated files, and 2 when it printed a symbol to remove or mark
    "*REMOVED*", or a project whose errors stopped a build: the files are updated, and those lines need a hand edit
    before the build passes. It exits 1 when a project's build fails for another reason, naming the project, or when a
    step of its own fails.

.PARAMETER Project
    The project files to update, instead of every packable project in the repository.

.PARAMETER Release
    Move the unshipped entries into PublicAPI.Shipped.txt.

.EXAMPLE
    ./build/Update-PublicApi.ps1

.EXAMPLE
    ./build/Update-PublicApi.ps1 -Release
#>
[CmdletBinding()]
param(
    [string[]]$Project,
    [switch]$Release
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = [Text.UTF8Encoding]::new($false)
$header = '#nullable enable'

function Get-ApiLine([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return @() }
    @([IO.File]::ReadAllLines($Path) | Where-Object { $_.Trim() -and $_.Trim() -ne $header })
}

function Write-ApiFile([string]$Path, [string[]]$Lines) {
    $sorted = @($Lines | Sort-Object -Unique -CaseSensitive)
    [IO.File]::WriteAllText($Path, (@($header) + $sorted -join "`n") + "`n", $utf8)
}

$projects = if ($Project) { @($Project | ForEach-Object { (Resolve-Path -LiteralPath $_).Path }) }
else {
    $found = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.csproj' |
            Where-Object { [IO.Path]::GetRelativePath($root, $_.FullName) -notmatch '(^|[\\/])(bin|obj|node_modules|\.git|\.claude)[\\/]' } |
            ForEach-Object FullName)
    # A project file Git ignores is a build's output. Outside a Git work tree, or without git, none is left out.
    $ignored = @()
    if ($found.Count -and (Get-Command git -ErrorAction SilentlyContinue)) {
        $paths = @($found | ForEach-Object { [IO.Path]::GetRelativePath($root, $_).Replace('\', '/') })
        $output = @(git -C $root -c core.quotePath=false check-ignore -- @paths 2>&1)
        $code = $LASTEXITCODE
        $global:LASTEXITCODE = 0
        if ($code -in 0, 1) { $ignored = @($output | Where-Object { $_ -isnot [Management.Automation.ErrorRecord] }) }
        else {
            # Git exits with 128 outside a work tree and for a repository it can't read: only the second has a .git.
            $folder = $root
            while ($folder -and -not (Test-Path -LiteralPath (Join-Path $folder '.git'))) { $folder = Split-Path -Parent $folder }
            if ($folder) { Write-Warning "Couldn't ask Git which projects it ignores, so none is left out: $(($output | Out-String).Trim())" }
        }
    }
    $found | Where-Object { [IO.Path]::GetRelativePath($root, $_).Replace('\', '/') -notin $ignored }
}
# The packable projects: each project whose name doesn't end in .Tests and whose IsPackable MSBuild doesn't read as
# false. build/Update-Baseline.ps1's and .template/Test-Readme.ps1's Test-Packable read IsPackable through MSBuild too:
# change them together.
$packable = @(foreach ($p in $projects) {
        if ([IO.Path]::GetFileNameWithoutExtension($p).EndsWith('.Tests')) { continue }
        $value = (dotnet msbuild $p -getProperty:IsPackable -nologo 2>$null | Out-String).Trim()
        if ($LASTEXITCODE) { throw "Couldn't read IsPackable from $p." }
        if ($value -ne 'false') { $p }
    })
if (-not $packable) { 'No packable project found.'; exit 0 }
$needsEdit = $false
$failed = $false

foreach ($p in $packable) {
    $dir = Split-Path -Parent $p
    $name = [IO.Path]::GetRelativePath($root, $p).Replace('\', '/')
    $shipped = Join-Path $dir 'PublicAPI.Shipped.txt'
    $unshipped = Join-Path $dir 'PublicAPI.Unshipped.txt'

    if ($Release) {
        $removed = @(Get-ApiLine $unshipped | Where-Object { $_.StartsWith('*REMOVED*') } | ForEach-Object { $_.Substring('*REMOVED*'.Length) })
        $added = @(Get-ApiLine $unshipped | Where-Object { -not $_.StartsWith('*REMOVED*') })
        $kept = @(Get-ApiLine $shipped | Where-Object { $_ -notin $removed })
        Write-ApiFile $shipped ($kept + $added)
        Write-ApiFile $unshipped @()
        "${name}: moved $($added.Count) entries into PublicAPI.Shipped.txt and removed $($removed.Count)."
        continue
    }

    foreach ($file in $shipped, $unshipped) {
        if (-not (Test-Path -LiteralPath $file)) { Write-ApiFile $file @(); "${name}: created $(Split-Path -Leaf $file)." }
    }
    $held = @(Get-ApiLine $unshipped)
    $before = $held.Count
    dotnet format analyzers $p --diagnostics RS0016 2>&1 | Out-Null
    if ($LASTEXITCODE) { throw "dotnet format failed for $name." }
    # dotnet format can rewrite the file without lines it held, as it does for the earlier members of a C# 14
    # extension block, and with CRLF line endings: it only adds entries, so keep every line the file held, with LF.
    Write-ApiFile $unshipped ($held + (Get-ApiLine $unshipped))
    "${name}: added $((Get-ApiLine $unshipped).Count - $before) entries to PublicAPI.Unshipped.txt."
    # An ExperimentalAttribute's diagnostic ID prefixes each entry it covers, [<ID>]<entry>: a new entry that gained the
    # prefix replaces its shipped <entry>, and one that lost it replaces its shipped [<ID>]<entry>, so each gets the
    # *REMOVED* line of the shipped entry it replaces, as the analyzer expects, and leaves no RS0017 for it.
    $shippedLines = @(Get-ApiLine $shipped)
    $now = @(Get-ApiLine $unshipped)
    $replaced = @(foreach ($line in @($now | Where-Object { $held -cnotcontains $_ })) {
            if ($line -cmatch '^\[[^\]]+\](?<entry>.+)\z' -and $shippedLines -ccontains $Matches.entry) { "*REMOVED*$($Matches.entry)" }
            foreach ($entry in $shippedLines) { if ($entry -cmatch '^\[[^\]]+\](?<entry>.+)\z' -and $Matches.entry -ceq $line) { "*REMOVED*$entry" } }
        })
    $replaced = @($replaced | Where-Object { $now -cnotcontains $_ } | Sort-Object -Unique -CaseSensitive)
    if ($replaced.Count) {
        Write-ApiFile $unshipped ($now + $replaced)
        "${name}: marked $($replaced.Count) shipped entries *REMOVED* that an entry with or without an experimental ID prefix replaces."
    }
    # A build also builds the projects this one references; MSBuild ends each error line with the project that
    # reported it, [<path>] or [<path>::TargetFramework=<tfm>], so only this project's own errors name its symbols.
    $errors = @(dotnet build $p --nologo 2>&1 | ForEach-Object { "$_" } |
            Select-String -Pattern '\berror (?<code>[A-Z]+\d+): (?<text>.*) \[(?<project>[^\]]+?)(?:::[^\]]*)?\]\s*$' |
            ForEach-Object { $g = $_.Matches[0].Groups; [pscustomobject]@{ Code = $g['code'].Value; Text = $g['text'].Value; Project = $g['project'].Value } })
    $built = $LASTEXITCODE
    $stale = @(@(foreach ($e in $errors) { if ($e.Code -eq 'RS0017' -and $e.Project -eq $p -and $e.Text -match "^Symbol '([^']+)'") { $Matches[1] } }) | Sort-Object -Unique)
    foreach ($symbol in $stale) { "${name}: listed but no longer public, remove it or mark it *REMOVED*: $symbol" }
    $others = @(@($errors | Where-Object { $_.Project -ne $p } | ForEach-Object { [IO.Path]::GetRelativePath($root, $_.Project).Replace('\', '/') }) | Sort-Object -Unique)
    foreach ($other in $others) { "${name}: the build stopped on errors in $other, which can hide this project's own RS0017 symbols: run this script again once $other builds." }
    if ($stale.Count -or $others.Count) { $needsEdit = $true }
    elseif ($built) { $failed = $true; "${name}: the build fails on errors other than its API files: run dotnet build $name to see them." }
}

# The exit code the help gives: 1 for a build that fails for another reason, 2 for lines that need a hand edit, else 0,
# whatever the last command run here returned.
if ($failed) { exit 1 }
if ($needsEdit) { exit 2 }
exit 0
