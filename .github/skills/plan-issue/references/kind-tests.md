### Tests

Plan tests for:

the issue above

1. Map the public behavior of the area: entry points, inputs, outputs, side effects and error paths.
2. Find what existing tests cover and what they miss. Rank the gaps by risk: complex logic, past bugs (check `git log` for fixes in these files), data-loss or security paths, boundary values.
3. Choose the test level for each gap (unit or integration), using the project's existing framework, fixtures, helpers and naming.
4. For each test, state the scenario and the exact expected result, precisely enough to write without seeing this conversation.
5. Group the tests into steps of one test file each; each step's Done-when runs that file.
6. If a test would fail because the code is wrong, don't plan a fix — list it under Review checklist as a suspected bug. A new fuzz target is the exception where the project's CI runs it, since CI stays red while a defect it finds is there: run the target while you plan, for as long as one CI run does. When it finds a defect, plan the fix in this plan, in steps before the one that adds the target, with the failing input kept as a regression test that fails without the fix. When the fix doesn't fit this plan, such as one that needs a design of its own, leave the target out, and list under `## Follow-ups` the defect with its failing input, and the target, which waits for that fix. Record under Decisions which you chose and why. When you can't run the target here, say so under Decisions, and have the step that adds it run it for as long as CI does and escalate with the failing input when it finds a defect.
