# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    The Definition of Done: the one gate a change passes before it counts as done, run the same way by people, agents
    and CI.

.DESCRIPTION
    From the project template; template updates replace this file. Runs these stages from the repository root and stops
    at the first that fails, with its name; prints "Definition of Done: PASSED" as its last line, and exits 0, when
    every stage passes. A script that runs it tests the exit code rather than that line, which build output can follow
    in a merged stream.

    1. Tools: dotnet tool restore, when .config/dotnet-tools.json exists.
    2. Format: dotnet csharpier check ., when .config/dotnet-tools.json names CSharpier; fails with the command that
       fixes it.
    3. Decisions: .template/Test-AdrIndex.ps1 checks that docs/decisions/README.md indexes every decision record.
       README, for a library: .template/Test-Readme.ps1 then checks the README's layout; CI checks it only here, through
       this stage.
    4. Markdown: node .template/check-markdown.mjs checks each relative link and heading anchor in the Markdown files
       Git lists, as CI's Markdown checks job does. Node.js comes from PATH, or from .template/Use-Node.ps1 where the
       project has it; without it, or outside a Git working tree, the stage is skipped, saying why.
    5. Build: restore and build the solution at the repository root, in Release, with warnings as errors, the analyzers
       and the banned APIs that build/ProjectTemplate.props sets up, and for a library its public API checked. NuGet
       vulnerability advisories are errors here, as in CI.
    6. Test: every test project, without building again, writing TRX results to artifacts/test-results; -Filter
       narrows the run, and a filter that matches no test fails it. -Serial runs the test projects one after another.
    7. Coverage: with the coverage_gate answer, the Test stage collects coverage, and .template/Test-Coverage.ps1 fails
       below 90% of the statements or 80% of the branches; skipped with -Filter or -SkipCoverage and while no *.Tests
       project exists.
    8. Pack: for a library (the nuget_package answer), every packable project into artifacts/packages, with its symbols.

    -Fast is the local gate: Debug, no pack, no test results, and advisories as warnings; the Format, README and
    Markdown stages run there too. CI runs the full gate.

.PARAMETER Fast
    Build in Debug and skip the pack stage.

.PARAMETER Filter
    A dotnet test filter expression, such as FullyQualifiedName~OrderStore, to run only the tests it matches. A filter
    that matches no test fails the stage instead of passing with nothing run.

.PARAMETER SkipCoverage
    Leave out the Coverage stage and the coverage the Test stage collects for it, such as on a machine whose platform
    lacks what some tests need, so they skip and the statement coverage falls below the minimum.

.PARAMETER Serial
    Run the tests of the solution's projects one after another instead of all at once, for test projects that can't
    share the machine, such as ones whose fixtures each create Docker networks until none is free. Every C#, F# and VB
    project runs, also after one that fails, and the Test stage then fails, naming each project that did.

.EXAMPLE
    ./build/dod.ps1

.EXAMPLE
    ./build/dod.ps1 -Fast -Filter 'FullyQualifiedName~OrderStore'
#>
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', 'Serial', Justification = 'The Test stage, a nested script block, reads it.')]
[CmdletBinding()]
param(
    [switch]$Fast,
    [string]$Filter,
    [switch]$SkipCoverage,
    [switch]$Serial
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $configuration = if ($Fast) { 'Debug' } else { 'Release' }
    $answers = if (Test-Path -LiteralPath .copier-answers.yml) { [IO.File]::ReadAllText((Join-Path $root '.copier-answers.yml')) } else { '' }
    $library = $answers -match '(?m)^nuget_package:\s*true\s*$'
    $coverage = $answers -match '(?m)^coverage_gate:\s*true\s*$' -and -not $Filter -and -not $SkipCoverage

    function Invoke-Stage([string]$Name, [scriptblock]$Command) {
        "== $Name"
        & $Command
        if ($LASTEXITCODE) {
            ''
            "Definition of Done: FAILED at $Name"
            exit 1
        }
    }

    if (Test-Path -LiteralPath .config/dotnet-tools.json) { Invoke-Stage 'Tools' { dotnet tool restore } }
    if ((Test-Path -LiteralPath .config/dotnet-tools.json) -and (Get-Content -Raw -LiteralPath .config/dotnet-tools.json) -match '(?i)"csharpier"') { Invoke-Stage 'Format' { dotnet csharpier check . ; if ($LASTEXITCODE) { 'Run: dotnet csharpier format .' } } }
    Invoke-Stage 'Decisions' { pwsh -NoProfile -File .template/Test-AdrIndex.ps1 }
    # A library's README and package readmes follow the template's layout, which CI checks only here, through this gate.
    if ($library) { Invoke-Stage 'README' { pwsh -NoProfile -File .template/Test-Readme.ps1 } }
    # CI's required Markdown checks job runs the same check (the template's ADR-0064), so a broken relative link or
    # heading anchor fails here first.
    Invoke-Stage 'Markdown' {
        if (-not (Test-Path -LiteralPath .git)) { 'Skipped: this folder is not a Git working tree, so it has no Markdown files Git lists.'; return }
        if (-not (Get-Command node -ErrorAction Ignore) -and (Test-Path -LiteralPath .template/Use-Node.ps1)) {
            try { . ./.template/Use-Node.ps1 } catch { "$_"; $global:LASTEXITCODE = 1; return }
        }
        if (Get-Command node -ErrorAction Ignore) { node .template/check-markdown.mjs }
        else { 'Skipped: Node.js is not on PATH. CI runs node .template/check-markdown.mjs in its Markdown checks job; install Node.js LTS to run it here too.' }
    }
    if (-not (Get-ChildItem -LiteralPath $root -File | Where-Object Extension -In '.sln', '.slnx')) {
        "No solution at the repository root yet, so nothing to build: create it with dotnet new sln when adding the first project."
        ''
        'Definition of Done: PASSED'
        exit 0
    }
    # The full gate fails on a NuGet vulnerability advisory, as CI does (build/ProjectTemplate.props).
    $buildArgs = @('--configuration', $configuration, '--nologo')
    if (-not $Fast) { $buildArgs += '-p:FailOnNuGetAdvisories=true' }
    Invoke-Stage 'Build' { dotnet build @buildArgs }
    $testArgs = @('--configuration', $configuration, '--no-build', '--nologo')
    if ($Filter) { $testArgs += '--filter', $Filter }
    $hasTests = [bool](Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.Tests.csproj' | Where-Object { [IO.Path]::GetRelativePath($root, $_.FullName) -notmatch '(^|[\\/])(bin|obj|artifacts|\.claude)[\\/]' } | Select-Object -First 1)
    $coverage = $coverage -and $hasTests
    if (-not $Fast) { $testArgs += '--logger', 'trx' }
    if ($coverage -or -not $Fast) { $testArgs += '--results-directory', 'artifacts/test-results' }
    if ($coverage) {
        # Microsoft.CodeCoverage, which Microsoft.NET.Test.Sdk brings, writes one Cobertura report per test project; an
        # earlier run's would count again.
        $testArgs += '--collect', 'Code Coverage;Format=cobertura'
        Get-ChildItem -LiteralPath artifacts/test-results -Recurse -File -Filter '*.cobertura.xml' -ErrorAction SilentlyContinue | Remove-Item -Force
    }
    Invoke-Stage 'Test' {
        if ($Serial) {
            # The solution says which projects the Build stage built. dotnet test does nothing for a .NET one without
            # tests, but fails on another kind the solution lists, such as a .shproj, so only C#, F# and VB ones count.
            $listed = @(dotnet sln list 2>&1 | ForEach-Object { "$_".Trim() })
            if ($LASTEXITCODE) { $listed; return }
            $projects = @($listed | Where-Object { $_ -match '\.(cs|fs|vb)proj$' })
            if (-not $projects) { $listed; 'dotnet sln list named no C#, F# or VB project, so -Serial has none to test.'; $global:LASTEXITCODE = 1; return }
            $testOutput = @()
            $failedProjects = @()
            foreach ($project in $projects) {
                dotnet test $project @testArgs 2>&1 | Tee-Object -Variable projectOutput
                if ($LASTEXITCODE) { $failedProjects += $project }
                $testOutput += $projectOutput
            }
            if ($failedProjects) { "$($failedProjects.Count) of $($projects.Count) projects failed: $($failedProjects -join ', ')" }
            $global:LASTEXITCODE = [int]($failedProjects.Count -gt 0)
        }
        else { dotnet test @testArgs 2>&1 | Tee-Object -Variable testOutput }
        # A filter that matches no test exits 0, which would pass the stage before its test exists. Each test project
        # reports its own total, and a filter usually matches tests in only one of them, so count across the run.
        if (-not $LASTEXITCODE -and $Filter -and -not ($testOutput | Select-String -Pattern 'Total:\s*[1-9]' -Quiet)) {
            "The filter '$Filter' matches no test."
            $global:LASTEXITCODE = 1
        }
    }
    if ($coverage) { Invoke-Stage 'Coverage' { pwsh -NoProfile -File .template/Test-Coverage.ps1 -Report artifacts/test-results } }
    if ($library -and -not $Fast) { Invoke-Stage 'Pack' { dotnet pack --configuration $configuration --no-build --nologo --output artifacts/packages } }
    ''
    'Definition of Done: PASSED'
    exit 0
}
finally { Pop-Location }
