---
name: plan-feature
description: "Plan a new feature for the executor model to build"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/new-worktree.md`: when you set up the worktree
- `references/plan-format-1.md`: before you write `PLAN.md`
- `references/plan-format-2.md`: before you write `PLAN.md`
- `references/plan-format-3.md`: before you write `PLAN.md`
- `references/plan-format-4.md`: before you write `PLAN.md`
- `references/plan-format-5.md`: before you write `PLAN.md`
- `references/plan-format-6.md`: before you write `PLAN.md`
- `references/plan-format-7.md`: before you write `PLAN.md`
- `references/plan-format-8.md`: before you write `PLAN.md`
- `references/plan-format-9.md`: when the request names an issue
- `references/plan-format-10.md`: once you have written `PLAN.md`
- `references/plan-format-11.md`: once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused
- `references/template-feedback.md`: before your final reply

## Plan in a worktree of its own

Each plan lives in its own git worktree, so several Copilot sessions, or Copilot and Claude Code sessions, can plan and execute different plans in one clone at once, and the main checkout stays as it is. Executing, re-planning and reviewing this plan later happen in the same worktree. When the task names the plan's folder and says this section is done, as `/run-issues` and `/address-feedback` do, that folder is `<plan folder>`: skip items 1 to 3. Otherwise, when the request names an issue, first read it and make the check that `## When the Request Names an Issue` gives for a sub-issue of an epic: that check reads no code, and a story a `/run-epic` run holds gets no worktree. Then set the worktree up before you read any code, so your research matches the code the executor will change:

The text of this section is in `references/new-worktree.md`: read that part when you set up the worktree.

**Set up the checkout.** A worktree is a fresh checkout, without ignored files such as installed dependencies. If the build or test command needs a setup step first, such as `npm ci`, run it in the worktree and, in a plan, list it under Context for the executor. A worktree lies inside the main checkout, so a tool that looks in the folders above a file for its config can reach the main checkout's, such as Vite looking for the `tsconfig.json` that covers a file, and resolves the packages that config names, such as its `extends`, from the main checkout's `node_modules`, never the worktree's: without them the build fails, such as with `Tsconfig not found astro/tsconfigs/strict`. So when the setup step installs Node.js packages, such as `npm ci`, `pnpm install`, `yarn install` or `bun install`, and the main checkout, the folder that the first `worktree` line of `git worktree list --porcelain` names, is not the worktree and has a `package.json` but no `node_modules` folder, run the same command there too, with the main checkout as its working folder. It adds only ignored files and changes nothing Git tracks; never touch a `node_modules` folder the main checkout already has. When the install fails, go on, and say so in your reply with its error. In a plan, say under Context for the executor that the main checkout's packages were installed, and why. The same walk up reaches the main checkout's `node_modules` for any package the worktree's own lacks, such as one pnpm doesn't hoist to the root, so a build or test that passes in the worktree can fail in CI, such as with `Cannot find module`, when the main checkout's packages were installed another way: by another package manager, from another lock file or on another branch. So a plan that changes the package manager, a lock file or the Node.js dependencies gets a step, after the steps that change them and before its changelog step, or, in a plan with none, after the last step that changes a file, that changes no file (`- Files: none`) and whose Done-when proves them outside the main checkout: it clones the plan's branch into a new folder under the folder `[IO.Path]::GetTempPath()` names, with `git clone --quiet --branch <plan branch> <main checkout> <folder>`, where `<main checkout>` is `Split-Path -Parent (git rev-parse --path-format=absolute --git-common-dir)`, with one `Split-Path`, never the formula for a sibling repository, whose two name the folder that holds the main checkout, runs the install, the build and the tests there, and deletes the folder. Those tests are the ones the plan adds or changes and each test folder or project that reads a changed dependency, never the project's full test command when that runs past the Done-when's time limit. Name that step under Gotchas, with how long its commands run and which tests it runs.

From here on, `<plan folder>` is the repository root: read, write and run commands only there, never in the main checkout, except the install **Set up the checkout** runs there. A Copilot session can't change the folder its shell starts in, so start every command with `Set-Location -LiteralPath '<plan folder>';`, give file tools absolute paths under `<plan folder>`, and search with `git -C '<plan folder>' grep` or by path, because a workspace search skips the ignored `.claude/worktrees/`. The commands here are PowerShell 7. Where the session's shell is bash, start with `cd '<plan folder>' &&` instead, run a plain `git`, `gh`, `node` or `pwsh -File` command as it is, and any other from a new `.ps1` file in the temporary folder, `pwsh -NoProfile -File <file>`. `Set-Location` moves PowerShell's location, not the process's current folder, which stays where the session started, such as the main checkout. A .NET method, such as `[IO.File]::ReadAllText`, `[IO.File]::WriteAllText`, `[IO.Directory]::GetFiles` or `[IO.Path]::GetFullPath`, resolves a relative path against the process's folder, so a script that passes it one reads or writes the main checkout instead. Never pass a relative path to a .NET method: use PowerShell's own commands, such as `Get-Content -LiteralPath`, `Set-Content -LiteralPath` and `Get-ChildItem`, or make the path absolute first, with `Join-Path (Get-Location) <path>` or `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath('<path>')`. A rewrite of a file keeps its line endings, such as the LF of `PLAN.md`: edit it with your edit tool, or write one string whose lines are joined with a line feed, `[char]10`, with `Set-Content -NoNewline`, never its lines read with `Get-Content` and written back with `Set-Content`, which joins them with the platform's newline, CRLF on Windows. When you delegate to a subagent, give it `<plan folder>` and these rules, and tell it to work only there.

Once the worktree exists, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

Before you read any code, and again right before you write `PLAN.md`, bring the plan's branch up to the default branch when it holds no commit of its own, so the research, the `Release:` version and every step's text start from the default branch as it is now, also when another plan lands while you plan. In a clone without `origin`, skip this. A plan with a `Pull request:` line, an `/address-feedback` run's, skips this paragraph too: its branch holds commits of its own, so nothing here could move it. Run `git fetch origin`, and when it fails, stop and say so, naming the command. `<default>` is the branch `git symbolic-ref --short refs/remotes/origin/HEAD` prints, such as `origin/main`; when that command fails, run `git remote set-head origin --auto` and run it once more, and when that fails too, stop and say so, naming the command. When `git rev-list --count <default>..HEAD` prints 0 and `git rev-list --count HEAD..<default>` prints more than 0, run `git merge --ff-only <default>`, and when you had already read code, read again each file the plan reads or edits that `git diff --name-only "HEAD@{1}" HEAD` lists. When a `git rev-list`, the `git merge --ff-only` or that `git diff` fails, stop and say so, naming the command: a read that fails never counts as a count of 0 or as no changed file. A branch that holds a commit of its own, such as a `Record decision:` commit, stays as it is: `ship-plan` merges the default branch in when it must. Make the same check a last time once the dry run has passed, right before the `Plan:` commit and any snapshot: when it moves the branch, read again each file the plan reads or edits that `git diff --name-only "HEAD@{1}" HEAD` lists, correct each step that names one, check against the branch as it now is each step and decision that names a version, a lock file, a release or a record's number, and the `Release:` line, since another pull request can have taken the same release, replace each literal hash of the plan's old base commit, in every Done-when and under Decisions, with the one `git rev-parse HEAD` now prints, and run the dry run again for those steps and for each step that holds such a hash, before you commit and post.

`PLAN.md` stays untracked in the worktree and is never committed or pushed. After writing it, unless the task says to make no `Plan:` commit, as `/address-feedback` does, run `git commit --allow-empty -m "Plan: <the plan's title>"` in `<plan folder>`. When the worktree's branch already holds commits that aren't on the default branch, such as a `Record decision:` commit an analysis made there, list them under Context for the executor, so the review counts them as the plan's work. End your reply with the worktree's name, folder and branch, and how to continue: `/orchestrate-plan <name>` from a session in the main checkout, or `/orchestrate-plan` from a session opened in `<plan folder>`, such as `copilot` started there or a VS Code window on that folder.

## Task

Plan this feature for a smaller model to implement:

the request given after the command name

Research first, then design:

1. Read the code paths the feature touches, end to end. Find the closest existing feature and use it as the template.
2. List the inputs, outputs, error cases and edge cases. Check how similar code handles validation, errors, logging and configuration.
3. Choose the design. Where real alternatives exist, pick one and record why under Decisions. A web frontend, such as an application, a page a release ships or a documentation site, is built on the stack ADR-0095 in `docs/decisions/project-template/` names for its kind, never one chosen for this plan.
4. Identify what could break: callers of changed functions, stored or serialized formats, public APIs, migrations, performance.
5. Decide how each part is verified — unit tests first, then an integration or end-to-end check if the project has them. Tooling the later steps use is a part too: plan it as an early step of its own, with tests of its own, before the first step that uses it.
6. If a requirement is ambiguous in a way that changes the design, ask me before writing the plan.
7. Sweep once for what the change makes stale, and plan the edit of each place found: For each file or behavior the change removes or alters, search the accepted decision records, and every table, row and paragraph of the repository's documents that describes it, such as with `git grep` for its name and for the words the documents use for it. A change that contradicts an accepted record amends it: a new record with its `Amends:` line and the sentence of its decision that says what changes, `amended by` on the old record's status line, and the index row of both. A change that vendors a third-party file brings the license statement and each list of what is vendored up to date.

The text of this section is in `references/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-5.md`: read that part before you write `PLAN.md`.

The text of this section is in `references/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `references/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `references/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `references/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `references/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `references/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
