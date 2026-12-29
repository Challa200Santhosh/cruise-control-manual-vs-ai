# Ten labs

Every lab has four steps: **predict** (write it down first), **break or change**, **run**, **explain**. If your prediction was wrong, you have just learned something.

Setup, once per MATLAB session:

```matlab
setup_paths();
use_model = 'cruise_control_learn';    % the tests now use the labelled model
cd manual
```

Change the model, press Ctrl+S, run the test. To get the original back: `make_learning_model`.
All results marked *measured* come from [fault_results.md](fault_results.md), made in MATLAB R2024b by `run_fault_tests`.

| # | Lab | Teaches | Time |
|---|---|---|---|
| 1 | Follow one press of SET | Reading a model | 20 min |
| 2 | Take away the brake | Why some rules always win | 15 min |
| 3 | One press adds 20 | Edges | 15 min |
| 4 | Take away the memory | The integral | 20 min |
| 5 | Take away the anti-windup | Limits | 20 min |
| 6 | The hill that wasn't there | Guards in tests | 20 min |
| 7 | The fault its own test misses | Checking inside signals | 30 min |
| 8 | A slower engine | Robustness | 30 min |
| 9 | Test the AI's anti-windup | Coverage | 45 min |
| 10 | Rebuild one part with AI | The new way of working | 90 min |

## 1. Follow one press of SET
Open `start_here`. Write down, for each block between `set_button` and `vehicle`, what goes in and what comes out at t = 2.0 s.
**Check:** [Every block and wire](../learn/block_by_block.md), or the tour on the website.

## 2. Take away the brake
In `mode_logic`, on the arrow from Engaged to StandBy, delete `brake ||`. Run `test_REQ04`.
**Predict:** what does the speed line look like after 20 s?
<details><summary>Measured</summary>

FAIL. The controller still asks for 380 N while the driver brakes. The speed line looks *smoother* than the correct one. That is why you don't judge by eye.
</details>

## 3. One press adds 20
Right-click `edge_plus`, choose **Comment Through**. Run `test_REQ03`.
**Predict:** v_set after one press of 0.2 s.
<details><summary>Measured</summary>

FAIL, `plus_step = 20`. The button is held for 0.2 s and the chart looks every 0.01 s.
</details>

## 4. Take away the memory
Set `Ki_gain` to `0`. Run `test_REQ08`.
**Predict:** will the dip, the recovery time, or both fail?
<details><summary>Measured</summary>

FAIL. Dip 1.77 km/h (still inside the limit of 3), but the car never comes back: 735 N / 1500 kg = 0.49 m/s = 1.76 km/h missing for ever.
</details>

## 5. Take away the anti-windup
Set `Kb_gain` to `0`. Run `test_REQ06`, then `test_REQ08`.
**Predict:** why does one fail and the other pass?
<details><summary>Measured and calculated</summary>

REQ-06 fails: overshoot 1.45 km/h, settled after 10.06 s (measured). REQ-08 still passes (calculated), because the hill never pushes the request to its limit.
</details>

## 6. The hill that wasn't there
In `vehicle`, change `percent_to_ratio` from `1/100` to `1/1000`. Run `test_REQ08`.
Then delete `hill_seen &&` from the test and run it again.
<details><summary>Measured</summary>

FAIL, dip only 0.13 km/h. The guard notices that there was no real hill. Without the guard the wrong model would look *better* than the right one. (Its recovery time is empty, so you will also see how MATLAB handles that.)
</details>

## 7. The fault its own test misses
In `vehicle`, change `cos_theta` to `acos`. Run `test_REQ08`, the hill test.
**Predict:** pass or fail? Then run all nine tests with `run_all_tests` and find out who notices, and why.
**Your task:** write a test that finds this fault directly.
<details><summary>Measured and calculated</summary>

REQ-08 passes with a dip of 1.51 km/h (measured). By calculation, REQ-03 is the one that fails: the wrong rolling resistance slows the car a little before SET, so it stores 129 instead of 130. The fault is found by luck, by a test about buttons.
</details>
<details><summary>Hint for your test</summary>

At angle 0, `cos` gives 1 and `acos` gives 1.57. Which force is then wrong on a flat road, and by how much? Compare a force inside the model with your hand calculation.
</details>

## 8. A slower engine
Set `divide_by_tau` to `1/0.8`. Run `test_REQ06`. Then find the largest delay that still passes.
<details><summary>Measured</summary>

With 0.8 s: FAIL, overshoot 1.11 km/h. Now decide: change the controller, change the requirement, or ask the supplier for a faster engine? There is no right answer in the model. That is an engineering decision.
</details>

## 9. Test the AI's anti-windup
In all measured drives, the AI controller never reaches ±2 m/s². So nothing shows whether its anti-windup works.
**Your task:** find a drive that reaches the limit. In `compare/run_comparison.m`, change the hill in the drive `hill_5_percent`.
<details><summary>Hint (calculated, not measured)</summary>

Try 20%. How often do you meet a 20% hill? Is a feature that is only needed there worth having? Who should decide?
</details>

## 10. Rebuild one part with AI
Choose `engine`. Without looking at the solution, write a specification: inputs, outputs, units, equation, limits, starting value, and one number you calculated by hand. Give it to an AI agent. Put its engine in place of the original and run all nine tests.

Write down:
1. How long the specification took, and how long the AI took.
2. What the AI assumed without telling you.
3. What you had to correct, and how you noticed.
4. Would you have noticed it without lesson 3?

Keep this list. It is the most useful page of your portfolio.
