### Performance

Investigate and plan performance work for:

the issue above

1. Measure before theorizing. Find or write a repeatable benchmark or timing command and record the baseline numbers.
2. Profile or instrument to find where the time or memory goes. Name the top costs with evidence.
3. For each candidate fix, estimate the gain and the risk. Choose fixes that address measured costs; skip micro-optimizations.
4. Step 1 adds the benchmark or timing script to the repository. Each optimization step's Done-when runs the tests and the benchmark, and fails if the result is worse than a threshold you set from the baseline. A timing threshold belongs only where the command that checks it runs uninstrumented: when the project's own test command runs the code under coverage or other instrumentation, such as V8's precise coverage, which can slow it tenfold, no threshold set from an uninstrumented baseline can pass there, so the Done-when runs a fast test of the measured cause instead, such as one that checks the code no longer takes the costly path, and Decisions record the baseline and each step's timings, measured uninstrumented.
5. Under Decisions, record the baseline, the target, and why each fix was chosen.
