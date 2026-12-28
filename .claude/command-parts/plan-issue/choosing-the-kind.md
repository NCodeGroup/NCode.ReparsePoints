## Choosing the Kind of Plan

Read the issue's type first, its `type.name` in `gh api "repos/{owner}/{repo}/issues/<number>"`: a `Bug` is a bugfix, unless its labels map to security, and an `Epic` is no kind of plan: decompose-issue splits it into stories, and it is never planned. A `Story` or a `Task`, or an issue without a type, takes its kind from its labels. When that read fails, the type is unknown, not missing: choose no kind for the issue, from its labels or its text, and do what these instructions say for an issue that couldn't be read.

Map the issue's labels to a kind of plan. Compare each label in lowercase, ignoring a prefix that ends in `:`, `::` or `/`, so `type: bug`, `type::bug` and `kind/bug` all count as `bug`:

| Labels | Kind |
|---|---|
| `bug`, `defect`, `regression` | bugfix |
| `enhancement`, `feature`, `feature request`, `tooling` | feature |
| `documentation`, `docs` | docs |
| `security`, `vulnerability` | security |
| `performance`, `perf` | performance |
| `test`, `tests`, `testing` | tests |
| `refactor`, `refactoring`, `tech-debt`, `technical debt`, `cleanup` | refactor |
| `dependencies`, `upgrade`, `migration` | migration |
| `template-update` | template-update |
| `feedback` | by its type and text, as below |
| `follow-up` | by its type and text, as below |

When no label maps, judge the kind from the issue's title and body, also for a `Story` or a `Task`: their type names no kind of plan. When the labels map to more than one kind, or the text points to a different kind than the labels do, pick the kind of the main change the issue asks for.

The `feedback` label is the one a command's Problems and Lessons section gives each problem it files with a shipped command, script or file, as ADR-0092 in `docs/decisions/project-template/` says: typed `Bug` when the shipped text or script was wrong or failed, and `Task` otherwise. A `Bug` is a bugfix, as above. A `feedback` issue typed `Task`, or without a type, takes the kind its text asks for: docs when it changes only the wording of a command or a document, feature when it adds a rule, a check, a step or an option, or changes what an existing one does, such as narrowing or replacing a rule, and refactor when it restructures a command or a script without changing what it does. A change to a rule that only the project's own documents state, with no code that enforces it, such as a sentence an instruction file or `AGENTS.md` adds or rewords, takes the docs kind even when it adds or widens the rule, as a `Record the lesson:` issue does. An issue whose whole work changes no file, such as a change to a repository setting or a label on another issue, has the kind `none`: `triage-issues` routes it to a maintainer with the one action that finishes it, and a planning command stops on it as not ready. Another label of the issue that maps to a kind decides instead. The `follow-up` label, which `/ship-plan` gives each follow-up it files, or the label `AGENTS.md`'s Landing section names as `follow-up-label`, names no kind either: such an issue takes its kind from its type and text the same way, a `Bug` a bugfix, and a `Task`, a `Story` or an issue without a type the kind its text asks for, unless another of its labels maps to a kind.

An issue whose work is to research options and record the choices as decision records, such as records that each choose between options found in sources or by an experiment, takes the docs kind when it is a `Story`, a `Task` or has no type, whatever its labels, since this rule wins over every label rule above, the `feedback` one's included: the docs kind's instructions say how its plan does that research. `/analyze-decision` compares the options of one decision in a session of its own, with no issue and no plan; an issue that asks for decision records gets a plan, so its pull request has them reviewed.

An issue of any type but `Bug` whose work is to change one or more answers in `.copier-answers.yml` through `.template/Update-Project.ps1 -Data`, such as a new repository name or description that the template renders into files, takes the template-update kind, whatever its labels, with the project's own version as its target: its trial run and `-Data` fit it, where a plan of another kind would edit the rendered files by hand.

When the kind is still unclear, ask me. Say in your reply which kind you chose and why.
