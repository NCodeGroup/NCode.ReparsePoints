# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Name each call nested in another call's arguments in C# files, which the C# conventions forbid.

.DESCRIPTION
    From the project template; template updates replace this file. Parses each C# file with the Roslyn C# parser
    PowerShell ships for Add-Type, so it needs no .NET SDK, no build and no package. In the arguments of each call,
    new expression and base or this constructor call, it names each call and each new expression an argument holds,
    also inside an operand, an interpolation hole, a collection or an assertion's argument, and looks no further into
    what it named: a call nested there is named under the call that holds it. A lambda or anonymous method passed as
    an argument is left alone, with every call nested in its body, and so is nameof(...), which the compiler
    evaluates. An anonymous object, new { ... }, is a new expression too. Array creation, such as new byte[length] or
    new[] { 1, 2 }, isn't a call either, but a call in its length or its elements is named.
    Each site prints on one line, as "<path>:<line>:<column>: <the nested expression> in an argument of <the outer
    call>", the path relative to -Root, each run of white space in either expression, such as the line breaks of a
    receiver chain, written as one space.
    Without -Base it reads each *.cs file under each -Path entry, a file or a folder, outside bin and obj folders.
    With -Base it reads only the *.cs files that differ from the merge base of that commit and HEAD, as git diff shows
    them, uncommitted changes and untracked files included, and names only the sites on lines that differ, so a review
    of a change sees that change's sites alone, also once the base branch has moved on.
    Prints "Nested calls: none" and exits 0 when there is no site, also when there is no C# file to read,
    "Nested calls: <n> found" and exits 1 when there is one, and exits 2 with the reason when it can't read what it
    was given, such as a -Path or -Root that doesn't exist, a git command that fails or no C# parser in PowerShell.

.PARAMETER Path
    The files and folders to read. Defaults to -Root. Not used with -Base. Give several as a list, such as -Path
    src,tests, also through pwsh -File, which passes that list as the one string 'src,tests': an entry that holds a
    comma and names no file or folder as given is read as a list of paths separated by commas.

.PARAMETER Base
    The commit or branch the change started from, such as origin/main: only the sites on lines changed since its
    merge base with HEAD are named.

.PARAMETER Root
    The repository root. Defaults to the folder above this script's.

.EXAMPLE
    ./.template/Test-NestedCalls.ps1

.EXAMPLE
    ./.template/Test-NestedCalls.ps1 -Base origin/main

.EXAMPLE
    pwsh -NoProfile -File ./.template/Test-NestedCalls.ps1 -Path src,tests
#>
[CmdletBinding()]
param(
    [string[]]$Path,
    [string]$Base,
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Root -PathType Container)) { "No such folder: $Root"; exit 2 }
$Root = (Resolve-Path -LiteralPath $Root).ProviderPath
$parser = Join-Path $PSHOME 'Microsoft.CodeAnalysis.CSharp.dll'
if (-not (Test-Path -LiteralPath $parser -PathType Leaf)) { "No C# parser: PowerShell has no $parser"; exit 2 }
Add-Type -Path $parser
$syntax = 'Microsoft.CodeAnalysis.CSharp.Syntax'
$invocationType = "$syntax.InvocationExpressionSyntax" -as [type]
$creationType = "$syntax.BaseObjectCreationExpressionSyntax" -as [type]
$anonymousType = "$syntax.AnonymousObjectCreationExpressionSyntax" -as [type]
$functionType = "$syntax.AnonymousFunctionExpressionSyntax" -as [type]
$argumentListType = "$syntax.ArgumentListSyntax" -as [type]
$parenthesesType = "$syntax.ParenthesizedExpressionSyntax" -as [type]
$castType = "$syntax.CastExpressionSyntax" -as [type]

# Whether a node is nameof(...), which the parser reads as a call.
function Test-NameOf($Node) {
    $Node -is $invocationType -and $Node.Expression.ToString() -ceq 'nameof'
}

# The outermost calls and new expressions in an argument's expression, outside lambdas and nameof(...).
function Find-NestedCall($Node) {
    if ($Node -is $functionType -or (Test-NameOf $Node)) { return }
    if ($Node -is $invocationType -or $Node -is $creationType -or $Node -is $anonymousType) { $Node; return }
    foreach ($child in $Node.ChildNodes()) { Find-NestedCall $child }
}

# Whether a node sits in a lambda or anonymous method that is itself an argument of a call, also in parentheses or a
# cast.
function Test-InArgumentFunction($Node) {
    for ($at = $Node.Parent; $null -ne $at; $at = $at.Parent) {
        if ($at -isnot $functionType) { continue }
        $holder = $at.Parent
        while ($holder -is $parenthesesType -or $holder -is $castType) { $holder = $holder.Parent }
        if ($null -ne $holder -and $holder.Parent -is $argumentListType) { return $true }
    }
    $false
}

# The name a site gives the call whose argument list holds it.
function Get-CallName($Call) {
    if ($Call -is $invocationType) { return $Call.Expression.ToString() }
    if ($Call -is $creationType) {
        if ($Call.PSObject.Properties['Type']) { return "new $($Call.Type)" }
        return 'new()'
    }
    if ($Call.PSObject.Properties['ThisOrBaseKeyword']) { return $Call.ThisOrBaseKeyword.ValueText }
    $Call.Type.ToString()
}

# Each file to read, relative to -Root, with the numbers of its changed lines, or $null to name every site in it.
$files = [ordered]@{}
if ($Base) {
    # The tip of a base branch that moved on also differs by what it gained, which isn't this change's.
    $mergeBase = "$(git -C $Root merge-base $Base HEAD)".Trim()
    if ($LASTEXITCODE -or -not $mergeBase) { "git merge-base $Base HEAD failed with exit code $LASTEXITCODE."; exit 2 }
    # Fixed prefixes keep the +++ b/<path> lines read below, whatever diff.noprefix or diff.mnemonicPrefix sets.
    $diff = @(git -C $Root -c core.quotePath=false diff --relative --unified=0 --no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/ --diff-filter=d $mergeBase -- '*.cs')
    if ($LASTEXITCODE) { "git diff $mergeBase failed with exit code $LASTEXITCODE."; exit 2 }
    $current = $null
    foreach ($line in $diff) {
        if ($line -cmatch '^\+\+\+ b/(.+)$') {
            $current = $Matches[1].TrimEnd("`t")
            $files[$current] = [Collections.Generic.HashSet[int]]::new()
        } elseif ($current -and $line -cmatch '^@@ -\S+ \+([0-9]+)(?:,([0-9]+))? @@') {
            $start = [int]$Matches[1]
            $count = if ($Matches[2]) { [int]$Matches[2] } else { 1 }
            for ($n = $start; $n -lt $start + $count; $n++) { [void]$files[$current].Add($n) }
        }
    }
    $untracked = @(git -C $Root -c core.quotePath=false ls-files --others --exclude-standard -- '*.cs')
    if ($LASTEXITCODE) { "git ls-files failed with exit code $LASTEXITCODE."; exit 2 }
    foreach ($file in $untracked) { $files[$file] = $null }
} else {
    # pwsh -File passes -Path src,tests as the one string 'src,tests': an entry that names nothing as given is a list.
    $Path = @(foreach ($entry in $Path) { if ($entry.Contains(',') -and -not (Test-Path -LiteralPath $entry)) { $entry -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ } } else { $entry } })
    if (-not $Path) { $Path = @($Root) }
    foreach ($entry in $Path) {
        if (-not (Test-Path -LiteralPath $entry)) { "No such file or folder: $entry"; exit 2 }
        $found = if (Test-Path -LiteralPath $entry -PathType Leaf) { Get-Item -LiteralPath $entry }
        else { Get-ChildItem -LiteralPath $entry -Recurse -File -Filter '*.cs' | Where-Object { $_.FullName -notmatch '[\\/](bin|obj)[\\/]' } }
        foreach ($item in @($found | Where-Object { $_.Extension -eq '.cs' })) {
            $files[[IO.Path]::GetRelativePath($Root, $item.FullName).Replace('\', '/')] = $null
        }
    }
}

$options = [Microsoft.CodeAnalysis.CSharp.CSharpParseOptions]::new([Microsoft.CodeAnalysis.CSharp.LanguageVersion]::Preview)
$sites = [Collections.Generic.List[string]]::new()
foreach ($file in @($files.Keys)) {
    $text = Get-Content -Raw -LiteralPath (Join-Path $Root $file)
    if ($null -eq $text) { $text = '' }
    $changed = $files[$file]
    $tree = [Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText($text, $options, $file)
    foreach ($list in @($tree.GetRoot().DescendantNodes() | Where-Object { $_ -is $argumentListType })) {
        if ((Test-NameOf $list.Parent) -or (Test-InArgumentFunction $list)) { continue }
        foreach ($argument in $list.Arguments) {
            foreach ($nested in @(Find-NestedCall $argument.Expression)) {
                $span = $nested.GetLocation().GetLineSpan()
                $first = $span.StartLinePosition.Line + 1
                $last = $span.EndLinePosition.Line + 1
                if ($null -ne $changed -and -not @($first..$last | Where-Object { $changed.Contains($_) }).Count) { continue }
                $shown = $nested.ToString() -replace '\s+', ' '
                if ($shown.Length -gt 80) { $shown = $shown.Substring(0, 77) + '...' }
                $column = $span.StartLinePosition.Character + 1
                $outer = (Get-CallName $list.Parent) -replace '\s+', ' '
                $sites.Add("${file}:${first}:${column}: $shown in an argument of $outer")
            }
        }
    }
}

foreach ($site in $sites) { $site }
if ($sites.Count) { "Nested calls: $($sites.Count) found"; exit 1 }
'Nested calls: none'
exit 0
