# One cruise control, built twice

**By hand** in Simulink, and **by an AI agent**. Same requirements, same car, same tests. Made for students and working engineers who want to go from manual MBD to AI MBD.

[![Tests](https://github.com/Challa200Santhosh/cruise-control-manual-vs-ai/actions/workflows/tests.yml/badge.svg)](https://github.com/Challa200Santhosh/cruise-control-manual-vs-ai/actions/workflows/tests.yml) &nbsp; **[Open the interactive website](https://challa200santhosh.github.io/cruise-control-manual-vs-ai/)**: drive both cars, break something, click any block.

![Both cars going from 80 to 90 km/h](docs/demo.gif)

## The result

| What | Built by hand | Built by AI |
|---|---|---|
| Time to build | 2 to 3 days, learning included | **10 to 20 minutes** |
| 80 to 90 km/h: overshoot (limit 0.5) | 0.34 km/h | **0.06 km/h** |
| 80 to 90 km/h: settled after (limit 10 s) | **2.26 s** | 2.78 s |
| 5% hill: slows down by, back after | 1.57 km/h, 8.9 s | 1.57 km/h, 8.9 s |
| 1,000 varied cars that pass 80 to 90 | 285 | **544** |
| Engine slower than expected (0.8 s) | fails | fails |
| How the PI controller is built | **ordinary blocks**: gains, sums, an integrator | one block with 32 lines of code inside |

Times are the author's estimates. The AI time does not include writing the specification. The 1,000 cars are calculated, the rest is measured in Simulink.

> **In one line:** AI built a better controller in minutes. Building it by hand is what lets you see *why* it is better, and where it still fails.

## The two models

| Built by hand | Built by AI |
|---|---|
| ![Hand-built system](learn/images/system.png) | ![AI-built system](learn/images/ai_system.png) |
| Everything on one page, in the order the signal travels | Controller and car are separate files, tests come from a table |

### The controller

| Built by hand: reacts to the full error | Built by AI: walks the target up slowly |
|---|---|
| ![PI controller](learn/images/pi_controller_drawing.png) | ![AI speed control](learn/images/ai_speed_control.png) |
| P + I, limit, anti-windup | The same PI, plus three new parts (orange) |

### The mode logic

| Built by hand | Built by AI |
|---|---|
| ![Hand-built logic](learn/images/logic_manual.png) | ![AI logic](learn/images/logic_ai.png) |
| Limits are numbers in the chart. SET works only in StandBy | Limits are named parameters. SET, + and − work in more situations |

### The same drive

![80 to 90 km/h](compare/figures/resume_80_to_90.png)

All graphs, and what they mean: [compare/](compare/README.md)

## Choose your way in

| You are ... | Start with | Then |
|---|---|---|
| New to Simulink | [Foundations](learn/foundations.md), [lesson 1](learn/lessons/01_what_is_cruise_control.md) | [Labs 1 to 5](labs/README.md) |
| An MBD engineer who wants to use AI | [Lesson 7](learn/lessons/07_building_it_with_ai.md) | [From manual MBD to AI MBD](skills/README.md) |
| A teacher | [Lessons and labs](learn/README.md) | [Course plan](learn/README.md#as-a-course) |
| In a hurry | The [website](https://challa200santhosh.github.io/cruise-control-manual-vs-ai/) | [The comparison](compare/README.md) |

## Folders

| Folder | What is inside |
|---|---|
| [`requirements/`](requirements/README.md) | What both must do, and which block and test covers it |
| [`manual/`](manual/README.md) | The hand-built model, its nine tests, the log of mistakes |
| [`ai/`](ai/README.md) | The AI-built model, a copy of [cruise-control-mbd-simulink](https://github.com/Challa200Santhosh/cruise-control-mbd-simulink) |
| [`compare/`](compare/README.md) | Models, logic, graphs and numbers side by side |
| [`learn/`](learn/README.md) | Foundations, seven lessons, every block and wire |
| [`labs/`](labs/README.md) | Ten labs and nine faults |
| [`skills/`](skills/README.md) | The path to AI MBD: skills, courses, manuals, 12 weeks |
| [`docs/`](docs/README.md) | The website |

## Run it
MATLAB R2024b or later, with Simulink and Stateflow.

```matlab
start_here          % opens the labelled hand-built model and runs it
run_everything      % all tests and the comparison, a few minutes
run_fault_tests     % puts in nine faults, shows which ones are noticed
```

## Honest limits
- Neither model has been compared with a real car. The parameters are typical values.
- Generated code, sensor failures and real ECUs are not covered.
- The hand-built model has no long press for + and −, and its lower limit of 30 km/h is not tested.
- The hand-built model was placed block by block by the author. An AI tutor explained the theory and checked it. The tests, labelled copy, lessons and website were written with AI help.

*Challa Santhosh
