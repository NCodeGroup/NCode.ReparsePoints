# 0907. A split skill's files keep within a read limit, and a split proves its text unchanged

- **Status:** Accepted (amended by 0942, 0953 and 0971)
- **Date:** 2026-12-11
- **Amends:** 0902

## Context

[ADR-0906](0906-a-shipped-skill-longer-than-one-read-is-split-into-parts-in-its-own-folder.md) splits a Copilot skill
longer than one read into its `SKILL.md` entry and parts in its `references/` folder. This record sets the size each of
those files keeps within, how a skill no plan has split yet is held, what shows that a split kept the command's text,
and whether long lines are wrapped.

A Copilot session's file-view tool, tried 2026-12-11 on files of known size: an ASCII file of 20,470 bytes came back
whole, while files of 20,490 and 21,000 bytes were refused as too large to read at once; a file of 12,000 characters,
nearly all of them `é`, which UTF-8 encodes in 23,157 bytes, was refused too. So the tool counts UTF-8 bytes and cuts a
whole read at about 20,480 bytes, 20 KB. A read of lines 200 to 250 of `plan-issue`'s 141,601-byte skill returned lines
200 to 227, 19,578 bytes, and said to go on at line 228, which would have made 21,217: a ranged read returns whole lines
up to about 20 KB. Claude Code's Read tool returns up to 25,000 tokens a call
([Claude Code documentation](https://code.claude.com/docs/en/tools-reference), read 2026-12-11).

[ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md) decision 12 gives each rendered
file a size budget in characters, kept in `tests/command-size-budgets.json` and checked by `tests/node/command-size.mjs`
in the project template's repository, which counts a JavaScript string's length and walks each skill's folder with its
subfolders, so a part gets a budget of its own. A budget stops a file from growing; it doesn't bring one within a read.

Of the 31 rendered skills, 28 are over 16,000 bytes and 26 over 20,000; within 16,000 are `execute-step` (7,166),
`review-code` (9,299) and `audit-conventions` (10,510) (measured 2026-12-11). Dividing each skill by the limit, rounded
up, the 31 skills take at least 177 files at 12,000 bytes, 137 at 16,000 and 114 at 20,000; parts cut at headings take
more. The longest line of any rendered skill is 11,024 bytes, in `ship-plan`; the commands' sources keep each paragraph
on one line.

ADR-0902 decision 1 names a change's evidence: an eval that fails on the text before it and passes after, or a
scorecard signal that moves. A split moves text without rewording it, so no eval fails before it. `tests/evals/` holds
fixtures for three commands, `execute-step`, `plan-issue` and `replan-step`; `tests/evals/Invoke-Evals.ps1` runs a
fixture in Claude Code, or in the Copilot CLI with `-Tool copilot`; the Evals workflow runs it without `-Tool`, in
Claude Code alone, as ADR-0902 decision 4 says, and ADR-0906 leaves the Claude Code command as it is.

## Decision

1. **A split skill's files hold at most 16,000 bytes each.** Each file in the folder of a skill that ADR-0906 splits,
   its `SKILL.md` with its front matter and each part in `references/`, holds at most 16,000 bytes as UTF-8 encodes it:
   an ASCII character counts one byte, and any other character the two to four bytes UTF-8 gives it, as the file-view
   tool that cut the commands off counts. The entry and the parts are held to the same limit.
2. **The size check holds a split skill to the limit beside its budgets.** The check of ADR-0902 decision 12 fails a
   file in a split skill's folder past 16,000 bytes, and each part keeps a budget in characters of its own, as every
   rendered file does.
3. **A skill not split yet keeps its budgets until it is split.** A skill past the limit that no plan has split yet
   keeps the budgets that stop it from growing, and the check holds it to no limit. Once every skill past the limit is
   split, the check fails any file in a skill's folder past the limit, with no exemption. Claude Code's commands, VS
   Code's prompt files and the agents, which ADR-0906 leaves whole, keep their budgets alone.
4. **A split names a check of its text as its evidence.** A split moves a command's text without rewording it. The plan
   that splits a command names as its evidence a check that renders the command for each tool, puts each part's text
   back in place of the line in the entry that names it, drops the entry's note and list, and finds the unsplit render
   byte for byte.
5. **The command's fixtures run in the Copilot CLI before and after.** Where `tests/evals/<command>/` holds fixtures
   for the command, a person runs them in the Copilot CLI with `tests/evals/Invoke-Evals.ps1 -Tool copilot`, on the text
   before the split and after it, and the plan's Decisions give both results: each deterministic grader that passed
   before passes after, and the judge's scores are listed. A plan for a command with no fixture says so under its
   Decisions and names the check of decision 4.
6. **Long lines stay as they are.** The commands' sources keep each paragraph on one line, and no plan wraps them: a
   file within the limit comes back whole from one read whatever its line lengths, and the longest line of any rendered
   skill, 11,024 bytes, fits within the limit.

This amends ADR-0902 decision 1, which names an eval or a scorecard signal as a change's evidence, with the evidence a
split names, and decision 12, which holds each rendered file to a budget, with a limit beside the budgets for a split
skill's files.

## Options considered

### The limit

- 20,000 bytes. Rejected: it sits 480 bytes below where the file-view tool refuses a whole file, so a reader that cuts a
  little lower, or counts what it adds to the text, such as line numbers, cuts a part off, and a part one rule from the
  limit has no room to grow.
- 12,000 bytes. Rejected: the 31 skills take at least 177 files instead of 137, so more reads for each command, with no
  reader seen cutting below about 20 KB.
- 16,000 bytes (chosen): a fifth below where the tool cuts, with room for a reader's own additions and for a part to
  grow before it is cut again.

### How a file's size counts

- Characters, as the budgets count. Rejected: the tool counts bytes, and it refused a file of 12,000 characters that
  UTF-8 encodes in 23,157 bytes.
- UTF-8 bytes (chosen).

### A skill not split yet

- The limit for every skill at once. Rejected: 28 of the 31 skills are past it, and each split is a plan of its own.
- Budgets until a skill is split, then the limit, with no exemption once every skill is split (chosen).

### The evidence for a split

- An eval for each command. Rejected: fixtures exist for three commands, the Evals workflow runs them in Claude Code
  alone, where a split changes nothing, and no eval shows that every word stayed.
- The check of the text alone. Rejected: it shows that every word stayed, not that a model reading the entry opens the
  parts its case needs, which a command's fixtures show in the Copilot CLI.
- The check of the text for every split, and the fixtures in the Copilot CLI before and after where a command has them
  (chosen).

### Wrapping long lines

- Wrap every line of the sources at a width. Rejected: a file within the limit comes back whole from one read whatever
  its line lengths, and rewrapping changes every line of every command, which each open plan that edits a command then
  conflicts with.
- Keep each paragraph on one line (chosen).

## Consequences

- The size check counts each split skill's files in UTF-8 bytes against the limit and in characters against their
  budgets.
- A part that grows past the limit is cut again, into numbered parts, in the plan that grows it.
- Every plan that splits a command adds the check of its text and, for a command with fixtures, a person's Copilot CLI
  runs before and after, paid on that person's sign-in.
- Until the last skill past the limit is split, a long skill keeps its size, held there by its budgets.
- A reader that cuts below 16,000 bytes shows as runs that read a part in ranges again, which a record that amends this
  one answers.

## References

- [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md): the shipped commands improve
  through measured changes to their text.
- [ADR-0906](0906-a-shipped-skill-longer-than-one-read-is-split-into-parts-in-its-own-folder.md): a shipped skill longer
  than one read is split into parts in its own folder.
- `tests/node/command-size.mjs`, `tests/command-size-budgets.json`, `tests/evals/Invoke-Evals.ps1` and
  `.github/workflows/evals.yml` in the project template's repository.
- Claude Code documentation: [the tools reference](https://code.claude.com/docs/en/tools-reference).
