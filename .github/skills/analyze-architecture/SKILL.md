---
name: analyze-architecture
description: "Deep analysis of a codebase or subsystem, written to ANALYSIS.md"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/new-worktree.md`: when you set up the worktree
- `references/template-feedback.md`: before your final reply

## Analyze in a worktree of its own

An analysis or a decision record lives in its own git worktree, as a plan does, so several Copilot sessions, or Copilot and Claude Code sessions, can work in one clone at once, and the main checkout stays as it is. A plan made from it later goes in the same worktree. Set the worktree up before you read any code:

The text of this section is in `references/new-worktree.md`: read that part when you set up the worktree.
4. A worktree is a fresh checkout, without ignored files such as installed dependencies. If the build or test command needs a setup step first, such as `npm ci`, run it in the worktree and, in a plan, list it under Context for the executor. A worktree lies inside the main checkout, so a tool that looks in the folders above a file for its config can reach the main checkout's, such as Vite looking for the `tsconfig.json` that covers a file, and resolves the packages that config names, such as its `extends`, from the main checkout's `node_modules`, never the worktree's: without them the build fails, such as with `Tsconfig not found astro/tsconfigs/strict`. So when the setup step installs Node.js packages, such as `npm ci`, `pnpm install`, `yarn install` or `bun install`, and the main checkout, the folder that the first `worktree` line of `git worktree list --porcelain` names, is not the worktree and has a `package.json` but no `node_modules` folder, run the same command there too, with the main checkout as its working folder. It adds only ignored files and changes nothing Git tracks; never touch a `node_modules` folder the main checkout already has. When the install fails, go on, and say so in your reply with its error. In a plan, say under Context for the executor that the main checkout's packages were installed, and why. The same walk up reaches the main checkout's `node_modules` for any package the worktree's own lacks, such as one pnpm doesn't hoist to the root, so a build or test that passes in the worktree can fail in CI, such as with `Cannot find module`, when the main checkout's packages were installed another way: by another package manager, from another lock file or on another branch. So a plan that changes the package manager, a lock file or the Node.js dependencies gets a step, after the steps that change them and before its changelog step, that changes no file (`- Files: none`) and whose Done-when proves them outside the main checkout: it clones the plan's branch into a new folder under the folder `[IO.Path]::GetTempPath()` names, with `git clone --quiet --branch <plan branch> <main checkout> <folder>`, where `<main checkout>` is `Split-Path -Parent (git rev-parse --path-format=absolute --git-common-dir)`, with one `Split-Path`, never the formula for a sibling repository, whose two name the folder that holds the main checkout, runs the install, the build and the tests there, and deletes the folder. Those tests are the ones the plan adds or changes and each test folder or project that reads a changed dependency, never the project's full test command when that runs past the Done-when's time limit. Name that step under Gotchas, with how long its commands run and which tests it runs.

From here on, `<plan folder>` is the repository root: read, write and run commands only there, never in the main checkout, except the install item 4 runs there. A Copilot session can't change the folder its shell starts in, so start every command with `Set-Location -LiteralPath '<plan folder>';`, give file tools absolute paths under `<plan folder>`, and search with `git -C '<plan folder>' grep` or by path, because a workspace search skips the ignored `.claude/worktrees/`. `Set-Location` moves PowerShell's location, not the process's current folder, which stays where the session started, such as the main checkout. A .NET method, such as `[IO.File]::ReadAllText`, `[IO.File]::WriteAllText`, `[IO.Directory]::GetFiles` or `[IO.Path]::GetFullPath`, resolves a relative path against the process's folder, so a script that passes it one reads or writes the main checkout instead. Never pass a relative path to a .NET method: use PowerShell's own commands, such as `Get-Content -LiteralPath`, `Set-Content -LiteralPath` and `Get-ChildItem`, or make the path absolute first, with `Join-Path (Get-Location) <path>` or `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath('<path>')`. A rewrite of a file keeps its line endings, such as the LF of `PLAN.md`: edit it with your edit tool, or write one string whose lines are joined with a line feed, `[char]10`, with `Set-Content -NoNewline`, never its lines read with `Get-Content` and written back with `Set-Content`, which joins them with the platform's newline, CRLF on Windows. When you delegate to a subagent, give it `<plan folder>` and these rules, and tell it to work only there.

Before you write `ANALYSIS.md`, when `git check-ignore -q ANALYSIS.md` exits non-zero, append the line `ANALYSIS.md` to `info/exclude` in the folder that `git rev-parse --path-format=absolute --git-common-dir` prints. `ANALYSIS.md` stays untracked in the worktree, like `PLAN.md`, and is never committed or pushed. When you write a decision record, commit it and its index row in the worktree, with the status line and index row of each record it supersedes or amends, staging only those files, with `git commit -m "Record decision: <title>"`: it lands with the plan made there. End your reply with the worktree's name, folder and branch, and how to go on: a planning command, such as `/plan-feature`, from a session opened in `<plan folder>`, such as `copilot` started there or a VS Code window on that folder, plans in the same worktree; `/continue-plan` lists it; and `/finish-plan <name>`, from a session in the main checkout, removes it once you no longer need it.

## Task

Analyze the following and write your findings to `ANALYSIS.md` in the repository root. Change no other file.

the request given after the command name

Work like a senior engineer joining the project:

1. Read the entry points, core modules and the code paths relevant to the question. Read code instead of guessing from names.
2. Explain how it works: components, responsibilities, data flow and key types. Back every claim with a file and symbol reference.
3. Identify strengths, weaknesses, risks and technical debt, each with evidence and an estimate of impact.
4. Separate facts verified in code from inferences. Label the inferences.
5. Rank recommendations by value for effort. For each one worth doing, add a one-line follow-up request naming the template to use, for example `plan-refactor: split OrderService into …`.

Structure `ANALYSIS.md` as: a `# Analysis: <title>` heading, then Summary (five lines), How it works, Findings (table: finding, evidence, impact), Recommendations, Open questions.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
