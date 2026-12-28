# 0906. A shipped skill longer than one read is split into parts in its own folder

- **Status:** Accepted (amended by 0953)
- **Date:** 2026-12-11

## Context

The installer, `workflow/Install-HybridWorkflow.ps1` in the project template's repository, renders each command from one
source for three tools: a Claude Code command, `.claude/commands/<name>.md`; a VS Code prompt file,
`.github/prompts/<name>.prompt.md`; and a Copilot CLI skill, `.github/skills/<name>/SKILL.md`. With `-User` it writes
`~/.claude/commands/` and `~/.copilot/skills/<name>/SKILL.md`. `workflow/New-PlanPrompt.ps1` composes the same text for
pasting into any chat, where no folder exists.

A coordinating command hands a stage to a session that reads the stage command's installed file and follows its body. In
Copilot that file is `.github/skills/<name>/SKILL.md` in the repository, else `.github/prompts/<name>.prompt.md`, else
`~/.copilot/skills/<name>/SKILL.md`; in Claude Code it is `.claude/commands/<name>.md`, else
`~/.claude/commands/<name>.md`
([ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md) gives each stage its model).

The rendered skills are long (measured 2026-12-11, in UTF-8 bytes): `run-issues` 159,869, `plan-issue` 141,601 and
`ship-plan` 133,917, and the 31 skills 1,946,229 together. `plan-issue`'s own source is 12,092 characters; the rest is
text it includes, each kind of plan's checklist and the plan format, which with its own includes is 66,202 characters.
The plan format and the template-feedback section, 8,033 characters, are rendered into each command that includes them.

A Copilot session's file-view tool returns a whole file only up to about 20 KB, and a line range only up to about 20 KB
of whole lines (tried 2026-12-11). So a session reads a long skill in many ranged reads, each costing context and time,
at the risk of a part it never reads. Runs filed this as problems with `run-issues`, `plan-issue` and `ship-plan`, as
[ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md) has them do.

An agent skill is a folder: a `SKILL.md` and, optionally, `scripts/`, `references/` and `assets/`, whose files load only
when required; the Agent Skills specification advises keeping `SKILL.md` under 500 lines, referring to other files by
paths relative to the skill's root, and keeping those references one level deep from `SKILL.md`, without nested chains
(Agent Skills specification, read 2026-12-11).

The Copilot CLI reads project skills from `.github/skills`, `.claude/skills` or `.agents/skills`, and personal ones from
`~/.copilot/skills` or `~/.agents/skills`; a skill may hold supplementary Markdown files that its `SKILL.md` names, and
when a skill is invoked, Copilot discovers all of the files in its folder and makes them available beside its
instructions; `copilot skill add` adds a skill from a file, a URL or a folder (GitHub Docs, read 2026-12-11). VS Code's
Copilot loads a skill's `SKILL.md` body when it uses the skill, and reads another file in the skill's folder only when
the instructions name it (VS Code documentation, read 2026-12-11).

Claude Code keeps working with a command in `.claude/commands/`, which is one file; a command that needs more than one
file becomes a skill, `.claude/skills/<name>/SKILL.md`, whose supporting files load when needed. Its Read tool returns
at most 25,000 tokens a call by default and refuses a whole file over 256 KB; for a whole file over the token limit it
returns the first page with a `PARTIAL view` notice, and Claude reads the rest in pages with `offset` and `limit`, or,
from Claude Code v2.1.296, whole with `allow_large: true` (Claude Code documentation, read 2026-12-11).

VS Code runs prompt files only in its Local harness, which is deprecated and removed by February 2027, and advises
converting them to skills, which its Copilot harness runs (VS Code documentation, read 2026-12-11).

## Decision

1. **Copilot's skills are split, and every other form of a command stays whole.** The installer splits a command only in
   the skill it writes for Copilot, `.github/skills/<name>/SKILL.md` and, at user scope,
   `~/.copilot/skills/<name>/SKILL.md`, which the Copilot CLI and VS Code's Copilot harness read. A Claude Code command,
   a VS Code prompt file and the text `New-PlanPrompt.ps1` composes for pasting into a chat keep each section in place,
   word for word.
2. **A part lives in its skill's own references folder.** A part is `references/<part>.md` in the folder of the skill
   that reads it. `<part>` is lowercase ASCII letters, digits and hyphens, named for the text it holds, such as
   `plan-format` or `kind-bugfix`. A text too long for one part is cut into parts numbered in reading order, such as
   `plan-format-1.md` and `plan-format-2.md`, each cut at a heading or between paragraphs, never inside a paragraph, a
   list item, a table or a fenced block. A part keeps its text word for word.
3. **Text several skills share is copied into each skill's folder.** The plan format, the template-feedback section and
   any other text several commands include becomes a part in the `references/` folder of each skill that includes it,
   written from its one source, never one file shipped once for all of them.
4. **Only the entry names parts.** A skill's `SKILL.md`, its entry, names every part the skill has, and no part names
   another, so each file a skill reads is one level below its entry. A part keeps the words it held, such as "as the
   plan format below says", and the entry's list says which part holds that text.
5. **The entry opens with a note and a list of its parts.** Right after its front matter, the entry's body says that the
   command is in parts: read this file whole first, then each part its list names, whole, from the `references/` folder
   beside it, when its case applies and before acting on that case. The list follows, one line per part:
   `references/<part>.md` and the case it applies to, such as "when you write `PLAN.md`", "when the kind of plan is
   bugfix" or "every run", for a part each run reads right after the entry, in the order the parts' texts stood in the
   unsplit command. Where a part's text stood, the entry holds one line that names that part, so the rules keep their
   order.
6. **A stage reads the entry and each part whose case applies.** Each line that has a session read a command's installed
   file, such as the stage paragraph of the Copilot commands and the lines that read the installed file of `run-issues`,
   `address-feedback` or `run-feedback`, says to read that skill's `SKILL.md`, then each part its list names whose case
   applies, as its note says. The session that runs the stage judges the cases from its own run; the coordinator names
   no part. A session that finds the command's VS Code prompt file or its Claude Code command reads that one file whole.

## Options considered

### Which tools split

- No tool, shortening the text instead. Rejected: `plan-issue`'s own source is 12,092 characters of its 141,601-byte
  skill, and the rest is text other commands share, so bringing it within one read would drop rules, each drop a change
  [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md) asks evidence of.
- All three tools. Rejected: Claude Code and VS Code hold one file per command in `.claude/commands/` and
  `.github/prompts/`; Claude Code takes more than one file only as a skill in `.claude/skills/<name>/`, which moves
  every command and every Claude Code stage's path, and its Read tool reads a long file in pages or whole with
  `allow_large: true`; VS Code runs prompt files only in its Local harness, deprecated and removed by February 2027,
  while its Copilot harness reads skills.
- Copilot's skills alone (chosen): sessions met the cut-off there; a skill is a folder, and Copilot reads a file in it
  when the skill's instructions name it; the text pasted into a chat has no folder to hold parts.

### Where a part lives

- Beside `SKILL.md`, in the skill's folder itself. Rejected: the Agent Skills specification keeps documentation a skill
  loads only when required in `references/`, and a folder of their own keeps the parts apart from `SKILL.md` and from
  any script a skill holds.
- In the skill's own `references/` folder (chosen).

### Text several skills share

- Shipped once, in a folder of its own beside the skills. Rejected: a skill installed at user scope, in
  `~/.copilot/skills/<name>/`, or added alone with `copilot skill add`, misses a file outside its folder, and a path out
  of the skill's root leaves the relative paths the specification gives.
- Copied into each skill's folder (chosen): each skill's folder stands alone, and the copies take the room the inline
  text already takes in each skill.

### Whether a part names another part

- Parts that name parts. Rejected: a reader follows a chain of reads to reach a rule, which the specification advises
  against.
- Only the entry names parts (chosen).

### How the entry names its parts

- A list at the end of the entry. Rejected: a reader acts on the entry's text before it reaches the list.
- A line only where each part's text stood. Rejected: a reader learns of a part only at that line, and nothing tells a
  stage up front which parts its case needs.
- A note and a list at the top, and a line where each part's text stood (chosen): a reader knows every part before it
  acts, and the rules keep their order.

## Consequences

- A Copilot session reads a long command as its entry and the parts its case needs, each whole, instead of many ranged
  reads of one file.
- The installer writes a `references/` folder in each split skill's folder, at repository and user scope, and a
  project's template update brings new parts and removes the ones a command drops.
- A Claude Code command and a VS Code prompt file stay as long as the command, so a Claude Code stage reads a long
  command in pages or with `allow_large: true`.
- A change to shared text changes each copy of it, which the generator writes from the one source, so a review reads
  the source.
- A session that reads a part whose case doesn't apply, or skips one whose case does, shows a case worded wrong in the
  entry's list, and a change to those words follows ADR-0902.

## References

- [ADR-0092](0092-every-command-files-the-problems-and-lessons-of-its-run-as-issues.md): every command files the
  problems and lessons of its run as issues.
- [ADR-0097](0097-planning-runs-on-opus-and-every-other-stage-on-sonnet.md): planning runs on Opus, and every other
  stage on Sonnet.
- [ADR-0902](0902-the-shipped-commands-improve-through-measured-changes-to-their-text.md): the shipped commands improve
  through measured changes to their text.
- `workflow/Install-HybridWorkflow.ps1`, `workflow/New-PlanPrompt.ps1`, `workflow/templates/_copilot-stages.md` and
  `workflow/templates/_claude-stages.md` in the project template's repository.
- The Agent Skills specification: <https://agentskills.io/specification>.
- GitHub Docs: [adding agent skills for GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-skills).
- VS Code documentation: [agent skills](https://code.visualstudio.com/docs/agent-customization/agent-skills) and
  [prompt files](https://code.visualstudio.com/docs/agent-customization/prompt-files).
- Claude Code documentation: [skills](https://code.claude.com/docs/en/skills) and
  [the tools reference](https://code.claude.com/docs/en/tools-reference).
