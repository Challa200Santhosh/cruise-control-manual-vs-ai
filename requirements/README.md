# Requirements

Both models are built from the same list. Full text with all details: [ai/docs/SPEC.md](../ai/docs/SPEC.md).

## What it must do, and who proves it

| ID | Requirement | By hand: block | By hand: test | By AI: part | By AI: test |
|---|---|---|---|---|---|
| REQ-01 | Engage only if CC is on, SET pressed, 30 to 130 km/h, brake off | `mode_logic`, StandBy to Engaged | `test_REQ01` | `CC_ModeLogic` | TC-01, TC-02 |
| REQ-02 | SET stores the speed, rounded to 1 km/h | `mode_logic` | `test_REQ02` | `CC_ModeLogic` | TC-01 |
| REQ-03 | + and − change it by 1 km/h, long press by 5, always 30 to 130 | `edge_plus`, `edge_minus`, `mode_logic` | `test_REQ03`, short press only | `SetSpeed_Mgr`, `CC_ModeLogic` | TC-03 |
| REQ-04 | Brake: off within 50 ms, cruise force 0 | `mode_logic`, `engaged` | `test_REQ04` | `CC_ModeLogic`, `Speed_Ctrl` | TC-04 |
| REQ-05 | RESUME goes back to the last set speed | `mode_logic` | `test_REQ05` | `CC_ModeLogic` | TC-05 |
| REQ-06 | 80 to 90: overshoot up to 5%, settled in 10 s | `pi_controller` | `test_REQ06` | `Speed_Ctrl` | TC-06 |
| REQ-07 | Never ask for more than ±2 m/s² | `comfort_limit` | `test_REQ07` | `Speed_Ctrl` | TC-06, TC-07 |
| REQ-08 | 5% hill: dip up to 3 km/h, back in 15 s | `pi_controller` | `test_REQ08` | `Speed_Ctrl` | TC-07 |
| REQ-09 | Pedal takes over, set speed kept, cruise comes back | `mode_logic` | `test_REQ09` | `CC_ModeLogic` | TC-08 |
| REQ-10 | Runs every 10 ms, anti-windup, no algebraic loop | `sample_speed`, `Kb_gain` | Seen in the model, no script | Whole `cc_controller` | Seen in the model |
| REQ-11 | Phase margin 50° or more, gain margin 6 dB or more | Not checked | None | `Speed_Ctrl` | `tune_pi` (64°, 36 dB) |

This table is called **traceability**. It answers two questions a reviewer always asks: "Where is this requirement built?" and "How do you know it works?"

## What is missing in the list
Nobody wrote **for which cars** it must work. Both models pass all their tests and still fail for many of [1,000 varied cars](../compare/README.md#1000-cars-that-are-not-perfect). A good next requirement:

> REQ-12: REQ-06 and REQ-08 shall hold for a weight of 1200 to 2200 kg and an engine delay of 0.1 to 0.8 s.

The numbers are an example. In a real project they come from measured vehicles.

## How to write one an AI agent cannot misread

| Weak | Strong | What changed |
|---|---|---|
| Brake switches cruise off quickly | Within 50 ms after the brake is pressed, cruise commands 0 N | A time, a signal, a value |
| Small overshoot | Overshoot up to 0.5 km/h for a step from 80 to 90 km/h on a flat road | A number and a situation |
| Works for all cars | 1200 to 2200 kg, engine delay 0.1 to 0.8 s | A range you can test |
