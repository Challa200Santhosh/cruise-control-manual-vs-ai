# Contributing

Everyone is welcome: students, teachers, engineers. Small, clear changes are best.

| You want to ... | Do this |
|---|---|
| Report a mistake | Open an issue: which page or block, what you expected, what you saw |
| Improve a lesson | Change the page, keep it short, use simple English |
| Add a lab | Four steps: predict, break, run, explain. Say if a result is measured or calculated |
| Change a model | Run `run_everything` and `run_fault_tests` first, and add the results |
| Add another system | Copy the structure: `requirements`, `manual`, `ai`, `compare`, `learn`, `labs` |

## Rules for models
1. Every block and wire has a name that says what it is. Names carry the unit: `_N`, `_mps`, `_kph`.
2. m/s inside, km/h only for the driver and the plots.
3. Signals run from left to right, lines and labels do not overlap.
4. Numbers live in a parameter file, not in blocks.
5. Every requirement has a test, and every test has failed once.

## Rules for AI-built work
1. Say which AI tool built it and from which specification.
2. List what the AI decided on its own.
3. Never mark a result as measured if it was calculated or estimated.
4. No company or customer data.
