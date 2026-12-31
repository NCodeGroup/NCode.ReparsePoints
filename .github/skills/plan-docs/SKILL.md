---
name: plan-docs
description: "Plan documentation that the executor model can write"
---
This command is in parts. Read this file whole first, then each part the list below names, whole, from the `references/` folder beside this file, when its case applies and before you act on that case:

- `references/new-worktree.md`: when you set up the worktree
- `references/worktree-base.md`: before you read any code, and again right before you write `PLAN.md`
- `references/plan-format-1.md`: before you write `PLAN.md`
- `references/plan-format-2.md`: before you write `PLAN.md`
- `references/plan-format-2-2.md`: before you write `PLAN.md`
- `references/plan-format-3.md`: before you write `PLAN.md`
- `references/plan-format-3-2.md`: before you write `PLAN.md`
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

Once the worktree exists and the first sync below has run, compare this command's own files in it, the command file and each part its list of parts names, at the same paths under the worktree, with the copies you read so far, such as with `git diff --no-index --quiet -- <copy you read> <worktree copy>`. When any differ, read the worktree's copies again, whole, follow them from then on, and say in your reply that the session's copy differed.

The text of this section is in `references/worktree-base.md`: read that part before you read any code, and again right before you write `PLAN.md`.

`PLAN.md` stays untracked in the worktree and is never committed or pushed. After writing it, unless the task says to make no `Plan:` commit, as `/address-feedback` does, run `git commit --allow-empty -m "Plan: <the plan's title>"` in `<plan folder>`. When the worktree's branch already holds commits that aren't on the default branch, such as a `Record decision:` commit an analysis made there, list them under Context for the executor, so the review counts them as the plan's work. End your reply with the worktree's name, folder and branch, and how to continue: `/orchestrate-plan <name>` from a session in the main checkout, or `/orchestrate-plan` from a session opened in `<plan folder>`, such as `copilot` started there or a VS Code window on that folder.

## Task

Plan documentation for:

the request given after the command name

1. Identify the audience and what they need to accomplish with the documentation.
2. Read the code being documented, so every fact in the plan is accurate: names, defaults, options, error behavior, examples that run.
3. List each document or section to write or update, and give the facts it must contain under `## Facts`, in a block of its own, as the plan format says. The executor writes the prose; you supply the facts. For a decision record, and for a text whose wording carries a decision or whose every statement the request asks to be checked, give the text whole in its step instead, as the plan format says of a text the plan fixes, and keep under `## Facts` each fact it rests on, with its source and the date you read it, so the review checks the text against them; each step's check then looks for every fact's names and numbers.
4. Estimate the plan's length now, before you write or run any sample or step text: the number of documents, the facts each needs and each text the plan would give whole. When the estimate's low end passes the limit the plan format sets on `PLAN.md`, 65,000 characters, stop as it says for a plan that would be longer, naming the split. Point at an existing document whose structure and tone to follow.
5. Make each Done-when objective: the file exists, it contains the required headings (`Select-String`), links resolve, or the docs build passes.
6. When the plan changes how pages present their text and not what they say, such as a documentation site's layout, components or Markdown structure, give every step that changes pages a Done-when that proves their words are unchanged from the plan's base commit: the commit `git rev-parse HEAD` prints while you plan, written into the command as a literal hash. The command reads each page the step changes, at that commit with `git show <base>:<path>` and in the working tree, removes from both what the step may change, such as labels, Markdown emphasis, list markers, whitespace and case, and compares what is left; it compares component tags, such as each evidence mark, separately, as sorted lists. A step that drops, adds or moves a word then fails. When several steps need the comparison, the first step adds it to the repository as a script, written in the first language ADR-0021 in `docs/decisions/project-template/` lists that fits, and each Done-when runs it with that step's pages.
7. When the documents are decision records whose options need research, do that research while you plan, and any experiment the choice needs, such as running the programs under each candidate: write each fact under `## Facts`, with its source and the date you read it, and each experiment's method, setup and result there too, so each record, which you give whole, rests on those facts and adds no claim of its own.
8. When the plan's records link each other forward, such as a record that cites one a later step writes, each step's check leaves out the links to records the plan writes later, and a last check-only step, `- Files: none`, follows every link once all the records exist.
9. Sweep once for what the change makes stale, and plan the edit of each place found: For each file or behavior the change removes or alters, search the accepted decision records, and every table, row and paragraph of the repository's documents that describes it, such as with `git grep` for its name and for the words the documents use for it. A change that contradicts an accepted record amends it: a new record with its `Amends:` line and the sentence of its decision that says what changes, `amended by` on the old record's status line, and the index row of both. A change that vendors a third-party file brings the license statement and each list of what is vendored up to date.

The text of this section is in `references/plan-format-1.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-2-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-3.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-3-2.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-4.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-5.md`: read that part before you write `PLAN.md`.
The text of this section is in `references/plan-format-6.md`: read that part before you write `PLAN.md`.

The text of this section is in `references/plan-format-7.md`: read that part before you write `PLAN.md`.

The text of this section is in `references/plan-format-8.md`: read that part before you write `PLAN.md`.

The text of this section is in `references/plan-format-9.md`: read that part when the request names an issue.

The text of this section is in `references/plan-format-10.md`: read that part once you have written `PLAN.md`.

The text of this section is in `references/plan-format-11.md`: read that part once you have written `PLAN.md`, and whenever a `gh` command fails because GitHub's GraphQL API is refused.

The text of this section is in `references/template-feedback.md`: read that part before your final reply.
