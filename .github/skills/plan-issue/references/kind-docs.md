### Docs

Plan documentation for:

the issue above

1. Identify the audience and what they need to accomplish with the documentation.
2. Read the code being documented, so every fact in the plan is accurate: names, defaults, options, error behavior, examples that run.
3. List each document or section to write or update, and give the facts it must contain under `## Facts`, in a block of its own, as the plan format says. The executor writes the prose; you supply the facts. For a decision record, and for a text whose wording carries a decision or whose every statement the request asks to be checked, give the text whole in its step instead, as the plan format says of a text the plan fixes, and keep under `## Facts` each fact it rests on, with its source and the date you read it, so the review checks the text against them; each step's check then looks for every fact's names and numbers.
4. Point at an existing document whose structure and tone to follow.
5. Make each Done-when objective: the file exists, it contains the required headings (`Select-String`), links resolve, or the docs build passes.
6. When the plan changes how pages present their text and not what they say, such as a documentation site's layout, components or Markdown structure, give every step that changes pages a Done-when that proves their words are unchanged from the plan's base commit: the commit `git rev-parse HEAD` prints while you plan, written into the command as a literal hash. The command reads each page the step changes, at that commit with `git show <base>:<path>` and in the working tree, removes from both what the step may change, such as labels, Markdown emphasis, list markers, whitespace and case, and compares what is left; it compares component tags, such as each evidence mark, separately, as sorted lists. A step that drops, adds or moves a word then fails. When several steps need the comparison, the first step adds it to the repository as a script, written in the first language ADR-0021 in `docs/decisions/project-template/` lists that fits, and each Done-when runs it with that step's pages.
7. When the documents are decision records whose options need research, do that research while you plan, and any experiment the choice needs, such as running the programs under each candidate: write each fact under `## Facts`, with its source and the date you read it, and each experiment's method, setup and result there too, so each record, which you give whole, rests on those facts and adds no claim of its own.
8. When the plan's records link each other forward, such as a record that cites one a later step writes, each step's check leaves out the links to records the plan writes later, and a last check-only step, `- Files: none`, follows every link once all the records exist.
