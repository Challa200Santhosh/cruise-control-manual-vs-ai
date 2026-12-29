# Built by hand

`Cruise_control_manual.slx` is the original, exactly as it was built. To read it, use the **labelled copy**: run `start_here`.

![Labelled copy](../learn/images/system.png)

| Part | Picture | Lesson |
|---|---|---|
| Mode logic | [Chart](../learn/images/chart_manual.png) | [5](../learn/lessons/05_the_mode_logic.md) |
| Controller | [Picture](../learn/images/controller.png), [PI part](../learn/images/pi_controller.png) | [4](../learn/lessons/04_the_controller.md) |
| Engine | [Picture](../learn/images/engine.png) | [3](../learn/lessons/03_the_engine.md) |
| Vehicle | [Picture](../learn/images/vehicle.png) | [2](../learn/lessons/02_the_car.md) |

## One drive

![Full drive](images/full_system_test.png)

SET at 2 s, + at 5 s, pedal from 10 to 15 s, brake at 20 s, RESUME at 25 s, − at 28 s.

## Files

| File | What it does |
|---|---|
| `manual_params.m` | Every number the model and the tests use |
| `test_REQ01.m` to `test_REQ09.m` | One test per requirement |
| `run_all_tests.m` | Runs all nine, writes [test_results.md](test_results.md) |
| `value_at.m` | Reads a logged signal at a given time |
| [`LOG.md`](LOG.md) | Nine mistakes and how they were found |

## Not included
Long press (5 km/h), stability margins, a test for the lower limit of 30 km/h, and braking force: the brake only switches cruise off.

Same system by AI: [ai/](../ai/README.md). Side by side: [compare/](../compare/README.md)
