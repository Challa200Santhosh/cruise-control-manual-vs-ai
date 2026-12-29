# Manual and AI compared

| Side | Model | Built with |
|---|---|---|
| By hand | [`manual/`](../manual/README.md) | Every block placed by the author |
| By AI | [`ai/`](../ai/README.md), a copy of [cruise-control-mbd-simulink](https://github.com/Challa200Santhosh/cruise-control-mbd-simulink) | Claude Code connected to MATLAB, from [SPEC.md](../ai/docs/SPEC.md) |

`run_comparison` drives both through the same four drives, with the same car, in MATLAB R2024b. Raw values: [comparison_results.md](comparison_results.md) and [data/](data).

## The short version

| Question | By hand | By AI | Better |
|---|---|---|---|
| How long did building take? | 2 to 3 days, learning included | 10 to 20 minutes | AI |
| 80 to 90: overshoot (limit 0.5 km/h) | 0.34 | 0.06 | AI |
| 80 to 90: settled (limit 10 s) | 2.26 s | 2.78 s | By hand |
| 80 to 90: hardest acceleration | 1.71 m/s² | 1.04 m/s² | AI |
| 80 to 90: highest jerk | 6.1 m/s³ | 3.4 m/s³ | AI |
| 5% hill: dip and recovery | 1.57 km/h, 8.9 s | 1.57 km/h, 8.9 s | Same |
| Engine delay 0.8 s: overshoot | 1.47, fails | 1.44, fails | Neither |
| 1,000 varied cars that pass 80 to 90 | 285 | 544 | AI |
| Features | Short press | Short and long press, real brake, stability margins | AI |
| Rebuild from zero | Not possible | One command | AI |
| Easy to read | Ordinary blocks everywhere | Blocks too, but the PI controller and the button logic are code inside a block, and chart labels overlap | By hand |
| Tests tested with faults | 9 faults, 8 noticed | None | By hand |
| What the builder can explain | Every wire | Only what was read and checked | By hand |

Building times are the author's estimates. The AI time does not include writing the specification.

## The models

| By hand | By AI |
|---|---|
| ![Hand-built system](../learn/images/system.png) | ![AI-built system](../learn/images/ai_system.png) |

| Part | By hand | By AI | Why it matters |
|---|---|---|---|
| Structure | One model | Three model files: controller, car, test bench | The controller alone can become code |
| Test inputs | Pulse and step blocks | One table per test | A new test is a new table |
| Driver before SET | A fixed pedal | A small driver model that holds any speed | More start speeds can be tested |
| Brake | Switches cruise off | Switches cruise off and slows the car | Closer to a real car |
| Modes | Numbers 0 to 3 | Names, such as `ENGAGED` | Harder to mix up |

## The controller

| By hand | By AI |
|---|---|
| ![PI controller](../learn/images/pi_controller_drawing.png) | ![AI speed control](../learn/images/ai_speed_control.png) |

The gains are the same (Kp = 1, Ki = 0.15, Kb = 2). The AI version adds three things, shown in orange:

| Added part | What it does | Effect |
|---|---|---|
| `ramp` | Moves the target at 1 m/s² instead of jumping | Small error, the limit is never reached |
| `target_acceleration` | Tells the engine at once that the target is moving | No delay at the start |
| `engine_model` | Compares with where the car *should* be, delay included | The memory does not fill up for nothing |

Together this is called a **two-degree-of-freedom** controller: one part follows the target, the other corrects errors.

## The mode logic

| By hand | By AI |
|---|---|
| ![Hand-built logic](../learn/images/logic_manual.png) | ![AI logic](../learn/images/logic_ai.png) |

These are cleaned-up drawings. The real charts: [by hand](../learn/images/chart_manual.png), [by AI](../learn/images/chart_ai.png).

| Situation | By hand | By AI |
|---|---|---|
| States and order of checks | Off, StandBy, Engaged, OverRide. Switch, then brake, then pedal | The same |
| Limits | Numbers inside the chart | Parameters in one file (`CC_VMIN`, `CC_HYST` ...) |
| When a press counts | When the button goes down | Short press: when it is released. Long press: every 0.8 s |
| SET while already engaged | Ignored | Stores the new speed |
| + and − during override | Ignored | Work |
| Memory for RESUME | `v_set` itself | A separate `v_set_last` |
| Readability in Simulink | Arrows are clear | Arrow labels lie on top of each other |

No requirement says what SET must do while engaged. Each builder decided something without telling anyone. **Ask your AI agent to list such decisions.**

## The graphs

### Full drive
![Full drive](figures/full_drive.png)

Both go through the same modes at the same moment. For one press of +, the AI car gives a short, sharper push, because its target moves at a fixed 1 m/s². The hand-built car is gentler here.

### 80 to 90 km/h
![80 to 90](figures/resume_80_to_90.png)

By hand: full push at once, then a long tail. By AI: a constant, softer push, then a clean stop at 90.

### 5% hill
![Hill](figures/hill_5_percent.png)

The lines lie on top of each other. Neither controller knows about the hill, so only the PI part works, and that part is identical.

### A slower engine
![Slow engine](figures/slow_engine.png)

Both believe the engine needs 0.3 s. With 0.8 s, both go over the limit.

## 1,000 cars that are not perfect

![Random cars](figures/random_cars.png)

Weight 1200 to 2200 kg, engine delay 0.1 to 0.8 s, drag and tyres ±20%. The controllers are not told. Calculated with `random_cars.js` (Node.js), not in Simulink. All 1,000 cars pass the hill test with both.

Both had green tests. Both fail for many cars, because [no requirement said which cars](../requirements/README.md#what-is-missing-in-the-list).

## What the AI tests never checked
In all four drives the AI controller asks for at most 1.44 m/s². Its limit is 2. So its anti-windup is never used, and no result says whether it is right. In the calculated model you can remove it and nothing changes. In the hand-built model the same fault makes REQ-06 fail.

## What this means for your work

| AI was better at | You are still needed for |
|---|---|
| Speed: minutes instead of days | The specification it built from |
| Known good structures, such as the ramp | Deciding whether quick or smooth is right for this car |
| Features and complete test benches | Finding what no test covers |
| Rebuilding everything after a change | Saying "this is good enough", and answering for it |

Next: [From manual MBD to AI MBD](../skills/README.md)

## Run it yourself

```matlab
setup_paths();
run_comparison                    % in MATLAB, writes data/ and comparison_results.md
```
```bash
python compare/make_graphs.py     # draws figures/
node compare/random_cars.js       # the 1,000 cars
```
