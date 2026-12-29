# The hand-built model

`Cruise_control_manual.slx` is the original, exactly as it was built. For reading, use the [labelled copy](../learn/model/).

![Full drive](images/full_system_test.png)

| File | What it does |
|---|---|
| `manual_params.m` | Every number the model and the tests use |
| `test_REQ01.m` to `test_REQ09.m` | One test per requirement |
| `run_all_tests.m` | Runs all nine, writes `test_results.md` |
| `value_at.m` | Reads a logged signal at a given time |
| `LOG.md` | Nine mistakes and how they were found |

Limits: long press (5 km/h) is not built, the 30 km/h limit is not tested, and the brake only switches cruise off.
