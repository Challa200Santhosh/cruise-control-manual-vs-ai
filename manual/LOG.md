# Build log: mistakes and how they were found

| # | Mistake | What it did | How it was found |
|---|---|---|---|
| 1 | `v*v0` (a Gain) instead of `v*v` (a Product) for air drag | Wrong drag at every speed except 80 km/h | Checked the block against the equation |
| 2 | Controller output not connected to the engine | Engine got 0 N and the car slowed down | Speed did not match the hand calculation |
| 3 | `acos`/`asin` instead of `cos`/`sin` in the hill | Speed dip was still right: 78.44 against 78.43 km/h | Only the force showed it: 1204 against 1111 N |
| 4 | Chart actions typed in notes, not in the states | The actions did not run | Read the chart |
| 5 | `v_set` read before it had a value | Simulink stopped with an error | Runtime error; fixed with `{v_set = 0;}` |
| 6 | Controller speed input not connected | Simulink reads it as 0; car would reach about 134 km/h | Model checked before running |
| 7 | Vehicle sent km/h where the controller needs m/s | Speed error 3.6 times too large | Units checked on every wire |
| 8 | Test script ran an older copy of the model | It would have tested the wrong file | Read the script |
| 9 | `Ki = 0` typed in the Command Window | Parameter file set it back, so there was no fault | The numbers did not change at all |

## What I learned
- The right output does not prove the right model (3). Check signals inside it too.
- If a fault changes nothing, first check that it reached the model (9).
- Convert units in one place only (7).
- Read every yellow warning. Unconnected inputs are reported there (2, 6).
