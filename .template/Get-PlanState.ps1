# Copyright (c) 2026 Marcin Polewski
# SPDX-License-Identifier: MIT

<#
.SYNOPSIS
    Print where the plan in a folder stands, and the workflow command to run next.

.DESCRIPTION
    Reads the Git repository that contains the folder and prints one "key: value" line per fact, in a fixed order:
    folder, worktree, branch, push-branch, pr-branch, default, host, plan, issue, refs, target, feedback, release,
    steps, reviewed, landing, in-pre-release, protected, protected-paths, ahead, behind, landed, pr, pr-branch-state,
    merge, tag, renumber, earlier-request, releasing, conflicts, decision-renumber, rerender, changelog-format,
    changelog-version, changelog-backfill, changelog-duplicates, changelog-entries, version-file, unshipped-api,
    published, issue-state, issue-states, unfiled, dirty, plans, analyses and next. A fact that does not apply prints
    "-". With an origin remote, the script fetches it, ignoring a failure, unless -NoFetch is given. The calls that wait
    on the network start together, each in a runspace of its own: the fetch, git ls-remote for origin's tags, and,
    through gh's REST API (gh api, which works where GitHub's GraphQL API is refused, as in a Claude Code cloud
    session), the pull request list, the branch protection, each issue's state, the pull requests merged into the
    default branch most recently and the release. The release check starts with them only when the clone already has the
    Release: tag, and otherwise once the fetch shows origin has it. The script waits for the fetch before it reads
    origin's refs, and for each other call where it uses the answer. landed is yes when HEAD is on the default branch,
    or when any of the branch's merged pull requests has its merge commit there and its head holds HEAD, or has HEAD's
    tree while HEAD changes a file since it left the default branch and doesn't hold that merge commit, or holds the
    patch of each of HEAD's own commits under another id, so a new plan's empty commits on top of an earlier request's
    merge don't count. Before that check, a merged request's head that the clone lacks, such as the merge of the default
    branch that GitHub's Update branch makes, is fetched from refs/pull/<number>/head, which GitHub keeps after it
    deletes the branch, in one git fetch for every such head, or one fetch per head when that fails, unless -NoFetch is
    given; a head still missing doesn't hold HEAD. pr names that request, or else the newest one that is the plan's own.
    A merged one whose merge commit HEAD holds isn't: it merged before this work left the default branch, or before a
    direct push landed it, such as an earlier plan's from a branch of the same name. Nor is a merged one whose head,
    when this clone has it, neither holds HEAD nor is in HEAD's history. merge is the commit that request merged as,
    when it merged. When origin has a version tag on that commit other than the plan's Release: version and landed is
    yes, as when the release raised the version past one another plan took first (the template's ADR-0081), release is
    the highest such tag, and tag is present. issue is the plan's Issue: line, which names one issue or up to three
    separated by spaces; issue-states gives each one's state as <reference>=<state>, and issue-state is OPEN while any
    of them is open, CLOSED when all are closed, and unknown otherwise. An issue on the Issue: line that a line of the
    plan's ## Out of scope section names, bare, with its repository or by its address, is one the plan leaves out or
    plans only in part, so its work isn't done: issue-states gives it as <reference>=LEFT-OUT, its state isn't read, and
    it counts for neither issue-state, which is - when the plan leaves out every issue, nor next. refs is the plan's
    Refs: line, the issues it relates to without resolving them; the script reads no state for them. feedback is the
    number on the plan's Pull request: line above its first ## heading, written #<number>, in ASCII digits: the pull
    request whose feedback an /address-feedback run's plan answers, or -. For such a plan, pr names that pull request
    and its state, read by its number (gh api "repos/{owner}/{repo}/pulls/<number>") in place of the branch's own, and
    conflicts is -. Its next names the stage to run, then address-feedback <number> once its steps are done and
    reviewed, which pushes the fixes to that pull request's branch and replies, never ship-plan, wait or finish-plan;
    once that pull request is merged or closed, next is none pull request #<number> is merged (or closed):
    address-feedback <number> discards this run.
    target is the owner/repo on the plan's Target: line above its first ## heading, which makes it an outside plan:
    its steps commit in the target's clone, the folder named after that repository beside the main checkout (the
    template's ADR-0920). It is invalid when it isn't a plain owner/repo, as planning reads one, and - without the line.
    An outside plan's work lands through a pull request into the target, so landed is also yes when its steps are all
    done, its review is current and every commit after the default branch is an empty Plan: or Re-plan step commit,
    one with one parent whose tree is its own; an open step, a stale review or any other commit leaves it no. pr then
    names the newest pull request from the plan's branch into the target, as <owner/repo>#<number> <state>, from the
    target's own branch when gh api "repos/<owner/repo>" says this session can push there, and else from the fork of
    the login gh api user names (gh api "repos/<owner/repo>/pulls?head=<owner>%3A<branch>&state=all"); it is unknown
    when one of those reads fails. Its next is ship-plan until that pull request has merged or closed, and
    finish-plan once it has, unless it merged while an issue of this repository, one written #<number> on the
    Issue: line, is open or a follow-up is unfiled; a branch with any other commit names a none that says so.
    reviewed is current while the first commit on the plan's Reviewed: line has the tree of HEAD and, for an outside
    plan, the second commit on that line, the clone's, has the tree of the clone's HEAD; stale otherwise, as when a
    commit can't be read, the target is invalid or its clone is missing, an outside plan's line names one commit or
    another plan's names two; and - without the line.
    push-branch is the clone's plan.pushBranch Git setting, the branch a session with a designated push branch, such as
    a Claude Code cloud session's claude/<words>-<id> branch, pushes each plan to, or -; it is invalid when it isn't a
    valid branch name or names the default branch. pr-branch is the branch on origin the plan's pull request comes from:
    the branch's upstream on origin, read from its branch.<name>.remote and branch.<name>.merge settings, which outlast
    the branch on origin, unless it is the default branch; else the push branch; else the branch itself; - on the
    default branch or a detached HEAD. The pull request list is read for pr-branch. When pr-branch isn't the branch
    itself, a request counts for pr only when it holds this plan's commits: its head commit is in this clone, isn't on
    the default branch, and is in HEAD's history or holds HEAD; the requests other plans opened from the same branch are
    left out. A request closed without merging counts only when it holds this plan's commits too, so one an earlier plan
    left on a branch of the same name is left out.
    pr-branch-state says whether origin's copy of pr-branch can take this plan: new when origin has no such branch; ours
    when its tip holds this plan's commits, as above; landed when its tip is on the default branch; else unknown when
    GitHub's pull requests can't be read; else busy <number> when a request from it is open; else landed when its tip is
    the head of a merged request; else other. It is - on the default branch, for a feedback plan or once the plan has
    landed.
    landing gives each key of AGENTS.md's Landing section that the workflow reads as key=value, with its default when
    the section leaves it out; a value may be written in backticks, and a value with a space is printed in double
    quotes.
    The Landing section's pre-release is tracked, the default, or untracked; any other value prints as invalid.
    in-pre-release is yes while it is untracked, no tag merged into HEAD is a stable version (shaped like v1.2.3 or
    1.2.3, with a major version of 1 or more) and the plan's Release: version, when it has one, isn't stable; else no.
    gate is the command /ship-plan runs before it pushes, or none.
    prelude is the PowerShell command that sets up the shell, such as putting a tool on PATH, before the gate and each
    Done-when command, or none. It is invalid unless it is one command on one line, with no ;, |, &, &&, || or #
    comment: a script in the repository, written as ./<path>.ps1, that exists, or another command with its arguments.
    pr-format is <file>#<heading>, the section that sets a pull request's title and description, or none.
    review-bots names the review bots whose findings /run-issues and /address-feedback may act on, by login without
    the [bot] suffix GitHub's REST API adds, joined by commas: ncode-review by default, or none.
    max-review-rounds is the number of rounds of pull request feedback after which /run-issues and /run-feedback ask
    the review bot for no further review, while still fixing and answering its findings, 3 by default; a value that
    isn't a whole number from 1 to 999 reads as 3.
    board is the GitHub Project whose Status the commands move a story on, written <owner>/<number>, such as
    NCodeGroup/7, or none, the default; any other value prints as invalid.
    planning is the organization's private planning repository, written <owner/repo>, such as NCodeGroup/planning, whose
    epics /decompose-issue splits into stories filed here, or none, the default; a value that isn't an owner/repo, an
    owner of ASCII letters, digits and - that doesn't start with -, of at most 39 characters, a /, and a repository of
    ASCII letters, digits, ., _ and - that doesn't start with - and is neither . nor .., prints as invalid.
    template-feedback is the repository where every command files the problems its run met with a command, script or
    file the template ships, written <owner/repo>, NCodeGroup/project-template by default, or none; a value that isn't
    a plain owner/repo, as planning reads one, prints as invalid (the template's ADR-0092).
    merge is person, the default, or auto, as the Landing section says; any other value prints as invalid. Under auto on
    GitHub, it reads the repository's rulesets, and is unenforceable when GitHub refuses them with HTTP 403 and a
    message that asks to upgrade, as for a private repository on GitHub Free, whose gate can't be enforced (the
    template's ADR-0064).
    renumber is the version the plan moves to when another plan has landed its Release: version, or a later one, first:
    the newest version tag on origin (the clone's tags when origin's can't be read) or newest release heading of the
    changelog, ## [<version>] - <date> or ## <version>, on origin's default branch, raised as the plan's version was
    raised (patch, else minor, else major). It is - when that version is older, release is none, or the plan has landed,
    and when earlier-request names a request, since that release is the plan's own, or is unknown, since it may be.
    It is invalid when the plan's Release: line names no version shaped like v1.2.3 or 1.2.3, such as v0.3.0-alpha,
    since a release's version carries no prerelease label (the template's ADR-0075).
    earlier-request is <number> <version> while HEAD holds work the plan's own pull request merged without: the number
    of that merged request and the next free version, one patch above the newest of the version tags, the releasing
    version and the plan's own Release: version. The request is a merged one from pr-branch into the default branch
    whose Release: line names the plan's Release: version, and whose head is on HEAD's own line of commits or whose body
    closes an issue of the plan's Issue: line. It is unknown when pr is, since the requests couldn't be read, and
    /ship-plan then stops. It is - otherwise, and is - again once /ship-plan has moved or removed the plan's Release:
    line. When only HEAD's own line of commits can tell and git rev-list can't read it, the script stops with an error,
    since - would take the plan's own release for another plan's.
    releasing is the version origin's default branch is releasing while origin has no tag for it yet, such as while
    its release workflow still runs: the newest of the versions its default branch names for a release, which are
    its changelog's newest release heading and, on GitHub when release is tag or tag+release, each version a
    Release: line names in a pull request merged into it, among the 20 closed ones into it that GitHub updated last
    (gh api "repos/{owner}/{repo}/pulls?state=closed&base=<default>&sort=updated&direction=desc&per_page=20"), read
    as .template/Publish-Release.ps1 reads that line, when that is newer than every version tag on origin (the
    clone's tags when the script didn't read origin's), with a v unless those tags have none; unknown when gh api
    fails to read that list or answers with text that isn't JSON, when a merged pull request in that list whose Release:
    line it read names no merge commit of 40 lowercase hex digits, or when Git can't read whether a later commit on
    origin's default branch reverted such a merge; - otherwise. A pull request whose merge commit such a commit
    reverted, one whose message says This reverts commit <merge commit>, as git revert and GitHub's Revert button write
    it, names no version, as .template/Publish-Release.ps1 skips its release. Its version.json doesn't count: a plan
    that holds a breaking change for a later major release sets it to that major's first version while nothing is
    releasing. A project that keeps its entries in changelog.d/ names that version only on the pull request. A planner
    raises a new plan's version from it, and renumber counts it with origin's tags, or, where it is unknown, the newest
    version the script could read.
    next is none, saying to write that line, when PLAN.md is there but has no "# Plan: <title>" line; plan is then -.
    next is ship-plan when the plan's pull request merged into the default branch without HEAD, so /ship-plan lands the
    commits after it through a second pull request.
    next is ship-plan rather than wait while a pull request is open and renumber isn't -, so /ship-plan renumbers the
    plan.
    next is ship-plan rather than wait while the head of an open pull request lacks commits HEAD holds, such as a step
    reviewed after the last push, so /ship-plan pushes them, and none, saying so, when Git can't tell, such as when the
    clone lacks that head.
    next is review-plan-diff while reviewed isn't current, unless the plan has landed and isn't an /address-feedback
    run's: a review can't change work already on the default branch, such as a plan whose pull request merged after
    a merge-only push to its branch.
    tag is present when origin has the plan's Release: version tag, local when only this clone has it, such as one a
    failed push left, absent when neither has it, and unknown when git ls-remote can't read origin's tags. Once the
    plan's pull request merged, it is taken when origin's tag names a commit that neither is the merge commit nor
    holds it or HEAD, as when another plan's merge landed the same version first, so this merge's release was never
    tagged: next is then none, saying so; it is unknown when Git can't tell whether that commit holds them. A merge that
    has no version tag of its own but that the commit of a version tag on origin holds is released by the lowest such
    version (the template's ADR-0963): release names it, tag is present and published says whether its GitHub release is
    there; it is unknown when no tag Git could read holds the merge and Git couldn't read them all, as in a shallow
    clone. Where changelog-entries is files, each merge is tagged on its own commit, so when no version tag holds the
    merge, whatever commit origin's tag names, tag is absent and next is ship-plan, which publishes it. While the pull
    requests can't be read, a tag whose commit doesn't hold HEAD is unknown. Without an
    origin remote, it reads the clone's tags: present or absent. It is - for a plan without a Release: line, which a
    plan that changes nothing a release ships doesn't have; next then sends it to finish-plan once it has landed,
    without a tag.
    conflicts names the files that conflict when origin's default branch merges into HEAD, joined by ", ", from git
    merge-tree --write-tree, which changes neither the index nor the working tree; none when the merge is clean, unknown
    when Git can't say, such as Git older than 2.38, and - on the default branch or once the plan has landed. next is
    ship-plan rather than wait while a pull request is open and conflicts names files, so /ship-plan adds a step that
    merges the default branch in.
    decision-renumber names each decision record the branch adds since it left origin's default branch, a file whose
    name starts with four digits and a - in a docs/decisions folder or one below it, whose number a record on origin's
    default branch in the same folder already has, as <path>=<number> joined by ", ", where <number> is the lowest one
    above the record's that neither origin's default branch nor HEAD uses in that folder; none when there is none,
    unknown when Git can't say, and - where conflicts is -. A record the branch has deleted since it left the default
    branch doesn't count, so a record the plan renames keeps its number (the template's ADR-0949). next is ship-plan
    rather than wait while a pull request is open and decision-renumber names records, so /ship-plan adds a step that
    renumbers each (the template's ADR-0081).
    rerender is the template version origin's default branch's .copier-answers.yml names when it moved since the
    branch left the default branch while the branch changed another line of that file but not its _commit, as a plan
    that turns an answer on does: the files those answers render must then come from that version. It is none when
    either didn't happen, unknown when Git can't say or the version isn't one a command can take, and - where
    conflicts is -. next is ship-plan rather than wait while a pull request is open and rerender names a version, so
    /ship-plan merges the default branch in and renders the plan's answers again at it.
    protected-paths names the protected paths the branch changes since it left origin's default branch, as the
    Protected paths changed: list /ship-plan writes names them: each path edited by hand first, then each copy the
    repository's own generator writes, with " (regenerated)" after it, joined by ", "; none when it changes none,
    unknown when Git can't say, and - where conflicts is -. A protected path is a file in a folder named .github,
    .gitlab, .template, .claude, .githooks, .husky, .vscode or build, a file the workflow's protected-path rule names,
    such as AGENTS.md or package.json, or a .props, .targets or .csproj file, matched ignoring case. A copy is a file
    workflow/Install-HybridWorkflow.ps1 writes, under .claude/commands, .claude/command-parts, .claude/agents,
    .github/agents, .github/prompts or .github/skills, or as .github/copilot/settings.json, .template/Get-PlanState.ps1,
    .template/check-default-branch.mjs or .template/watch-pull-requests.mjs, at the root or under template/, in a
    repository that holds that installer and workflow/templates, as the project template does (the template's ADR-0096).
    changelog-format is keep-a-changelog when the changelog has a ## [Unreleased] or ## [<version>] heading, other when
    it has neither, and missing without the file; changelog-version is its newest release, with a leading v when the
    plan's Release: version has one, or -. changelog-backfill names the version tags merged into HEAD, shaped like
    v1.2.3 or 1.2.3, that have no release heading in the changelog, as <oldest>..<newest>, the tag alone when there is
    one, or - when there is none. A tag below 1.0.0 doesn't count with pre-release untracked, nor once the changelog's
    release headings name a stable version and none below it, as after the plan that ended the pre-release moved its
    catalog into that section, so switching pre-release to tracked then asks for no backfill. changelog-duplicates
    names each Keep a Changelog heading (### Added, Changed, Deprecated, Removed, Fixed or Security) that a section of
    the changelog has more than once, as <section> <heading> joined by ", ", such as [Unreleased] Changed, or - when
    every section has at most one of each; two pull requests that each add the same heading to a section leave it twice
    once both merge. changelog-entries is files when changelog.d/README.md exists and the changelog's format isn't
    other, so a plan writes its changelog entries to a file of its own in changelog.d/, and changelog otherwise, so a
    plan writes them to the changelog; changelog-backfill leaves out a tag whose tree has changelog.d/README.md, as its
    release kept its entries in files (ADR-0081).
    version-file is match when the root version.json's version is the plan's Release: version without its v, mismatch
    <version> when it holds another (mismatch unreadable when it can't be read), and - without the file or a Release:
    line.
    unshipped-api counts the entries the repository's PublicAPI.Unshipped.txt files hold, tracked or untracked but not
    ignored: each line that isn't blank or #nullable enable, as build/Update-PublicApi.ps1 counts them. It is - without
    build/Update-PublicApi.ps1 or a Release: version of 1.0.0 or later, shaped like v1.2.3 or 1.2.3, and unknown when
    Git can't list the files or one can't be read. The change that releases 1.0.0 or a later version runs
    build/Update-PublicApi.ps1 -Release, which leaves each file holding only #nullable enable, so /ship-plan stops
    before it lands a plan whose count isn't 0. Before 1.0, a library's rules let the whole public API stay in
    PublicAPI.Unshipped.txt, and the plan that releases 1.0.0 moves it.
    unfiled counts the follow-ups of PLAN.md's ## Follow-ups section, up to the next ## heading: each line that starts
    with "- " or "* ", read with the indented lines that follow it, whose last line doesn't end with a mark /ship-plan
    appends: an em dash, then "filed as #<number>" or "already tracked as #<number>", either with <owner/repo> before
    the #, or "dropped". A filed or tracked mark also counts after an en dash, one or two hyphens or an opening
    parenthesis, with the issue as a Markdown link or its address, and any mark with a period after it. A line that
    says only None or Nothing doesn't count. It is 0 without the section and - without a plan. next is ship-plan rather
    than finish-plan for a landed plan while unfiled is above 0 and the Landing section's follow-ups isn't none, so
    /ship-plan files them.
    dirty is yes when git status lists a change, apart from an untracked file that PLAN.md's first line starting with
    - Planner files:, above its ## Steps heading, names in backticks, which the planner wrote for a step to commit;
    else no. next is none while dirty is yes.
    analyses names the other worktrees under .claude/worktrees/ that hold no PLAN.md but an ANALYSIS.md, or whose newest
    commit's subject starts with "Record decision: ", as <name>=<title> sorted by name and joined by "; ", or -. The
    title is ANALYSIS.md's first # heading without an "Analysis:" prefix, else the subject after "Record decision: ".
    Without a plan, next is finish-plan only on a branch that landed and moved since it was created, by its reflog,
    or, where Git keeps no reflog for it, whose pull request merged, so a new plan worktree that waits for its plan
    isn't finished; otherwise next names the open plans and analyses.
    protected is hook when protect is hook and Git runs .githooks/pre-push, host when GitHub requires pull
    requests into the default branch, no when it does not, unknown when the host or its CLI cannot say, and - without
    a default branch; when protect is hook and Git doesn't run .githooks/pre-push, it is host when GitHub requires
    pull requests into the default branch and hook-off otherwise, a missing default branch included.

.PARAMETER Path
    A folder inside the repository. Defaults to the current folder.

.PARAMETER NoFetch
    Skip the fetch of origin and of a merged pull request's head the clone lacks, and read ahead, behind and landed
    from the remote refs and commits the last fetch left. Every worktree of a repository shares those refs, so a second
    call for another worktree needs no fetch of its own.

.PARAMETER ProtectedPathsList
    Print only the Markdown list /ship-plan writes under the Protected paths changed: line of a pull request's
    description, from the protected-paths value: one "- " bullet per path, the path in backticks and " (regenerated)"
    after each regenerated copy, or the one bullet "- none". Prints nothing and exits 1 when that value is unknown.

.EXAMPLE
    .\Get-PlanState.ps1

.EXAMPLE
    .\Get-PlanState.ps1 -Path .claude/worktrees/csv-export -NoFetch
#>
[CmdletBinding()]
param([string]$Path = '.', [switch]$NoFetch, [switch]$ProtectedPathsList)
$ErrorActionPreference = 'Stop'

function Read-Lines([string]$File) {
    ([IO.File]::ReadAllText($File) -split "`r?`n")
}

function Get-LandingValue([string]$Text, [switch]$Spaced) {
    $value = $Text.Trim()
    if ($value -match '^`(.+)`$' -or $value -match '^"(.+)"$') { $value = $Matches[1].Trim() }
    if (-not $Spaced) { $value = ($value -split '\s+')[0] }
    $value
}

# Whether a Landing section's prelude is one command the workflow can dot-source: a script in the repository, as
# ./<path>.ps1, that exists, or another command with its arguments, and nothing that chains or pipes commands.
# Invoke-PlanSteps.ps1 loads this function from this file to check a plan's - Prelude: line by the same rule.
function Test-Prelude([string]$Command, [string]$Root) {
    $tokens = $null; $errors = $null
    $ast = [Management.Automation.Language.Parser]::ParseInput($Command, [ref]$tokens, [ref]$errors)
    # A comment would hide the rest of the one-line command the workflow wraps the prelude in.
    if ($errors.Count -or ($tokens | Where-Object Kind -EQ 'Comment') -or $ast.ParamBlock -or $ast.BeginBlock -or $ast.ProcessBlock -or $ast.DynamicParamBlock -or -not $ast.EndBlock -or $ast.EndBlock.Traps) { return $false }
    $statements = @($ast.EndBlock.Statements)
    if ($statements.Count -ne 1 -or $statements[0] -isnot [Management.Automation.Language.PipelineAst] -or $statements[0].Background) { return $false }
    $elements = @($statements[0].PipelineElements)
    if ($elements.Count -ne 1 -or $elements[0] -isnot [Management.Automation.Language.CommandAst] -or $elements[0].InvocationOperator -ne 'Unknown') { return $false }
    $name = $elements[0].GetCommandName()
    if (-not $name) { return $false }
    if ($name -notmatch '\.ps1$') { return $true }
    if ($name -notmatch '^\.[\\/]' -or ($name -split '[\\/]') -contains '..') { return $false }
    Test-Path -LiteralPath (Join-Path $Root ($name.Substring(2) -replace '\\', '/')) -PathType Leaf
}

function ConvertTo-PlanVersion([string]$Text) {
    if ($Text -match '^v?([0-9]+)\.([0-9]+)\.([0-9]+)\z') { return [version]::new([int]$Matches[1], [int]$Matches[2], [int]$Matches[3]) }
    $null
}

# The version of the first release heading in a changelog, as ## [1.2.3] - 2026-01-31 or ## 1.2.3, or $null.
function Get-ChangelogVersion([string[]]$Lines) {
    foreach ($line in $Lines) {
        if ("$line" -match '^## \[?(v?[0-9]+\.[0-9]+\.[0-9]+)\]?(?: - [0-9]{4}-[0-9]{2}-[0-9]{2})?(?: \[YANKED\])?\s*\z') { return ConvertTo-PlanVersion $Matches[1] }
    }
    $null
}

# keep-a-changelog when a changelog has a ## [Unreleased] or ## [<version>] heading, else other.
function Get-ChangelogFormat([string[]]$Lines) {
    foreach ($line in $Lines) {
        if ("$line" -match '^## \[(Unreleased|v?[0-9]+\.[0-9]+\.[0-9]+)\]') { return 'keep-a-changelog' }
    }
    'other'
}

# The tags in -Tags, each a Tag and its Version, that have no release heading in a changelog: <oldest>..<newest>, the
# tag alone, or -. With -Untracked, a tag below 1.0.0 needs no section, nor once the changelog's release headings name a
# stable version and none below it, as after the plan that ended the pre-release moved its catalog into that section.
function Get-ChangelogBackfill([string[]]$Lines, [object[]]$Tags, [switch]$Untracked) {
    $listed = @(foreach ($line in $Lines) { if ("$line" -match '^## \[?(v?[0-9]+\.[0-9]+\.[0-9]+)\]?(?: - [0-9]{4}-[0-9]{2}-[0-9]{2})?(?: \[YANKED\])?\s*\z') { ConvertTo-PlanVersion $Matches[1] } })
    $stableFirst = @($listed | Where-Object { $_.Major -ge 1 }).Count -and -not @($listed | Where-Object { $_.Major -lt 1 }).Count
    $missing = @($Tags | Where-Object { $_.Version -notin $listed -and -not (($Untracked -or $stableFirst) -and $_.Version.Major -lt 1) } | Sort-Object Version)
    $missing = @($missing | Where-Object { & git cat-file -e "$($_.Tag):changelog.d/README.md" 2>$null; $LASTEXITCODE -ne 0 })
    if ($missing.Count -eq 0) { '-' } elseif ($missing.Count -eq 1) { $missing[0].Tag } else { "$($missing[0].Tag)..$($missing[-1].Tag)" }
}

# The Keep a Changelog headings that a changelog section has more than once, as "<section> <heading>" joined by ", ",
# or -.
function Get-ChangelogDuplicate([string[]]$Lines) {
    $found = [Collections.Generic.List[string]]::new()
    $section = $null; $seen = @{}; $fence = $null
    foreach ($line in $Lines) {
        # As in Markdown, a fence closes only on a bare run of its own character at least as long as the one that opened
        # it, and a fence that never closes runs to the end of the file.
        if ($null -ne $fence) {
            if ("$line" -match '^\s*(`{3,}|~{3,})\s*$' -and $Matches[1][0] -eq $fence[0] -and $Matches[1].Length -ge $fence.Length) { $fence = $null }
            continue
        }
        if ("$line" -match '^\s*(`{3,}|~{3,})') { $fence = $Matches[1]; continue }
        if ("$line" -match '^## +(\[[^\]]+\]|\S+)') { $section = $Matches[1]; $seen = @{}; continue }
        if ($null -ne $section -and "$line" -cmatch '^### +(Added|Changed|Deprecated|Removed|Fixed|Security)\s*$') {
            $heading = $Matches[1]
            $seen[$heading] = 1 + [int]$seen[$heading]
            if ($seen[$heading] -eq 2) { $found.Add("$section $heading") }
        }
    }
    if ($found.Count) { $found -join ', ' } else { '-' }
}

# version.json's version against the plan's Release: version: match, mismatch <version>, or - without the file or the
# line.
function Get-VersionFileState([string]$Path, [string]$Release) {
    if ($Release -eq '-' -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '-' }
    $held = try { "$((Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json).version)" } catch { '' }
    if ($held -eq ($Release -replace '^v')) { 'match' } elseif ($held) { "mismatch $held" } else { 'mismatch unreadable' }
}

# The version origin's default branch is releasing while origin has no tag for it yet: the newest of its changelog's
# newest release heading and each version in $Planned, the Release: lines of the pull requests merged into it, when
# that is newer than every version tag in $Tags, or $null. Its version.json doesn't count: a plan that holds a
# breaking change for a later major release sets it to that major's first version while nothing is releasing.
function Get-ReleasingVersion([string]$Default, [string]$Changelog, [string[]]$Tags, [string[]]$Planned = @()) {
    $named = @()
    foreach ($text in $Planned) { $v = ConvertTo-PlanVersion "$text"; if ($null -ne $v) { $named += $v } }
    $lines = @(& git show "origin/${Default}:$Changelog" 2>$null)
    if ($LASTEXITCODE -eq 0) { $v = Get-ChangelogVersion $lines; if ($null -ne $v) { $named += $v } }
    if ($named.Count -eq 0) { return $null }
    $newest = $named | Sort-Object | Select-Object -Last 1
    foreach ($tag in $Tags) { $tv = ConvertTo-PlanVersion "$tag"; if ($null -ne $tv -and $tv -ge $newest) { return $null } }
    $newest
}

# The version a pull request's body names on its Release: line, or nothing.
function Get-RequestRelease([string]$Body) {
    if ($Body -match '(?m)^Release:[ \t]*(?<version>v?[0-9]+\.[0-9]+\.[0-9]+)[ \t]*\r?$') { $Matches.version }
}

# The plan's own request, of $Requests, the ones from its branch on origin, that merged into $Default with the plan's
# Release: version: its head is on HEAD's own line of commits, or its body closes an issue of $Refs, the plan's Issue:
# line, as on a branch started again from the default branch. Another plan's, from a branch of the same name, is
# neither. Throws when Git can't read HEAD's own line of commits and nothing else ties a request to the plan.
function Get-EarlierRequest([object[]]$Requests, [string]$Release, [string[]]$Refs, [string]$Default) {
    $version = ConvertTo-PlanVersion $Release
    if ($null -eq $version) { return }
    foreach ($request in $Requests) {
        if ($request.State -ne 'MERGED' -or $request.Base -cne $Default) { continue }
        $named = ConvertTo-PlanVersion "$(Get-RequestRelease $request.Body)"
        if ($null -eq $named -or $named -ne $version) { continue }
        $closes = @($Refs | Where-Object { $request.Body -cmatch "(?m)^Closes $([regex]::Escape($_))[ \t]*\r?$" })
        if ($closes.Count) { return $request }
        $line = @(& git rev-list --first-parent HEAD 2>&1 | ForEach-Object { "$_" })
        if ($LASTEXITCODE) { throw "Can't read HEAD's own commits: git rev-list --first-parent HEAD exited $LASTEXITCODE ($(@($line -notmatch '^[0-9a-f]+\z') -join ' ')), so whether pull request #$($request.Number) is this plan's can't be told." }
        if ($request.Head -cin $line) { return $request }
    }
}

# The versions the Release: lines name in the pull requests of $Json, a pull request list gh api read, that merged into
# $Default, read as .template/Publish-Release.ps1's Get-PlannedRelease reads the line: a line with a prerelease label
# names none, since a release's version carries none (the template's ADR-0075). Throws when $Json isn't JSON.
function Get-PlannedVersion([string]$Json, [string]$Default) {
    $items = @($Json | ConvertFrom-Json -ErrorAction Stop)
    @(foreach ($item in $items) {
            if (-not $item.merged_at -or "$($item.base.ref)" -cne $Default) { continue }
            $version = Get-RequestRelease "$($item.body)"
            if (-not $version) { continue }
            # A merge that a later commit on the default branch reverted releases nothing, as
            # .template/Publish-Release.ps1 skips it: a commit whose message says This reverts commit <merge>.
            # GitHub names a merged pull request's merge commit in 40 lowercase hex digits, the form that message
            # holds, so without them whether a commit reverted it can't be told either.
            $merge = "$($item.merge_commit_sha)"
            if ($merge -cnotmatch '^[0-9a-f]{40}\z') { throw "Can't read the merge commit of pull request #$($item.number), '$merge', so whether a commit reverted it can't be told." }
            $reverts = @(& git rev-list --first-parent --fixed-strings --grep "This reverts commit $merge" "$merge..origin/$Default" 2>$null)
            if ($LASTEXITCODE) { throw "Can't read the history of origin/$Default after $merge, so whether a commit reverted it can't be told." }
            if ($reverts.Count) { continue }
            $version
        })
}

# The entries the repository's PublicAPI.Unshipped.txt files hold, tracked or untracked but not ignored: each line
# that isn't blank or #nullable enable, as build/Update-PublicApi.ps1 counts them. - without that script or a Release:
# version of 1.0.0 or later, since before 1.0 a library's rules let the whole surface stay in PublicAPI.Unshipped.txt,
# and unknown when Git can't list the files or one can't be read.
function Get-UnshippedApi([string]$Folder, [string]$Release) {
    $version = ConvertTo-PlanVersion $Release
    if ($null -eq $version -or $version.Major -lt 1 -or -not (Test-Path -LiteralPath (Join-Path $Folder 'build/Update-PublicApi.ps1') -PathType Leaf)) { return '-' }
    $files = @(& git -C $Folder -c core.quotePath=false ls-files --cached --others --exclude-standard 2>$null)
    if ($LASTEXITCODE) { return 'unknown' }
    $count = 0
    foreach ($file in @($files | Where-Object { "$_" -cmatch '(?:^|/)PublicAPI\.Unshipped\.txt\z' } | Select-Object -Unique)) {
        $path = Join-Path $Folder $file
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { continue }
        try { $lines = Read-Lines $path } catch { return 'unknown' }
        $count += @($lines | Where-Object { "$_".Trim() -and "$_".Trim() -ne '#nullable enable' }).Count
    }
    "$count"
}

# The number of follow-ups in a plan's ## Follow-ups section that /ship-plan has not filed, tracked or dropped. A
# follow-up is a line that starts with "- " or "* " and the indented lines that follow it, so its mark is read at the
# end of its last line, where /ship-plan appends it.
function Get-UnfiledFollowUps([string[]]$Lines) {
    $count = 0; $inSection = $false; $last = $null
    # A run also writes the mark by hand: after another dash or in parentheses, the issue as a link or its address, and
    # with a period after it. A dropped mark needs the em dash, since a follow-up's own text can end with that word.
    # Its words count only in lower case, as /ship-plan writes them, and its number only in the digits 0 to 9.
    $issue = '(?:\S*#[0-9]+|\[\S*#[0-9]+\]\(\S+\)|https://\S+/issues/[0-9]+)'
    $mark = "(?:(?:\s(?:\u2014|\u2013|--?)\s+|\()(?:filed as|already tracked as)\s+$issue\)?|\s\u2014\s+dropped)\.?\s*\z"
    foreach ($line in @($Lines) + '## ') {
        if ($null -ne $last -and "$line" -match '^\s+\S') { $last = "$line"; continue }
        if ($null -ne $last -and $last -cnotmatch $mark) { $count++ }
        $last = $null
        if ("$line" -match '^## ') { $inSection = ("$line" -match '^## Follow-ups\s*$'); continue }
        if ($inSection -and "$line" -match '^[-*] \S' -and "$line" -notmatch '^[-*] (?:none|nothing)\.?\s*$') { $last = "$line" }
    }
    $count
}

# The issues a text names, each as <owner/repo>#<number> in lower case: by address, as <owner/repo>#<number>, or bare,
# as #<number>, which is an issue of $OwnRepo.
function Get-NamedIssue([string]$Text, [string]$OwnRepo) {
    $address = 'https?://[^/\s]+/(?<repo>[^/\s]+/[^/\s]+)/(?:issues|pull)/(?<number>[0-9]+)'
    $full = '(?<![\w/.-])(?<repo>[\w.-]+/[\w.-]+)#(?<number>[0-9]+)'
    foreach ($match in [regex]::Matches($Text, "$address|$full|(?<![A-Za-z0-9_])#(?<number>[0-9]+)")) {
        $repo = if ($match.Groups['repo'].Success) { $match.Groups['repo'].Value } else { $OwnRepo }
        "$repo#$($match.Groups['number'].Value)".ToLowerInvariant()
    }
}

# The references in $Refs, those of a plan's Issue: line, that its ## Out of scope section, up to the next ## heading,
# names: the plan leaves such an issue out, or plans it only in part, so /ship-plan never closes it.
function Get-LeftOutIssue([string[]]$Lines, [string[]]$Refs, [string]$OwnRepo) {
    $inSection = $false
    $named = @(foreach ($line in $Lines) {
            if ("$line" -match '^## ') { $inSection = ("$line" -match '^## Out of scope\s*$'); continue }
            if ($inSection) { Get-NamedIssue "$line" $OwnRepo }
        })
    foreach ($ref in $Refs) { if (@(Get-NamedIssue $ref $OwnRepo | Where-Object { $_ -cin $named }).Count) { $ref } }
}

# The paths PLAN.md's first line that starts with "- Planner files:", above its ## Steps heading, gives in backticks:
# the files the planner wrote for a step to commit unchanged, with / separators; none without the file or the line.
function Get-PlannerFile([string]$PlanFile) {
    if (-not (Test-Path -LiteralPath $PlanFile -PathType Leaf)) { return }
    foreach ($line in (Read-Lines $PlanFile)) {
        if ("$line" -cmatch '^## Steps\s*$') { return }
        if ("$line" -cmatch '^- Planner files:') { return @([regex]::Matches("$line", '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value -replace '\\', '/' }) }
    }
}

# The lines git ls-remote prints for origin's tags, ^{} lines for annotated tags' commits included, or $null when origin
# can't be read.
function Get-OriginTags {
    $out = @(& git ls-remote --tags origin 2>$null)
    if ($LASTEXITCODE) { return $null }
    , [string[]]$out
}

# The highest version tag on origin whose commit is $Merge, from the lines Get-OriginTags returned (a ^{} line gives an
# annotated tag's commit), or $null when none is.
function Get-MergeTag([string]$Merge, [string[]]$Lines) {
    $found = @(foreach ($line in $Lines) {
        if ("$line" -cmatch '^([0-9a-f]+)\trefs/tags/(.+?)(\^\{\})?\z' -and $Matches[1] -eq $Merge) {
            $v = ConvertTo-PlanVersion $Matches[2]
            if ($null -ne $v) { [pscustomobject]@{ Tag = $Matches[2]; Version = $v } }
        }
    })
    if ($found.Count -eq 0) { return $null }
    ($found | Sort-Object Version | Select-Object -Last 1).Tag
}

# The lowest version tag on origin whose commit holds the commit $Merge, from the lines Get-OriginTags returned: Tag, or
# $null when none does, and Unread, whether Git couldn't tell for a tag, such as one whose commit the clone lacks. It
# reads the clone's own tags in one call, and asks for each tag of origin alone only where the clone's differs.
# Publish-Release.ps1's Get-ContainingTag keeps the same rule, the lowest version tag whose commit holds the merge (the
# template's ADR-0963): change both together.
function Get-ContainingTag([string]$Merge, [string[]]$Lines) {
    $holds = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $held = @(& git for-each-ref "--contains=$Merge" '--format=%(objectname)%09%(refname)' refs/tags 2>$null)
    $unread = [bool]$LASTEXITCODE
    foreach ($line in $held) { $null = $holds.Add($line) }
    $all = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($line in @(& git for-each-ref '--format=%(objectname)%09%(refname)' refs/tags 2>$null)) { $null = $all.Add($line) }
    $shallow = & git rev-parse --is-shallow-repository 2>$null
    if ($shallow -cne 'false') { $unread = $true }
    $found = @(foreach ($line in $Lines) {
            if ("$line" -cnotmatch '^[0-9a-f]+\trefs/tags/([^^]+)\z') { continue }
            $name = $Matches[1]
            $v = ConvertTo-PlanVersion $name
            if ($null -eq $v) { continue }
            if (-not $all.Contains($line)) {
                & git merge-base --is-ancestor $Merge (Get-TagCommit $name $Lines) 2>$null
                if ($LASTEXITCODE -notin 0, 1) { $unread = $true }
                if ($LASTEXITCODE) { continue }
            }
            elseif (-not $holds.Contains($line)) { continue }
            [pscustomobject]@{ Tag = $name; Version = $v }
        })
    $lowest = $found | Sort-Object Version | Select-Object -First 1
    [pscustomobject]@{ Tag = $(if ($lowest) { $lowest.Tag } else { $null }); Unread = $unread }
}

# The commit origin's tag $Tag names, from the lines Get-OriginTags returned: an annotated tag's ^{} line gives its
# commit, a lightweight tag's own line gives it; $null when origin has no such tag.
function Get-TagCommit([string]$Tag, [string[]]$Lines) {
    $own = $null; $peeled = $null
    foreach ($line in $Lines) {
        $parts = "$line" -split "`t", 2
        if ($parts.Count -ne 2) { continue }
        if ($parts[1] -ceq "refs/tags/$Tag^{}") { $peeled = $parts[0] }
        elseif ($parts[1] -ceq "refs/tags/$Tag") { $own = $parts[0] }
    }
    if ($peeled) { $peeled } else { $own }
}

function Get-IssueState([string]$Ref, [string]$HostName) {
    $issueState = 'unknown'
    $numbers = [regex]::Matches($Ref, '[0-9]+')
    if ($HostName -eq 'github' -and $numbers.Count -gt 0 -and (Get-Command gh -ErrorAction SilentlyContinue)) {
        $issueNumber = $numbers[$numbers.Count - 1].Value
        $apiRepo = '{owner}/{repo}'
        if ($Ref -match '^(?<r>[^\s/#:]+/[^\s/#:]+)#[0-9]+') { $apiRepo = $Matches['r'] }
        elseif ($Ref -match '^https?://[^/\s]+/(?<r>.+?)/issues/[0-9]+') { $apiRepo = $Matches['r'] }
        $out = & gh api "repos/$apiRepo/issues/$issueNumber" 2>$null | Out-String
        if ($LASTEXITCODE -eq 0) {
            try {
                $s = "$(($out | ConvertFrom-Json -ErrorAction Stop).state)"
                if ($s) { $issueState = $s.ToUpperInvariant() }
            }
            catch { $issueState = 'unknown' }
        }
    }
    $issueState
}

# A commit holds this plan's work when it is in this clone, isn't on the default branch, and is in HEAD's history or
# holds HEAD.
function Test-PlanCommit([string]$Commit, [string]$Default) {
    if (-not $Commit) { return $false }
    & git rev-parse -q --verify "${Commit}^{commit}" 2>$null | Out-Null
    if ($LASTEXITCODE) { return $false }
    & git merge-base --is-ancestor $Commit "origin/$Default" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { return $false }
    & git merge-base --is-ancestor $Commit HEAD 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { return $true }
    & git merge-base --is-ancestor HEAD $Commit 2>$null | Out-Null
    $LASTEXITCODE -eq 0
}

# Whether every commit after the default branch is an empty Plan: or Re-plan step commit, one with one parent whose
# tree is its own, as an outside plan's branch holds once its steps committed in the target's clone. A read that
# fails answers no.
function Test-EmptyPlanCommits([string]$Default) {
    $lines = @(& git log --format='%T %P%x09%s' "origin/$Default..HEAD" 2>$null)
    if ($LASTEXITCODE) { return $false }
    foreach ($line in $lines) {
        $ids, $subject = "$line" -split "`t", 2
        $tree, $parents = "$ids" -split ' ', 2
        if (-not $parents -or $parents.Contains(' ') -or "$subject" -cnotmatch '^(Plan: |Re-plan step )') { return $false }
        $parentTree = (& git rev-parse -q --verify "${parents}^{tree}" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -or $parentTree -ne $tree) { return $false }
    }
    $true
}

# Fetches the head of each merged pull request whose merge commit is on the default branch and whose head this clone
# lacks, such as the merge of the default branch that GitHub's Update branch makes, which no fetch of origin's branches
# brings in once GitHub deletes the branch. It fetches refs/pull/<number>/head, which GitHub keeps, into no ref of the
# clone: every such head in one call, and, when that call fails, as it does when origin lacks any one of the refs, each
# head in a call of its own, so one missing ref doesn't keep the others out. A failure is ignored: a head still missing
# counts as not holding HEAD.
function Receive-RequestHead([object[]]$Requests, [string]$Default) {
    $refspecs = @(foreach ($request in $Requests) {
            if ($request.State -ne 'MERGED' -or -not $request.Merge -or -not $request.Head -or "$($request.Number)" -cnotmatch '^[0-9]+\z') { continue }
            & git rev-parse -q --verify "$($request.Head)^{commit}" 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { continue }
            & git merge-base --is-ancestor $request.Merge "origin/$Default" 2>$null | Out-Null
            if ($LASTEXITCODE) { continue }
            "refs/pull/$($request.Number)/head"
        })
    if (-not $refspecs.Count) { return }
    & git fetch --quiet --no-tags origin @refspecs 2>$null | Out-Null
    if ($LASTEXITCODE -and $refspecs.Count -gt 1) {
        foreach ($refspec in $refspecs) { & git fetch --quiet --no-tags origin $refspec 2>$null | Out-Null }
    }
}

# Whether the branch moved since it was created: the oldest entry of its reflog is the commit it was created at, so a
# plan worktree made from the default branch, before its plan is written, still has HEAD there. $null when Git keeps
# no reflog for the branch.
function Test-BranchMoved([string]$Branch) {
    $created = @(& git reflog show --format=%H "refs/heads/$Branch" 2>$null)
    if ($LASTEXITCODE -ne 0 -or -not $created.Count) { return $null }
    $head = (& git rev-parse HEAD 2>$null | Out-String).Trim()
    return ("$($created[-1])".Trim() -ne $head)
}

# The patch id of each commit Git lists for the revisions, by commit id: merges are left out, and a commit that changes
# nothing has none. --verbatim, which Git 2.39 and later have, counts white space, so a change that differs only in
# indentation or line ends has another id. The two options keep a diff driver of the user's own out of the patches. A
# commit that a failed read leaves out has no id, so nothing matches it.
function Get-PatchId([string[]]$Revisions) {
    $ids = @{}
    $lines = @(& git rev-list --no-merges @Revisions 2>$null |
            & git diff-tree --stdin -p --full-index --no-ext-diff --no-textconv 2>$null |
            & git patch-id --verbatim 2>$null)
    foreach ($line in $lines) {
        $id, $commit = "$line" -split ' ', 2
        $ids[$commit] = $id
    }
    $ids
}

# Whether a merged request's head holds every change of HEAD's own commits, those the default branch lacks, under other
# ids, as after the commits were made again on a default branch that had moved: each commit of HEAD's that the head
# lacks has the patch, white space included, of a commit the head gained since the two parted. An empty commit, such as
# a Plan: one, has no change to look for, and never lands a plan alone. A merge commit, which has no patch id, may hold
# changes of its own, so it answers no, as does a read that fails. So does a request whose merge HEAD holds: it merged
# before this branch left the default branch, so it landed another plan.
function Test-SamePatches([string]$Merge, [string]$Head, [string]$Default) {
    & git merge-base --is-ancestor $Merge HEAD 2>$null | Out-Null
    if ($LASTEXITCODE -ne 1) { return $false }
    $merges = @(& git rev-list --merges --max-count=1 "origin/$Default..HEAD" 2>$null)
    if ($LASTEXITCODE -or $merges.Count) { return $false }
    $ownRevisions = "origin/$Default..HEAD", "^$Head"
    $commits = @(& git rev-list @ownRevisions 2>$null)
    if ($LASTEXITCODE) { return $false }
    $ownIds = Get-PatchId $ownRevisions
    if (-not $ownIds.Count) { return $false }
    $headIds = @((Get-PatchId "HEAD..$Head").Values)
    $matched = $false
    foreach ($commit in $commits) {
        & git diff-tree --quiet "$commit^" $commit 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) { continue }
        if ($LASTEXITCODE -ne 1 -or -not $ownIds[$commit] -or $ownIds[$commit] -notin $headIds) { return $false }
        $matched = $true
    }
    $matched
}

# Whether HEAD holds a commit; no when the clone lacks the commit.
function Test-HeadHolds([string]$Commit) {
    & git merge-base --is-ancestor $Commit HEAD 2>$null | Out-Null
    $LASTEXITCODE -eq 0
}

# Whether a merged request that didn't land HEAD is still this plan's own, one that merged before the plan's last
# commits. One whose merge commit HEAD holds isn't: it merged before this work left the default branch, or before a
# direct push landed it. Otherwise its head and HEAD must share history, one holding the other. A head the clone lacks
# can't be compared, so that request stays the plan's.
function Test-OwnMergedRequest([string]$Merge, [string]$Head) {
    if ($Merge -and (Test-HeadHolds $Merge)) { return $false }
    & git rev-parse -q --verify "${Head}^{commit}" 2>$null | Out-Null
    if ($LASTEXITCODE -or (Test-HeadHolds $Head)) { return $true }
    & git merge-base --is-ancestor HEAD $Head 2>$null | Out-Null
    $LASTEXITCODE -eq 0
}

# Whether a merged request landed HEAD: its merge commit is on the default branch, and its head holds HEAD, HEAD's tree
# or the patches of HEAD's commits.
function Test-RequestLanded([string]$Merge, [string]$Head, [string]$Default) {
    & git merge-base --is-ancestor $Merge "origin/$Default" 2>$null | Out-Null
    $mergeOnDefault = ($LASTEXITCODE -eq 0)
    & git merge-base --is-ancestor HEAD $Head 2>$null | Out-Null
    $headInPr = ($LASTEXITCODE -eq 0)
    $prTree = (& git rev-parse -q --verify "${Head}^{tree}" 2>$null | Out-String).Trim()
    $headTreeNow = (& git rev-parse -q --verify 'HEAD^{tree}' 2>$null | Out-String).Trim()
    # HEAD's tree counts only when HEAD changes a file since it left the default branch: a new plan's empty commits on
    # top of an earlier request's merge have that request's tree too. Nor does it count when HEAD holds the merge: a
    # plan that brings an earlier plan's files back ends with that plan's tree.
    $base = (& git merge-base HEAD "origin/$Default" 2>$null | Out-String).Trim()
    $baseTree = if ($base) { (& git rev-parse -q --verify "${base}^{tree}" 2>$null | Out-String).Trim() } else { '' }
    $sameTree = $prTree -and $headTreeNow -and $prTree -eq $headTreeNow -and $headTreeNow -ne $baseTree -and -not (Test-HeadHolds $Merge)
    $mergeOnDefault -and ($headInPr -or $sameTree -or (Test-SamePatches $Merge $Head $Default))
}

# Calls the host's API and returns the HTTP status and the body. The status comes from the response's own status line
# (--include), never from the CLI's wording, and stderr stays out of the body, so a warning can't spoil the JSON. A call
# that got no response at all (no network, no login) has no status.
# Copies: Update-Project.ps1 and the template's tools/Set-RepositoryBaseline.ps1. Change all three together.
function Invoke-HostApi([string]$Cli, [string]$Path) {
    $lines = @(& $Cli api --include $Path 2>$null)
    $status = $null
    if ($lines.Count -and $lines[0] -cmatch '^HTTP/\S+\s+([0-9]{3})\b') { $status = [int]$Matches[1] }
    $blank = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if (-not $lines[$i].Trim()) { $blank = $i; break } }
    $body = if ($blank -ge 0 -and $blank -lt $lines.Count - 1) { $lines[($blank + 1)..($lines.Count - 1)] -join "`n" } else { '' }
    [pscustomobject]@{ Status = $status; Body = $body }
}

function Get-Protected([string]$HostName, [string]$Default, [string]$Protect) {
    if ($Protect -eq 'hook') {
        $h = (& git rev-parse --git-path hooks 2>$null | Out-String).Trim()
        if ($h -and ((((Split-Path -Leaf $h) -eq '.githooks') -and (Test-Path -LiteralPath "$h/pre-push")) -or [bool]('pre-push', 'pre-push.legacy' | Where-Object { Select-String -LiteralPath "$h/$_" -SimpleMatch '.githooks/pre-push' -Quiet -ErrorAction Ignore }))) { return 'hook' }
        # Under protect: hook with Git not running the hook, the answer is host when the host requires pull requests
        # and hook-off otherwise, never unknown or no, which would blame gh or the host.
        if ((Get-Protected $HostName $Default 'none') -eq 'host') { return 'host' }
        return 'hook-off'
    }
    if ($Default -eq '-') { return '-' }
    if ($HostName -ne 'github' -or -not (Get-Command gh -ErrorAction SilentlyContinue)) { return 'unknown' }
    # The answer is no only when the host says so: rules without a pull request rule, or "not found" (HTTP 404). Any
    # other status, no response at all, or a body that can't be read may hide a rule that requires pull requests, so
    # that is unknown.
    $unknown = $false
    $rules = Invoke-HostApi gh "repos/{owner}/{repo}/rules/branches/$Default"
    if ($rules.Status -eq 200) {
        try {
            if (@($rules.Body | ConvertFrom-Json -ErrorAction Stop | Where-Object { $_.type -eq 'pull_request' }).Count -gt 0) { return 'host' }
        }
        catch { $unknown = $true }
    }
    elseif ($rules.Status -ne 404) { $unknown = $true }
    $protection = Invoke-HostApi gh "repos/{owner}/{repo}/branches/$Default/protection/required_pull_request_reviews"
    if ($protection.Status -eq 200) { return 'host' }
    if ($protection.Status -ne 404) { $unknown = $true }
    if ($unknown) { return 'unknown' }
    'no'
}

# The files that conflict when origin/<Default> merges into HEAD, from git merge-tree, which changes no file: their
# paths joined by ', ', none when the merge is clean, or unknown when Git can't say (such as Git older than 2.38).
function Get-Conflicts([string]$Default) {
    $out = @(& git -c core.quotePath=false merge-tree --write-tree --name-only --no-messages "origin/$Default" HEAD 2>$null)
    $code = $LASTEXITCODE
    if ($code -eq 0) { return 'none' }
    if ($code -eq 1 -and $out.Count -gt 1 -and "$($out[0])" -match '^[0-9a-f]{40,64}$') {
        $files = @($out | Select-Object -Skip 1 | ForEach-Object { "$_" } | Where-Object { $_ })
        if ($files.Count) { return ($files -join ', ') }
    }
    'unknown'
}

# The decision records the branch adds since it left origin/<Default> whose number a record there already has in the
# same folder: <path>=<number> joined by ', ', <number> being the lowest one above the record's that neither side
# uses in that folder; none when there is none, or unknown when Git can't say (the template's ADR-0081). A record there
# that the merge base holds and the branch deleted is the one a renamed record comes from, so it doesn't count (the
# template's ADR-0949).
function Get-DecisionRenumber([string]$Default) {
    $base = (& git merge-base HEAD "origin/$Default" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $base) { return 'unknown' }
    $added = @(& git -c core.quotePath=false diff --name-only --no-renames --diff-filter=A $base HEAD 2>$null)
    if ($LASTEXITCODE) { return 'unknown' }
    $deleted = @(& git -c core.quotePath=false diff --name-only --no-renames --diff-filter=D $base HEAD 2>$null)
    if ($LASTEXITCODE) { return 'unknown' }
    $used = @{}
    $unreadable = $false
    $moves = foreach ($path in @($added | Sort-Object)) {
        if ("$path" -cnotmatch '^(?<folder>(?:.+/)?docs/decisions(?:/[^/]+)*)/(?<number>[0-9]{4})-[^/]+\.md(?:\.jinja)?\z' -or $Matches.number -eq '0000') { continue }
        $folder = $Matches.folder; $number = [int]$Matches.number; $name = ($path -split '/')[-1]
        # A folder origin's default branch lacks, which ls-tree answers with no line, holds no record this one's number
        # can collide with; a read that fails is unknown.
        $present = @(& git -c core.quotePath=false ls-tree --name-only "origin/$Default" -- $folder 2>$null)
        if ($LASTEXITCODE) { $unreadable = $true; break }
        if (-not $present.Count) { continue }
        $onDefault = @(& git -c core.quotePath=false ls-tree --name-only "origin/${Default}:$folder" 2>$null)
        if ($LASTEXITCODE) { $unreadable = $true; break }
        if (-not @($onDefault | Where-Object { "$_" -ne $name -and "$folder/$_" -cnotin $deleted -and "$_" -cmatch '^([0-9]{4})-[^/]+\.md(\.jinja)?\z' -and [int]$Matches[1] -eq $number }).Count) { continue }
        if (-not $used.ContainsKey($folder)) {
            $used[$folder] = [Collections.Generic.HashSet[int]]::new()
            $onHead = @(& git -c core.quotePath=false ls-tree --name-only "HEAD:$folder" 2>$null)
            if ($LASTEXITCODE) { $unreadable = $true; break }
            foreach ($file in @($onDefault) + @($onHead)) { if ("$file" -cmatch '^([0-9]{4})-[^/]+\.md(\.jinja)?\z') { $null = $used[$folder].Add([int]$Matches[1]) } }
        }
        $next = $number + 1
        while ($used[$folder].Contains($next)) { $next++ }
        $null = $used[$folder].Add($next)
        '{0}={1:D4}' -f $path, $next
    }
    if ($unreadable) { return 'unknown' }
    if ($moves) { @($moves) -join ', ' } else { 'none' }
}

# The template version to render the branch's answers again at: the _commit of origin/<Default>'s .copier-answers.yml
# when it moved since the branch left origin/<Default> while the branch changed another line of that file and not its
# _commit, as a plan that turns an answer on does; none otherwise, or unknown when Git can't say.
function Get-AnswersRerender([string]$Default) {
    $base = (& git merge-base HEAD "origin/$Default" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $base) { return 'unknown' }
    $diff = @(& git diff --no-color --unified=0 $base HEAD -- .copier-answers.yml 2>$null)
    if ($LASTEXITCODE) { return 'unknown' }
    $changed = @($diff | ForEach-Object { "$_" } | Where-Object { $_ -match '^[+-]' -and $_ -notmatch '^(\+\+\+|---) ' })
    if (-not $changed.Count -or @($changed | Where-Object { $_ -match '^[+-]_commit:' }).Count) { return 'none' }
    $from = Get-AnswersVersion $base
    $to = Get-AnswersVersion "origin/$Default"
    if ($null -eq $from -or $null -eq $to) { return 'unknown' }
    if ($to -eq '' -or $to -eq $from) { return 'none' }
    if ($to -cnotmatch '^[0-9A-Za-z][0-9A-Za-z._+-]*\z') { return 'unknown' }
    $to
}

# The _commit value of .copier-answers.yml at Rev: '' when the file or the line is missing, $null on a failed read.
function Get-AnswersVersion([string]$Rev) {
    $listed = @(& git ls-tree --name-only $Rev -- .copier-answers.yml 2>$null)
    if ($LASTEXITCODE) { return $null }
    if (-not $listed.Count) { return '' }
    $text = @(& git show "${Rev}:.copier-answers.yml" 2>$null)
    if ($LASTEXITCODE) { return $null }
    foreach ($line in $text) { if ("$line" -match '^_commit:\s*(\S+)\s*$') { return $Matches[1] } }
    ''
}

# The protected paths the branch changes since it left origin/<Default>: each path edited by hand, then each copy the
# repository's own generator writes, with " (regenerated)" after it, each group in Git's order, joined by ', '; none
# when there is none, or unknown when Git can't say. The folders and names are the ones the protected-path rule in
# workflow/templates/_protected-paths.md lists, matched ignoring case: a change to that rule changes them too. A file
# whose name ends in .jinja is the source of the file it renders, so it is judged by its name without that ending, and
# listed under its real path. A copy is a file workflow/Install-HybridWorkflow.ps1 writes, in a repository that holds it
# and workflow/templates.
function Get-ProtectedPaths([string]$Default) {
    $base = (& git merge-base HEAD "origin/$Default" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $base) { return 'unknown' }
    $changed = @(& git -c core.quotePath=false diff --name-only --no-renames $base HEAD 2>$null)
    if ($LASTEXITCODE) { return 'unknown' }
    $generator = @(& git ls-tree --name-only HEAD -- workflow/Install-HybridWorkflow.ps1 workflow/templates 2>$null)
    if ($LASTEXITCODE) { return 'unknown' }
    $generates = $generator.Count -eq 2
    $folders = '.github', '.gitlab', '.template', '.claude', '.githooks', '.husky', '.vscode', 'build'
    $names = 'AGENTS.md', 'CLAUDE.md', '.mcp.json', '.copier-answers.yml', 'Makefile', 'Dockerfile', '.npmrc',
        'nuget.config', '.gitlab-ci.yml', 'Jenkinsfile', 'azure-pipelines.yml', '.pre-commit-config.yaml', '.gitattributes',
        '.gitmodules', 'global.json', 'package.json', 'package-lock.json', 'pnpm-lock.yaml', 'yarn.lock',
        'packages.lock.json', 'requirements.txt', 'pyproject.toml', 'poetry.lock', 'go.mod', 'go.sum', 'Gemfile',
        'Gemfile.lock', 'Cargo.toml', 'Cargo.lock'
    $hand = [Collections.Generic.List[string]]::new()
    $copies = [Collections.Generic.List[string]]::new()
    foreach ($path in @($changed | ForEach-Object { "$_" } | Where-Object { $_ })) {
        $parts = $path -split '/'
        $leaf = $parts[-1] -replace '\.jinja\z', ''
        $inFolder = @($parts | Select-Object -SkipLast 1 | Where-Object { $_ -in $folders }).Count -gt 0
        if (-not ($inFolder -or $leaf -in $names -or $leaf -match '\.(props|targets|csproj|lock|lock\.json)\z')) { continue }
        if ($generates -and $path -cmatch '^(template/)?(\.claude/(commands|command-parts|agents)/|\.github/(agents|prompts|skills)/|\.github/copilot/settings\.json\z|\.template/(Get-PlanState\.ps1|check-default-branch\.mjs|watch-pull-requests\.mjs)\z)') { $copies.Add("$path (regenerated)") }
        else { $hand.Add($path) }
    }
    $all = @($hand) + @($copies)
    if ($all.Count) { $all -join ', ' } else { 'none' }
}

# The calls Start-Concurrent started, so the script's finally can stop any that a step never received.
$concurrentCalls = [Collections.Generic.List[object]]::new()

# Starts Command, a native command or one of this script's functions, in a runspace of its own whose current folder is
# Folder, and returns the call without waiting for it, so the calls that wait on the network run at the same time.
# Functions names the script's functions the runspace needs: Command, when it is one, and each function it calls.
function Start-Concurrent([string]$Folder, [string]$Command, [object[]]$Arguments = @(), [string[]]$Functions = @()) {
    $state = [initialsessionstate]::CreateDefault()
    foreach ($name in $Functions) { $state.Commands.Add([Management.Automation.Runspaces.SessionStateFunctionEntry]::new($name, (Get-Item -LiteralPath "function:$name").Definition)) }
    $shell = [powershell]::Create($state)
    $null = $shell.AddScript({
            param($Folder, $Command, $Arguments)
            $ErrorActionPreference = 'Stop'
            Set-Location -LiteralPath $Folder
            $value = & $Command @Arguments 2>$null
            [pscustomobject]@{ Value = $value; ExitCode = $LASTEXITCODE }
        }.ToString()).AddArgument($Folder).AddArgument($Command).AddArgument($Arguments)
    $call = [pscustomobject]@{ Shell = $shell; Handle = $shell.BeginInvoke(); Done = $false }
    $concurrentCalls.Add($call)
    $call
}

# Closes a call Start-Concurrent started: disposing of the call alone leaves its runspace open.
function Close-Concurrent([object]$Call) {
    $runspace = $Call.Shell.Runspace
    try { $Call.Shell.Dispose() }
    finally { $runspace.Dispose() }
}

# Waits for a call Start-Concurrent started, closes it, and returns what Command returned, as Value,
# and its exit code, as ExitCode.
function Receive-Concurrent([object]$Call) {
    $Call.Done = $true
    try { @($Call.Shell.EndInvoke($Call.Handle))[0] }
    finally { Close-Concurrent $Call }
}

# Whether an outside plan's review still matches its target's clone, the folder named after the target's repository
# beside the main checkout: current only when Sha, the second commit on the Reviewed: line, has the tree of the clone's
# HEAD. A target that isn't a plain owner/repo, a missing commit, a missing clone or a read that fails is stale.
function Get-TargetReview([string]$Folder, [string]$Target, [string]$Sha) {
    if ($Target -in '-', 'invalid' -or -not $Sha) { return 'stale' }
    $common = (& git -C $Folder rev-parse --path-format=absolute --git-common-dir 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $common) { return 'stale' }
    $clone = Join-Path (Split-Path -Parent (Split-Path -Parent $common)) ($Target -split '/')[1]
    if (-not (Test-Path -LiteralPath $clone -PathType Container)) { return 'stale' }
    # A folder that is no clone's root would have Git read the repository above it.
    $prefix = (& git -C $clone rev-parse --show-prefix 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or $prefix) { return 'stale' }
    $reviewTree = (& git -C $clone rev-parse --verify --quiet "${Sha}^{tree}" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $reviewTree) { return 'stale' }
    $headTree = (& git -C $clone rev-parse --verify --quiet 'HEAD^{tree}' 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $headTree) { return 'stale' }
    if ($reviewTree -eq $headTree) { 'current' } else { 'stale' }
}

# The pull requests from an outside plan's branch into its target, as JSON text: from the target's own branch when
# this session can push to the target, else from the person's fork, named by the login gh api user gives, as
# ship-plan pushes the branch. $null when a read fails or answers with text that isn't JSON.
function Get-TargetRequests([string]$Target, [string]$Branch) {
    $repoJson = & gh api "repos/$Target" 2>$null
    if ($LASTEXITCODE) { return $null }
    try { $push = ($repoJson | Out-String | ConvertFrom-Json -ErrorAction Stop).permissions.push } catch { return $null }
    $owner = ($Target -split '/')[0]
    if ($push -ne $true) {
        $userJson = & gh api user 2>$null
        if ($LASTEXITCODE) { return $null }
        try { $owner = "$(($userJson | Out-String | ConvertFrom-Json -ErrorAction Stop).login)" } catch { return $null }
        if (-not $owner) { return $null }
    }
    # The colon is written %3A, as for the branch's own list, so gh fills no :name placeholder.
    # One page of 100, as for the branch's own list: the pull requests from one branch into the target are far fewer.
    $json = & gh api "repos/$Target/pulls?head=$([uri]::EscapeDataString($owner))%3A$([uri]::EscapeDataString($Branch))&state=all&per_page=100" 2>$null
    if ($LASTEXITCODE) { return $null }
    $json | Out-String
}

Push-Location -LiteralPath $Path
try {
    $folder = (& git rev-parse --show-toplevel 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $folder) { throw "Not a Git repository: $Path" }
    $folder = $folder -replace '\\', '/'

    $worktree = if ($folder -match '/\.claude/worktrees/([^/]+)$') { $Matches[1] } else { '-' }

    $branch = (& git branch --show-current 2>$null | Out-String).Trim()
    if (-not $branch) { $branch = '-' }

    $originUrl = (& git remote get-url origin 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -or -not $originUrl) {
        $hostName = 'none'
    }
    else {
        $hostName = if ($originUrl -match 'github\.com') { 'github' } else { 'other' }
    }

    if ($hostName -eq 'none') { $default = '-' }
    else {
        $ref = (& git symbolic-ref --short refs/remotes/origin/HEAD 2>$null | Out-String).Trim()
        $default = if ($LASTEXITCODE -or -not $ref) { 'main' } else { $ref -replace '^origin/', '' }
    }

    # The push branch: the clone's plan.pushBranch setting, which a session with a designated branch sets.
    $pushBranch = (& git config --get plan.pushBranch 2>$null | Out-String).Trim()
    if (-not $pushBranch) { $pushBranch = '-' }
    else {
        & git check-ref-format --branch $pushBranch 2>$null | Out-Null
        if ($LASTEXITCODE -or $pushBranch -notmatch '^[A-Za-z0-9._/][A-Za-z0-9._/-]*\z' -or $pushBranch -eq $default) { $pushBranch = 'invalid' }
    }
    # The branch on origin the plan's pull request comes from: its upstream once pushed, else the push branch, else the
    # branch itself.
    $prBranch = '-'
    if ($branch -ne '-' -and $branch -ne $default) {
        $upstreamRemote = (& git config --get "branch.$branch.remote" 2>$null | Out-String).Trim()
        $upstreamRef = (& git config --get "branch.$branch.merge" 2>$null | Out-String).Trim()
        if ($upstreamRemote -eq 'origin' -and $upstreamRef -match '^refs/heads/(.+)$' -and $Matches[1] -ne $default) { $prBranch = $Matches[1] }
        elseif ($pushBranch -notin '-', 'invalid') { $prBranch = $pushBranch }
        else { $prBranch = $branch }
    }

    # PLAN.md
    # A plain owner/repo, as GitHub allows its names; planning, template-feedback and a Target: line each take one.
    $ownerRepoPattern = '^[A-Za-z0-9][A-Za-z0-9-]{0,38}/(?!\.\.?\z)[A-Za-z0-9._][A-Za-z0-9._-]{0,99}\z'
    $plan = '-'; $issue = '-'; $related = '-'; $target = '-'; $feedback = '-'; $release = '-'; $steps = '-'; $reviewed = '-'; $unfiled = '-'
    $done = 0; $total = 0; $open = 0; $escalated = @(); $failed = @()
    $planFile = Join-Path $folder 'PLAN.md'
    $planFound = Test-Path -LiteralPath $planFile
    if ($planFound) {
        $lines = Read-Lines $planFile
        foreach ($line in $lines) { if ($line -match '^# Plan:\s*(.+)$') { $plan = $Matches[1].Trim(); break } }
        foreach ($line in $lines) { if ($line -match '^Issue:\s*(\S.*)$') { $issue = $Matches[1].Trim(); break } }
        foreach ($line in $lines) { if ($line -match '^Refs:\s*(\S.*)$') { $related = $Matches[1].Trim(); break } }
        # An outside plan names its target above its first ## heading.
        foreach ($line in $lines) { if ($line -match '^## ') { break }; if ($line -match '^Target:\s*(\S.*)$') { $target = $Matches[1].Trim(); break } }
        if ($target -ne '-' -and $target -cnotmatch $ownerRepoPattern) { $target = 'invalid' }
        foreach ($line in $lines) { if ($line -match '^## ') { break }; if ($line -match '^Pull request:\s*#([0-9]+)\s*$') { $feedback = $Matches[1]; break } }
        foreach ($line in $lines) { if ($line -match '^Release:\s*(\S+)') { $release = $Matches[1]; break } }
        $unfiled = Get-UnfiledFollowUps $lines

        $done = 0; $total = 0; $open = 0; $escalated = @(); $failed = @()
        foreach ($line in $lines) {
            if ($line -match '^### \[([ xX!?])\] (\d+)\.') {
                $total++
                switch -CaseSensitive ($Matches[1]) {
                    { $_ -in 'x', 'X' } { $done++ }
                    ' ' { $open++ }
                    '?' { $escalated += $Matches[2] }
                    '!' { $failed += $Matches[2] }
                }
            }
        }
        $escText = if ($escalated) { $escalated -join ',' } else { '-' }
        $failText = if ($failed) { $failed -join ',' } else { '-' }
        $steps = "$done/$total open=$open escalated=$escText failed=$failText"

        foreach ($line in $lines) {
            if ($line -match '^Reviewed:\s*([0-9a-f]{7,40})(?:\s+([0-9a-f]{7,40}))?\s*$') {
                $sha = $Matches[1]; $targetSha = $Matches[2]
                $reviewTree = (& git rev-parse "${sha}^{tree}" 2>$null | Out-String).Trim()
                $reviewOk = -not $LASTEXITCODE
                $headTree = (& git rev-parse 'HEAD^{tree}' 2>$null | Out-String).Trim()
                $reviewed = if ($reviewOk -and $reviewTree -eq $headTree) { 'current' } else { 'stale' }
                # An outside plan's review names the target clone's commit too, and only an outside plan's does.
                if ($reviewed -eq 'current' -and ($target -ne '-' -or $targetSha)) { $reviewed = Get-TargetReview $folder $target $targetSha }
                break
            }
        }
    }

    # Landing policy from AGENTS.md
    # Each key the workflow reads, with its default, in the order the landing line prints them.
    $policy = [ordered]@{ integrate = 'pull-request'; release = 'none'; changelog = 'CHANGELOG.md'; 'pre-release' = 'tracked'; draft = 'no'; 'follow-ups' = 'issues'; 'follow-up-label' = 'follow-up'; gate = 'none'; protect = 'none'; 'pr-format' = 'none'; 'review-bots' = 'ncode-review'; 'max-review-rounds' = '3'; board = 'none'; planning = 'none'; prelude = 'none'; 'template-feedback' = 'NCodeGroup/project-template'; merge = 'person' }
    $spacedKeys = @('follow-up-label', 'gate', 'pr-format', 'review-bots', 'prelude')   # keys whose value keeps its spaces
    $agents = Join-Path $folder 'AGENTS.md'
    if (Test-Path -LiteralPath $agents) {
        $inLanding = $false
        foreach ($line in (Read-Lines $agents)) {
            if ($line -match '^## Landing\s*$') { $inLanding = $true; continue }
            if ($inLanding -and $line -match '^## ') { break }
            if ($inLanding -and $line -match '^- ([a-z-]+):\s*(\S.*)$' -and $policy.Contains($Matches[1])) {
                $key = $Matches[1]; $policy[$key] = Get-LandingValue $Matches[2] -Spaced:($key -in $spacedKeys)
            }
        }
    }
    if ($policy['prelude'] -ne 'none' -and -not (Test-Prelude $policy['prelude'] $folder)) { $policy['prelude'] = 'invalid' }
    if ($policy['pre-release'] -notin 'tracked', 'untracked') { $policy['pre-release'] = 'invalid' }
    # review-bots lists logins without the [bot] suffix REST adds, joined by commas.
    $bots = @($policy['review-bots'] -split '[\s,]+' | ForEach-Object { $_ -replace '\[bot\]\z', '' } | Where-Object { $_ })
    $policy['review-bots'] = if ($bots.Count) { $bots -join ',' } else { 'none' }
    if ($policy['max-review-rounds'] -notmatch '^[1-9]\d{0,2}\z') { $policy['max-review-rounds'] = '3' }
    if ($policy['board'] -ne 'none' -and $policy['board'] -cnotmatch '^[A-Za-z0-9][A-Za-z0-9-]{0,38}/[1-9][0-9]{0,9}\z') { $policy['board'] = 'invalid' }
    if ($policy['planning'] -ne 'none' -and $policy['planning'] -cnotmatch $ownerRepoPattern) { $policy['planning'] = 'invalid' }
    if ($policy['template-feedback'] -ne 'none' -and $policy['template-feedback'] -cnotmatch $ownerRepoPattern) { $policy['template-feedback'] = 'invalid' }
    if ($policy['merge'] -cnotin 'person', 'auto') { $policy['merge'] = 'invalid' }
    if ($policy['merge'] -eq 'auto' -and $hostName -eq 'github' -and [bool](Get-Command gh -ErrorAction SilentlyContinue)) {
        # A private repository on GitHub Free can't have the ruleset the merge gate needs (ADR-0064, ADR-0056): GitHub
        # refuses its rulesets with HTTP 403 and a message that asks to upgrade. Any other answer keeps auto.
        $rulesets = Invoke-HostApi gh 'repos/{owner}/{repo}/rulesets'
        # A 403 whose body is not JSON has no message, so it keeps auto too. That is safe: auto only lets the landing
        # stage try, and its .template/Test-MergeGate.ps1 -Landing still refuses a gate it can't read.
        $message = try { "$(($rulesets.Body | ConvertFrom-Json -ErrorAction Stop).message)" } catch { '' }
        if ($rulesets.Status -eq 403 -and $message -like '*Upgrade to GitHub*') { $policy['merge'] = 'unenforceable' }
    }
    $integrate = $policy['integrate']; $releasePolicy = $policy['release']
    $landing = @(foreach ($key in $policy.Keys) { if ($policy[$key] -match '\s') { "$key=`"$($policy[$key])`"" } else { "$key=$($policy[$key])" } }) -join ' '

    # Start the calls that wait on the network at the same time; each part below receives its own.
    $fetchCall = $null; $tagsCall = $null
    $hasCli = $hostName -eq 'github' -and [bool](Get-Command gh -ErrorAction SilentlyContinue)
    $requestsCall = $null; $releaseCall = $null
    # An outside plan, one with a valid Target: line and no Pull request: line, lands through a pull request into its
    # target: the read of that pull request, landed, pr, pr-branch-state and next each take it from here.
    $outside = $target -notin '-', 'invalid' -and $feedback -eq '-'
    if ($hostName -ne 'none' -and -not $NoFetch) {
        # A shallow clone, as a Claude Code cloud session has, lacks the commits that ahead, landed and the tags'
        # commits are read from, so its first fetch brings them all in.
        $fetchArguments = @('fetch', 'origin', '--prune', '--tags', '--quiet')
        $shallow = & git rev-parse --is-shallow-repository 2>$null
        if ($shallow -ceq 'true') { $fetchArguments += '--unshallow' }
        $fetchCall = Start-Concurrent $folder 'git' $fetchArguments
    }
    if ($hostName -ne 'none' -and $release -ne '-') { $tagsCall = Start-Concurrent $folder 'Get-OriginTags' -Functions 'Get-OriginTags' }
    $protectedCall = Start-Concurrent $folder 'Get-Protected' @($hostName, $default, $policy['protect']) -Functions 'Get-Protected', 'Invoke-HostApi'
    if ($hasCli -and $feedback -ne '-') {
        # A feedback plan's commits go to the pull request it names: read that one by its number, not the branch's own.
        $requestsCall = Start-Concurrent $folder 'gh' @('api', "repos/{owner}/{repo}/pulls/$feedback")
    }
    elseif ($hasCli -and $outside -and $branch -ne '-' -and $branch -ne $default) {
        # An outside plan's pull request goes into its target, from the branch of the same name in the target's clone.
        $requestsCall = Start-Concurrent $folder 'Get-TargetRequests' @($target, $branch) -Functions 'Get-TargetRequests'
    }
    elseif ($hasCli -and $prBranch -ne '-') {
        # The colon is written %3A: gh api fills :owner, :repo and :branch as well as {owner}, so a branch such as
        # repo-x would lose its name.
        # One page of 100, as gh pr list --limit 100 read before: a branch's own pull requests are far fewer.
        $requestsCall = Start-Concurrent $folder 'gh' @('api', "repos/{owner}/{repo}/pulls?head={owner}%3A$([uri]::EscapeDataString($prBranch))&state=all&per_page=100")
    }
    $releaseArgs = @('api', "repos/{owner}/{repo}/releases/tags/$release")
    if ($hasCli -and $releasePolicy -eq 'tag+release' -and $release -ne '-') {
        & git rev-parse -q --verify "refs/tags/$release" 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) { $releaseCall = Start-Concurrent $folder 'gh' $releaseArgs }
    }
    $issueRefs = @($issue -split '[\s,]+' | Where-Object { $_ -and $_ -ne '-' })
    $ownRepo = if ($originUrl -match 'github\.com[:/\\]([^/\\]+)[/\\]([^/\\]+?)(?:\.git)?[/\\]?\z') { "$($Matches[1])/$($Matches[2])" } else { '' }
    $leftOut = if ($issueRefs.Count) { @(Get-LeftOutIssue $lines $issueRefs $ownRepo) } else { @() }
    $issueCalls = @(foreach ($ref in $issueRefs) { if ($ref -cin $leftOut) { $null } else { Start-Concurrent $folder 'Get-IssueState' @($ref, $hostName) -Functions 'Get-IssueState' } })
    # The pull requests merged into the default branch most recently, whose Release: lines name the versions it is
    # releasing: one page of 20, sorted by when GitHub last updated each, as merging one does.
    $mergedRequestsCall = $null
    if ($hasCli -and $default -ne '-' -and $releasePolicy -ne 'none') { $mergedRequestsCall = Start-Concurrent $folder 'gh' @('api', "repos/{owner}/{repo}/pulls?state=closed&base=$([uri]::EscapeDataString($default))&sort=updated&direction=desc&per_page=20") }
    if ($fetchCall) { $null = Receive-Concurrent $fetchCall }

    # The fetch may have brought the release tag in: then start the release check now, alongside the calls still
    # running.
    $localTag = $false
    if ($release -ne '-') {
        & git rev-parse -q --verify "refs/tags/$release" 2>$null | Out-Null
        $localTag = ($LASTEXITCODE -eq 0)
    }
    if (-not $releaseCall -and $localTag -and $hasCli -and $releasePolicy -eq 'tag+release') { $releaseCall = Start-Concurrent $folder 'gh' $releaseArgs }
    $protected = (Receive-Concurrent $protectedCall).Value

    # Position against the default branch
    $ahead = '-'; $behind = '-'; $landed = '-'
    if ($default -ne '-') {
        $ahead = (& git rev-list --count "origin/$default..HEAD" 2>$null | Out-String).Trim()
        $behind = (& git rev-list --count "HEAD..origin/$default" 2>$null | Out-String).Trim()
        if (-not $ahead) { $ahead = '-' }
        if (-not $behind) { $behind = '-' }
        & git merge-base --is-ancestor HEAD "origin/$default" 2>$null | Out-Null
        $landed = if ($LASTEXITCODE -eq 0) { 'yes' } else { 'no' }
        # An outside plan's steps commit in its target's clone: once they are done and reviewed, its own branch holds
        # nothing to land (the template's ADR-0920).
        $outsideDone = $outside -and $total -gt 0 -and $done -eq $total -and $reviewed -eq 'current'
        if ($landed -eq 'no' -and $outsideDone -and (Test-EmptyPlanCommits $default)) { $landed = 'yes' }
    }

    $tag = '-'
    $originTags = $null; $originTagLines = $null
    if ($tagsCall) { $originTagLines = (Receive-Concurrent $tagsCall).Value; if ($null -ne $originTagLines) { $originTags = [string[]]@(foreach ($line in $originTagLines) { if ("$line" -cmatch '\trefs/tags/(?<tag>[^\t]+)\z' -and -not $Matches.tag.EndsWith('^{}')) { $Matches.tag } }) } }
    if ($release -ne '-') {
        if ($hostName -eq 'none') { $tag = if ($localTag) { 'present' } else { 'absent' } }
        elseif ($null -eq $originTags) { $tag = 'unknown' }
        elseif ($originTags -ccontains $release) { $tag = 'present' }
        elseif ($localTag) { $tag = 'local' }
        else { $tag = 'absent' }
    }

    # Pull request
    $pr = '-'; $prNumber = ''; $prDraft = $false; $prState = ''; $prMerge = ''; $prBase = ''; $prHead = ''; $requests = @(); $requestsRead = $false
    if ($outside -and $hostName -eq 'github' -and $branch -ne '-' -and $branch -ne $default) {
        # The target's pull request merges in the target, not on this clone's default branch: name the newest, as
        # ship-plan takes it, by the target's name and its number.
        $pr = 'unknown'
        if ($requestsCall) {
            $requestsResult = Receive-Concurrent $requestsCall
            if ($null -ne $requestsResult.Value -and $requestsResult.ExitCode -eq 0) {
                try {
                    $items = @($requestsResult.Value | Out-String | ConvertFrom-Json -ErrorAction Stop)
                    $newest = @($items | Sort-Object { [long]$_.number } -Descending) | Select-Object -First 1
                    if ($newest) {
                        $prNumber = "$($newest.number)"; $prBase = "$($newest.base.ref)"
                        $prState = if ($newest.merged_at) { 'MERGED' } else { "$($newest.state)".ToUpperInvariant() }
                        $pr = "$target#$prNumber $prState"
                    }
                    else { $pr = '-' }
                }
                catch { $pr = 'unknown'; $prNumber = ''; $prState = ''; $prBase = '' }
            }
        }
    }
    elseif ($hostName -eq 'github' -and ($feedback -ne '-' -or ($branch -ne '-' -and $branch -ne $default))) {
        $pr = 'unknown'
        if ($requestsCall) {
            $requestsResult = Receive-Concurrent $requestsCall
            $json = $requestsResult.Value | Out-String
            if ($requestsResult.ExitCode -eq 0) {
                try {
                    $items = @($json | ConvertFrom-Json -ErrorAction Stop)
                    $requests = @(foreach ($item in $items) {
                        [pscustomobject]@{
                            Number = "$($item.number)"; Draft = [bool]$item.draft
                            State = if ($item.merged_at) { 'MERGED' } else { "$($item.state)".ToUpperInvariant() }
                            Merge = if ($item.merged_at) { "$($item.merge_commit_sha)" } else { '' }
                            Head = "$($item.head.sha)"; Base = "$($item.base.ref)"; Body = "$($item.body)"
                        }
                    })
                    $requestsRead = $true
                    $chosen = $null
                    if (-not $NoFetch) { Receive-RequestHead $requests $default }
                    foreach ($request in $requests) {
                        if ($request.State -eq 'MERGED' -and $request.Merge -and $request.Head -and (Test-RequestLanded $request.Merge $request.Head $default)) { $landed = 'yes'; $chosen = $request; break }
                    }
                    if (-not $chosen) {
                        # A push branch carries other plans' pull requests too: count only those that hold this plan's
                        # commits.
                        # A request closed without merging counts only when it holds this plan's commits, so one an
                        # earlier plan left on a branch of the same name names no pull request. Nor does a merged one
                        # an earlier plan left there.
                        $own = if ($feedback -eq '-') {
                            @($requests | Where-Object {
                                    ($_.State -ne 'MERGED' -or (Test-OwnMergedRequest $_.Merge $_.Head)) -and
                                    (($prBranch -eq $branch -and $_.State -ne 'CLOSED') -or (Test-PlanCommit $_.Head $default))
                                })
                        }
                        else { $requests }
                        if ($own.Count) { $chosen = $own[0] }
                    }
                    if ($chosen) {
                        $prNumber = $chosen.Number; $prDraft = $chosen.Draft; $prState = $chosen.State; $prMerge = $chosen.Merge; $prBase = $chosen.Base; $prHead = $chosen.Head
                        $pr = "$prNumber $prState"
                    }
                    else { $pr = '-' }
                }
                catch { $pr = 'unknown'; $prNumber = ''; $prState = ''; $prMerge = ''; $prBase = ''; $prHead = ''; $requests = @(); $requestsRead = $false }
            }
        }
    }
    $merge = if ($prState -eq 'MERGED' -and $prMerge) { $prMerge } else { '-' }

    # A merge can release as a higher version than the plan's Release: line, which the release takes past a version
    # another plan tagged first (the template's ADR-0081): report the tag on the merge commit as the release. While HEAD
    # holds commits that merge didn't take, the plan's Release: line is theirs.
    $laterTag = $false; $containingUnread = $false
    if ($landed -eq 'yes' -and $merge -ne '-' -and $release -ne '-' -and $hostName -ne 'none' -and $null -ne $originTags) {
        $mergeTag = Get-MergeTag $merge $originTagLines
        # A merge with no version tag of its own is released by the lowest version whose commit holds it (the
        # template's ADR-0963).
        if ($null -eq $mergeTag) {
            $containing = Get-ContainingTag $merge $originTagLines
            $mergeTag = $containing.Tag; $containingUnread = $containing.Unread -and $null -eq $containing.Tag
            $laterTag = $null -ne $containing.Tag
        }
        if ($null -ne $mergeTag -and $mergeTag -cne $release) {
            $release = $mergeTag; $tag = 'present'
            $releaseArgs = @('api', "repos/{owner}/{repo}/releases/tags/$release")
            # The call started for the plan's own Release: version answers the wrong question: drop its answer, so the
            # release check below asks again about $release.
            if ($releaseCall) { $null = Receive-Concurrent $releaseCall; $releaseCall = $null }
        }
    }

    # The changelog in this checkout and where the plan writes its entries, which the tag rule below reads.
    $changelogFormat = 'missing'
    $changelogFile = Join-Path $folder $policy['changelog']
    $changelogLines = @()
    if (Test-Path -LiteralPath $changelogFile -PathType Leaf) {
        $changelogLines = Read-Lines $changelogFile
        $changelogFormat = Get-ChangelogFormat $changelogLines
    }
    $changelogEntries = if ($changelogFormat -ne 'other' -and (Test-Path -LiteralPath (Join-Path $folder 'changelog.d/README.md') -PathType Leaf)) { 'files' } else { 'changelog' }

    # A version tag on a commit that neither is the plan's merge commit nor holds it, and doesn't hold HEAD either, such
    # as the commit of another plan that landed the same version first, is taken: the merge's own release was never
    # tagged.
    if ($containingUnread -and $releasePolicy -ne 'none') { $tag = 'unknown' }
    elseif ($merge -ne '-' -and $tag -eq 'present' -and -not $laterTag -and $null -ne $originTagLines) {
        $tagCommit = Get-TagCommit $release $originTagLines
        if ($tagCommit -and $tagCommit -ne $merge) {
            & git merge-base --is-ancestor $merge $tagCommit 2>$null
            $holdsMerge = $LASTEXITCODE
            & git merge-base --is-ancestor HEAD $tagCommit 2>$null
            $holdsHead = $LASTEXITCODE
            if ($holdsMerge -notin 0, 1 -or $holdsHead -notin 0, 1) { $tag = 'unknown' }
            elseif ($changelogEntries -eq 'files') { $tag = 'absent' }
            elseif ($holdsMerge -eq 1 -and $holdsHead -eq 1) { $tag = 'taken' }
        }
    }
    # While the pull requests can't be read, nothing says which commit the plan merged as, so only a tag whose commit
    # holds HEAD is known to be the plan's.
    if ($pr -eq 'unknown' -and $tag -eq 'present' -and $null -ne $originTagLines) {
        $tagCommit = Get-TagCommit $release $originTagLines
        if ($tagCommit) {
            & git merge-base --is-ancestor HEAD $tagCommit 2>$null
            if ($LASTEXITCODE) { $tag = 'unknown' }
        }
    }

    # Whether origin's copy of pr-branch can take this plan
    $prBranchState = '-'
    if ($prBranch -ne '-' -and $default -ne '-' -and $feedback -eq '-' -and $landed -ne 'yes' -and -not $outside) {
        $tip = (& git rev-parse -q --verify "refs/remotes/origin/${prBranch}^{commit}" 2>$null | Out-String).Trim()
        $tipOnDefault = $false
        if ($tip) { & git merge-base --is-ancestor $tip "origin/$default" 2>$null | Out-Null; $tipOnDefault = ($LASTEXITCODE -eq 0) }
        $openRequest = @($requests | Where-Object { $_.State -eq 'OPEN' }) | Select-Object -First 1
        if (-not $tip) { $prBranchState = 'new' }
        elseif (Test-PlanCommit $tip $default) { $prBranchState = 'ours' }
        elseif ($tipOnDefault) { $prBranchState = 'landed' }
        elseif ($hostName -eq 'github' -and -not $requestsRead) { $prBranchState = 'unknown' }
        elseif ($openRequest) { $prBranchState = "busy $($openRequest.Number)" }
        elseif (@($requests | Where-Object { $_.State -eq 'MERGED' -and $_.Head -eq $tip }).Count) { $prBranchState = 'landed' }
        else { $prBranchState = 'other' }
    }

    # The changelog's newest release
    $changelogVersion = '-'
    if ($changelogLines.Count) {
        $v = Get-ChangelogVersion $changelogLines
        if ($null -ne $v) {
            $prefix = if ("$release".StartsWith('v')) { 'v' } else { '' }
            $changelogVersion = "$prefix$($v.Major).$($v.Minor).$($v.Build)"
        }
    }
    # The version tags merged into HEAD, read once for the backfill and the pre-release check.
    $mergedTags = @(foreach ($t in @(& git tag --list --merged HEAD 2>$null)) { $tv = ConvertTo-PlanVersion "$t"; if ($null -ne $tv) { [pscustomobject]@{ Tag = "$t"; Version = $tv } } })
    $changelogBackfill = Get-ChangelogBackfill $changelogLines $mergedTags -Untracked:($policy['pre-release'] -eq 'untracked')
    $changelogDuplicates = Get-ChangelogDuplicate $changelogLines
    $versionFile = Get-VersionFileState (Join-Path $folder 'version.json') $release
    $unshippedApi = Get-UnshippedApi $folder $release
    # Pre-release: the Landing section says untracked, no stable version (1.0.0 or later) is tagged in HEAD's history,
    # and the plan's Release: version isn't stable. .template/Test-Readme.ps1's Test-Untracked reads only the first
    # part, for a library's ## Project block, so that block's wording stays as it was once the first stable tag exists.
    $preRelease = 'no'
    if ($policy['pre-release'] -eq 'untracked') {
        $stableTags = @($mergedTags | Where-Object { $_.Version.Major -ge 1 })
        $releaseVersion = ConvertTo-PlanVersion $release
        if ($stableTags.Count -eq 0 -and ($null -eq $releaseVersion -or $releaseVersion.Major -lt 1)) { $preRelease = 'yes' }
    }

    # The version origin's default branch is releasing before origin has its tag
    $tagNames = if ($null -ne $originTags) { $originTags } else { @(& git tag --list 2>$null) }
    $plannedVersions = @(); $plannedUnread = $false
    if ($mergedRequestsCall) {
        $mergedRequestsResult = Receive-Concurrent $mergedRequestsCall
        if ($mergedRequestsResult.ExitCode -ne 0) { $plannedUnread = $true }
        else {
            try { $plannedVersions = @(Get-PlannedVersion ($mergedRequestsResult.Value | Out-String) $default) }
            catch { $plannedUnread = $true }
        }
    }
    $releasingVersion = if ($default -ne '-') { Get-ReleasingVersion $default $policy['changelog'] $tagNames $plannedVersions } else { $null }
    $releasing = '-'
    if ($null -ne $releasingVersion) {
        $prefix = if (@($tagNames | Where-Object { "$_" -match '^[0-9]+\.[0-9]+\.[0-9]+\z' }).Count -and -not @($tagNames | Where-Object { "$_" -match '^v[0-9]+\.[0-9]+\.[0-9]+\z' }).Count) { '' } else { 'v' }
        $releasing = "$prefix$($releasingVersion.Major).$($releasingVersion.Minor).$($releasingVersion.Build)"
    }
    # A list of merged pull requests the script couldn't read may name a newer version than any it read.
    if ($plannedUnread) { $releasing = 'unknown' }

    # Version still free for the plan
    $renumber = '-'
    $planVersion = ConvertTo-PlanVersion $release
    if ($releasePolicy -ne 'none' -and $default -ne '-' -and $landed -ne 'yes' -and $release -ne '-' -and $null -eq $planVersion) { $renumber = 'invalid' }
    $earlierRequest = '-'
    if ($releasePolicy -ne 'none' -and $default -ne '-' -and $landed -ne 'yes' -and $null -ne $planVersion) {
        $earlier = if ($feedback -eq '-') { Get-EarlierRequest $requests $release $issueRefs $default } else { $null }
        $found = @()
        foreach ($tagName in $tagNames) {
            $v = ConvertTo-PlanVersion "$tagName"
            if ($null -ne $v) { $found += $v }
        }
        if ($null -ne $releasingVersion) { $found += $releasingVersion }
        if ($earlier) {
            $newest = @($found) + $planVersion | Sort-Object | Select-Object -Last 1
            $prefix = if ($release.StartsWith('v')) { 'v' } else { '' }
            $earlierRequest = "$($earlier.Number) $prefix$($newest.Major).$($newest.Minor).$($newest.Build + 1)"
        }
        # The requests couldn't be read, so the release of this version may be the plan's own: renumber stays -.
        elseif ($feedback -eq '-' -and $pr -ceq 'unknown') { $earlierRequest = 'unknown' }
        elseif ($found.Count -gt 0) {
            $newest = $found | Sort-Object | Select-Object -Last 1
            if ($newest -ge $planVersion) {
                $raised = if ($planVersion.Build -gt 0) { [version]::new($newest.Major, $newest.Minor, $newest.Build + 1) }
                elseif ($planVersion.Minor -gt 0) { [version]::new($newest.Major, $newest.Minor + 1, 0) }
                else { [version]::new($newest.Major + 1, 0, 0) }
                $prefix = if ($release.StartsWith('v')) { 'v' } else { '' }
                $renumber = "$prefix$($raised.Major).$($raised.Minor).$($raised.Build)"
            }
        }
    }

    # Files that conflict with the default branch
    $conflicts = '-'
    if ($default -ne '-' -and $branch -ne $default -and $landed -eq 'no' -and $feedback -eq '-') { $conflicts = if ($behind -eq '0') { 'none' } else { Get-Conflicts $default } }
    $decisionRenumber = '-'
    if ($default -ne '-' -and $branch -ne $default -and $landed -eq 'no' -and $feedback -eq '-') { $decisionRenumber = if ($behind -eq '0') { 'none' } else { Get-DecisionRenumber $default } }
    $rerender = '-'
    if ($default -ne '-' -and $branch -ne $default -and $landed -eq 'no' -and $feedback -eq '-') { $rerender = if ($behind -eq '0') { 'none' } else { Get-AnswersRerender $default } }
    $protectedPaths = '-'
    if ($default -ne '-' -and $branch -ne $default -and $landed -eq 'no' -and $feedback -eq '-') { $protectedPaths = Get-ProtectedPaths $default }

    # Release published on the host
    $published = '-'
    $releaseResult = if ($releaseCall) { Receive-Concurrent $releaseCall } else { $null }
    if ($releasePolicy -eq 'tag+release' -and $tag -eq 'present') {
        $published = 'unknown'
        if ($hasCli) {
            if (-not $releaseResult) { $releaseResult = Receive-Concurrent (Start-Concurrent $folder 'gh' $releaseArgs) }
            $published = if ($releaseResult.ExitCode -eq 0) { 'yes' } else { 'no' }
        }
    }

    # State of the linked issue
    $issueState = '-'; $issueStates = '-'; $ownIssueOpen = $false
    if ($issue -ne '-') {
        $refs = $issueRefs
        $states = @(foreach ($call in $issueCalls) { if ($call) { (Receive-Concurrent $call).Value } else { 'LEFT-OUT' } })
        $planned = @($states | Where-Object { $_ -ne 'LEFT-OUT' })
        $issueStates = @(for ($i = 0; $i -lt $refs.Count; $i++) { "$($refs[$i])=$($states[$i])" }) -join ' '
        # An outside plan's pull request closes the target's issues; ship-plan closes only this repository's.
        $ownIssueOpen = @(for ($i = 0; $i -lt $refs.Count; $i++) { if ($refs[$i] -cmatch '^#[0-9]+\z' -and $states[$i] -eq 'OPEN') { $refs[$i] } }).Count -gt 0
        $issueState = if (-not $planned.Count) { '-' } elseif ($planned -contains 'OPEN') { 'OPEN' } elseif (@($planned | Where-Object { $_ -ne 'CLOSED' }).Count -eq 0) { 'CLOSED' } else { 'unknown' }
    }

    # A file the planner wrote for a step to commit, which the plan names on its Planner files line, is no uncommitted
    # change while it is untracked.
    $plannerFiles = @(Get-PlannerFile (Join-Path $folder 'PLAN.md'))
    $status = @(& git -c core.quotePath=false status --porcelain --untracked-files=all 2>$null | Where-Object { "$_" -and -not ("$_".StartsWith('?? ') -and $plannerFiles -ccontains "$_".Substring(3)) })
    $dirty = if ($status.Count) { 'yes' } else { 'no' }

    # Other plan worktrees
    $others = @()
    $analysisList = @()
    foreach ($line in (& git worktree list --porcelain 2>$null)) {
        if ("$line" -match '^worktree (.+)$') {
            $wtPath = $Matches[1] -replace '\\', '/'
            if ($wtPath -match '/\.claude/worktrees/([^/]+)$') {
                $name = $Matches[1]
                $wtPlan = Join-Path $wtPath 'PLAN.md'
                if ($name -ne $worktree) {
                    if (Test-Path -LiteralPath $wtPlan) {
                        $title = '-'
                        foreach ($l in (Read-Lines $wtPlan)) { if ($l -match '^# Plan:\s*(.+)$') { $title = $Matches[1].Trim(); break } }
                        $others += "$name=$title"
                    }
                    elseif (Test-Path -LiteralPath $wtPath) {
                        $title = $null
                        $wtAnalysis = Join-Path $wtPath 'ANALYSIS.md'
                        if (Test-Path -LiteralPath $wtAnalysis) {
                            $title = '-'
                            foreach ($l in (Read-Lines $wtAnalysis)) { if ($l -match '^#\s+(?:Analysis:\s*)?(.+)$') { $title = $Matches[1].Trim(); break } }
                        }
                        if (-not $title -or $title -eq '-') {
                            $subject = (& git -C $wtPath log -1 --format=%s 2>$null | Out-String).Trim()
                            if ($subject -match '^Record decision: (.+)$') { $title = $Matches[1].Trim() }
                        }
                        if ($title) { $analysisList += "$name=$title" }
                    }
                }
            }
        }
    }
    $plans = if ($others) { $others -join '; ' } else { '-' }
    $analysisSorted = @($analysisList | Sort-Object)
    $analyses = if ($analysisSorted) { $analysisSorted -join '; ' } else { '-' }

    # Next command
    $next = $null
    if ($dirty -eq 'yes') { $next = 'none uncommitted changes: commit or discard them first' }
    elseif ($plan -ne '-') {
        if ($feedback -ne '-' -and $prState -in 'MERGED', 'CLOSED') { $next = "none pull request #$feedback is $($prState.ToLowerInvariant()): address-feedback $feedback discards this run" }
        elseif ($escalated.Count -or $failed.Count) {
            $lowest = ($escalated + $failed | ForEach-Object { [int]$_ } | Sort-Object | Select-Object -First 1)
            $next = "replan-step $lowest"
        }
        elseif ($open -gt 0) { $next = 'orchestrate-plan' }
        elseif ($total -eq 0) { $next = 'none the plan has no steps' }
        elseif ($reviewed -ne 'current' -and ($landed -ne 'yes' -or $feedback -ne '-')) { $next = 'review-plan-diff' }
        elseif ($feedback -ne '-') { $next = "address-feedback $feedback" }
        elseif ($target -ne '-') {
            # An outside plan lands through its pull request into the target: ship-plan opens it, reports on it and,
            # once it merges, closes this repository's issues and files the follow-ups. unknown finishes nothing.
            if ($landed -ne 'yes') { $next = 'none the branch holds a commit that is not an empty Plan: or Re-plan step commit, which an outside plan never lands' }
            elseif ($prState -eq 'MERGED' -and ($ownIssueOpen -or ($policy['follow-ups'] -ne 'none' -and $unfiled -gt 0))) { $next = 'ship-plan' }
            elseif ($prState -in 'MERGED', 'CLOSED') { $next = 'finish-plan' }
            else { $next = 'ship-plan' }
        }
        elseif ($landed -ne 'yes') {
            if ($hostName -eq 'none') { $next = 'none no origin remote to land on' }
            elseif ($prState -eq 'OPEN' -and ($renumber -ne '-' -or $conflicts -notin '-', 'none', 'unknown' -or $decisionRenumber -notin '-', 'none', 'unknown' -or $rerender -notin '-', 'none', 'unknown')) { $next = 'ship-plan' }
            elseif ($prState -eq 'OPEN') {
                # Commits the pull request lacks, such as a fix step reviewed after the last push, are ship-plan's to
                # push, so the plan never waits for a merge that would leave them out.
                $unpushed = if ($prHead) { "$(& git rev-list --count "$prHead..HEAD" 2>$null)".Trim() } else { '' }
                $next = if ($unpushed -cnotmatch '^[0-9]+\z') { "none Git can't tell whether pull request #$prNumber holds this branch's commits: run git fetch origin, then this command again" }
                elseif ([int]$unpushed) { 'ship-plan' }
                elseif ($prDraft) { "wait pull request #$prNumber is an open draft: run ship-plan, which asks for its review and watches it, and again once it merges" }
                else { "wait pull request #$prNumber is open: run ship-plan again once it merges" }
            }
            elseif ($prState -eq 'MERGED' -and $integrate -eq 'direct') { $next = 'ship-plan' }
            elseif ($prState -eq 'MERGED' -and $prBase -and $prBase -ne $default) { $next = "none pull request #$prNumber merged into $prBase, not ${default}: this branch lands once $prBase reaches $default; run ship-plan again then" }
            else { $next = 'ship-plan' }
        }
        elseif ($tag -eq 'taken') { $next = "none $release names a commit that holds neither this plan's merge $merge nor its HEAD: another plan landed that version first, so this merge's release was never tagged; a person releases it under the next free version" }
        elseif (($releasePolicy -ne 'none' -and $release -ne '-' -and $tag -ne 'present') -or $published -eq 'no' -or $issueState -eq 'OPEN' -or ($policy['follow-ups'] -ne 'none' -and $unfiled -gt 0)) { $next = 'ship-plan' }
        else { $next = 'finish-plan' }
    }
    elseif ($planFound) { $next = 'none PLAN.md has no "# Plan: <title>" line: make it the first line' }
    else {
        # A worktree made from the default branch has landed nothing before its plan is written: finish only a branch
        # that moved since it was created, or, where Git keeps no reflog for it, whose pull request merged.
        $moved = if ($branch -ne '-' -and $branch -ne $default -and $landed -eq 'yes') { Test-BranchMoved $branch } else { $false }
        if ($moved -or ($null -eq $moved -and $prState -eq 'MERGED')) { $next = 'finish-plan' }
        elseif ($plans -ne '-' -or $analyses -ne '-') {
            $parts = @()
            if ($plans -ne '-') { $parts += "open plans: $(($others | ForEach-Object { ($_ -split '=', 2)[0] }) -join ', ')" }
            if ($analyses -ne '-') { $parts += "open analyses: $(($analysisSorted | ForEach-Object { ($_ -split '=', 2)[0] }) -join ', ')" }
            $next = "none no plan in this folder; $($parts -join '; ')"
        }
        else { $next = 'none no plan in this folder' }
    }

    if ($ProtectedPathsList) {
        if ($protectedPaths -eq 'unknown') { [Console]::Error.WriteLine("protected-paths is unknown: Git can't say which files the branch changes."); exit 1 }
        if ($protectedPaths -in '-', 'none') { '- none'; return }
        foreach ($entry in $protectedPaths -split ', ') {
            if ($entry -cmatch '^(.+) \(regenerated\)\z') { "- ``$($Matches[1])`` (regenerated)" } else { "- ``$entry``" }
        }
        return
    }
    Write-Output "folder: $folder"
    Write-Output "worktree: $worktree"
    Write-Output "branch: $branch"
    Write-Output "push-branch: $pushBranch"
    Write-Output "pr-branch: $prBranch"
    Write-Output "default: $default"
    Write-Output "host: $hostName"
    Write-Output "plan: $plan"
    Write-Output "issue: $issue"
    Write-Output "refs: $related"
    Write-Output "target: $target"
    Write-Output "feedback: $feedback"
    Write-Output "release: $release"
    Write-Output "steps: $steps"
    Write-Output "reviewed: $reviewed"
    Write-Output "landing: $landing"
    Write-Output "in-pre-release: $preRelease"
    Write-Output "protected: $protected"
    Write-Output "protected-paths: $protectedPaths"
    Write-Output "ahead: $ahead"
    Write-Output "behind: $behind"
    Write-Output "landed: $landed"
    Write-Output "pr: $pr"
    Write-Output "pr-branch-state: $prBranchState"
    Write-Output "merge: $merge"
    Write-Output "tag: $tag"
    Write-Output "renumber: $renumber"
    Write-Output "earlier-request: $earlierRequest"
    Write-Output "releasing: $releasing"
    Write-Output "conflicts: $conflicts"
    Write-Output "decision-renumber: $decisionRenumber"
    Write-Output "rerender: $rerender"
    Write-Output "changelog-format: $changelogFormat"
    Write-Output "changelog-version: $changelogVersion"
    Write-Output "changelog-backfill: $changelogBackfill"
    Write-Output "changelog-duplicates: $changelogDuplicates"
    Write-Output "changelog-entries: $changelogEntries"
    Write-Output "version-file: $versionFile"
    Write-Output "unshipped-api: $unshippedApi"
    Write-Output "published: $published"
    Write-Output "issue-state: $issueState"
    Write-Output "issue-states: $issueStates"
    Write-Output "unfiled: $unfiled"
    Write-Output "dirty: $dirty"
    Write-Output "plans: $plans"
    Write-Output "analyses: $analyses"
    Write-Output "next: $next"
}
finally {
    # Every call is received on the way to the output, so a call left here means the script stopped with an error.
    # Nothing reads its answer then: stop it instead of waiting for it, and ignore its own error, which the script's
    # error already outranks.
    foreach ($call in $concurrentCalls) {
        if ($call.Done) { continue }
        $call.Done = $true
        try { $call.Shell.Stop() } catch { $null = $_ }
        Close-Concurrent $call
    }
    Pop-Location
}
