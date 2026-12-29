# 6. Testing, and breaking on purpose

**You will learn:** the difference between a plot, a test and a proof.

| | What it is | Who judges |
|---|---|---|
| A plot | A picture | You, with your eyes |
| A test | A number, compared with a limit that was fixed before | The script |
| A proven test | A test that has also failed when it should | The script, twice |

## The pattern of every test in this repo
```matlab
manual_params                 % 1. known starting point
hill = 5;                     % 2. switch on one thing
out = sim(mdl);               % 3. run
dip = 80 - min(v(on_hill))    % 4. measure
hill_seen = dip > 0.5;        % 5. did it really happen?
if hill_seen && dip <= 3 ...  % 6. compare with the requirement
```

Line 5 is the one people forget. If the hill stays 0, the car does not slow down and the test passes without testing anything.

## Break it on purpose

| Fault | Test | Good | With the fault |
|---|---|---|---|
| Brake removed from the chart | REQ-04 | 0 ms, PASS | Never switches off, FAIL |
| `Ki = 0` | REQ-08 | Dip 1.54, back in 8.8 s, PASS | Dip 1.77, never back, FAIL |

If a fault changes **nothing at all** in the numbers, it probably never reached the model. In this project, `Ki = 0` was typed in the Command Window and `manual_params` set it back.

## What nine green tests do not say
- That the equations match a real car. Nobody has measured one here.
- That it works for another car. See [1,000 random cars](../../compare/manual_vs_ai.md#1000-cars-that-are-not-perfect).
- That parts which were never used are right. See the [anti-windup of the AI model](../../compare/manual_vs_ai.md#what-the-ai-tests-never-checked).

The way to real confidence, in order: test the model (MIL), test the generated code (SIL, PIL), test it on real-time hardware (HIL), test it in the car, and compare every step with the one before. This repo stops at MIL.

**Check yourself:** a colleague says "all tests are green". Name two questions to ask.

<details><summary>Answer</summary>

For example: Has each test ever failed? Who chose the limits, and when? Which range of cars was tested? Which parts of the design are not used by any test?
</details>

Next: [7. Building it with AI](07_building_it_with_ai.md)
