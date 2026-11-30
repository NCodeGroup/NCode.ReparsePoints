# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Installs the project's tools and packages in its dev container, as .github/workflows/copilot-setup-steps.yml does
    for the Copilot cloud agent.

.DESCRIPTION
    From the project template; template updates replace this file. .devcontainer/devcontainer.json runs it once, when
    the container is created, from the repository root: in a GitHub Codespace or VS Code's Dev Containers. It runs the
    steps the Copilot setup runs for the stack, in the same order, each run line as that workflow writes it and under
    the same hashFiles() condition, which Test-HashFiles applies here (the template's ADR-0062, in
    docs/decisions/project-template/). The template's tests fail when the two drift apart.
    The workflow's actions have stand-ins: the .NET SDK and runtimes come from build/Install-Dotnet.ps1, into ~/.dotnet,
    which devcontainer.json puts on PATH; Node.js comes from .template/Initialize-Nvs.ps1, which installs the
    .node-version release with nvs and sets up the bash and PowerShell profiles to use it; Bun comes from npm; and
    Python comes with the container's image. A step the project adds to copilot-setup-steps.yml doesn't reach this
    script: add it to devcontainer.json's postCreateCommand, which is the project's.

.EXAMPLE
    pwsh -NoProfile -File .template/Initialize-DevContainer.ps1
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)

# True when a file matches one of the patterns, as GitHub's hashFiles() finds one: a pattern that starts with **/
# matches the rest in any folder but .git and node_modules, and any other pattern matches at the repository root.
function Test-HashFiles([string[]]$Pattern) {
    foreach ($p in $Pattern) {
        $found = if ($p.StartsWith('**/')) {
            Get-ChildItem -Recurse -File -Force -Filter $p.Substring(3) -ErrorAction Ignore | Where-Object { $_.FullName -notmatch '[\\/](\.git|node_modules)[\\/]' }
        }
        else {
            Get-ChildItem -File -Force -Path $p -ErrorAction Ignore
        }
        if ($found) { return $true }
    }
    $false
}

# The SDK global.json selects and the runtime of each older .NET a test project targets.
$dotnetRoot = Join-Path $HOME '.dotnet'
./build/Install-Dotnet.ps1 -InstallDir $dotnetRoot
$env:DOTNET_ROOT = $dotnetRoot
$env:PATH = "$dotnetRoot$([IO.Path]::PathSeparator)$env:PATH"
if (Test-HashFiles '.config/dotnet-tools.json') {
    dotnet tool restore
}
if (Test-HashFiles '*.sln', '*.slnx') {
    dotnet restore
}
