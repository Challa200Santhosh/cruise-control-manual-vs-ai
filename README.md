# One cruise control, built twice

Once **by hand** in Simulink, once **by an AI agent**. Same requirements, same car, same tests. Made for people who want to understand both ways of working.

![Both cars going from 80 to 90 km/h](docs/demo.gif)

**[Open the interactive website](https://challa200santhosh.github.io/cruise-control-manual-vs-ai/)**: drive both cars, break something, and click any block or wire to see what it does.

## Start here

| You want to ... | Go to |
|---|---|
| See it run in MATLAB | Open this folder and run `start_here` |
| Learn from zero | [Lesson 1](learn/lessons/01_what_is_cruise_control.md), then follow the links |
| Know what a block or wire does | [Every block and wire](learn/block_by_block.md) |
| Break things and learn | [Ten labs](labs/labs.md) |
| See manual against AI | [The comparison](compare/manual_vs_ai.md) |
| Know which skills you need now | [Becoming an AI + MBD engineer](skills/ai_mbd_engineer.md) |

## The model

![The labelled model](learn/images/system.png)

Every name says what it is and its unit: `F_cmd_N` is a force in newtons, `v_kph` a speed in km/h. Every block has its equation below it.

## What we found
Measured in Simulink, MATLAB R2024b, unless marked.

| | By hand | By AI |
|---|---|---|
| 80 to 90 km/h: overshoot (limit 0.5) | 0.34 km/h | 0.06 km/h |
| 80 to 90 km/h: settled after | 2.26 s | 2.78 s |
| 5% hill: slows down by, back after | 1.57 km/h, 8.9 s | 1.57 km/h, 8.9 s |
| Engine slower than expected (0.8 s) | fails | fails |
| 1,000 varied cars that pass 80 to 90 (calculated) | 285 | 544 |

1. **The AI design is smoother and handles more cars.** It moves the target slowly instead of jumping.
2. **Both had green tests, and both fail for many real cars.** No requirement said which cars.
3. **The AI's anti-windup is never used in any drive,** so nobody knows if it works.
4. **We cannot say AI was faster.** Nobody used a stopwatch. [Here is how to measure it](compare/manual_vs_ai.md#how-to-prove-it-in-the-next-project).

## Folders

| Folder | What is inside |
|---|---|
| `manual/` | The hand-built model, unchanged, nine tests, and the [log of mistakes](manual/LOG.md) |
| `ai/` | The AI-built model, copied from [its own repo](https://github.com/Challa200Santhosh/cruise-control-mbd-simulink) |
| `learn/` | Seven lessons, the labelled copy of the hand-built model, the block reference |
| `labs/` | Ten labs, and a script that puts in nine faults |
| `compare/` | Same drives for both, measured data, 1,000 cars |
| `skills/` | What changes for engineers, prompts, a 12-week plan |
| `docs/` | The website |

## Run it
Needs MATLAB with Simulink and Stateflow. Built in R2024b.

```matlab
start_here          % open the labelled model and run it
run_everything      % all tests and the comparison, a few minutes
run_fault_tests     % nine faults, which ones are noticed?
```

The AI folder's own `run_demo` also needs Control System Toolbox and Simulink Control Design.

## How this was made
- **Hand-built model:** I placed every block, wire and state myself in 2 to 3 days. No AI agent edited it. An AI tutor explained the theory, checked my model and pointed out mistakes.
- **AI-built model:** built by Claude Code, connected to MATLAB, from a written specification.
- **Tests, labelled copy, lessons and website:** written with AI help. The labelled copy is made by a [script](learn/model/make_learning_model.m) from my model and passes the same nine tests.

## What it does not prove
Nobody has compared either model with a real car. The parameters are typical values. Generated code, sensor failures and real ECUs are not covered. The hand-built model has no long press for + and −, and its 30 km/h limit is not tested.

Challa Santhosh
