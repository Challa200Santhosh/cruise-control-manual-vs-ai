# Manual and AI compared

Both models follow the [same specification](../ai/docs/SPEC.md). `run_comparison` drives them through the same four drives with the same car, in MATLAB R2024b. The measured values are in [comparison_results.md](comparison_results.md).

![Both cars](../docs/demo.gif)

*80 to 90 km/h after RESUME. The hand-built car is quicker, the AI-built car is smoother. The animation uses the website's copy of the equations, which matches Simulink to within 0.01 km/h.*

## Measured in Simulink

| Drive | Measured | Limit | Manual | AI |
|---|---|---|---|---|
| 80 to 90 | Overshoot | 0.5 km/h | 0.34 | **0.06** |
| 80 to 90 | Settling time | 10 s | **2.26 s** | 2.78 s |
| 80 to 90 | Hardest acceleration of the car | - | 1.71 m/s² | **1.04 m/s²** |
| 80 to 90 | Highest jerk (how suddenly it changes) | - | 6.1 m/s³ | **3.4 m/s³** |
| 5% hill | Dip | 3 km/h | 1.57 | 1.57 |
| 5% hill | Recovery | 15 s | 8.9 s | 8.9 s |
| 80 to 90, engine delay 0.8 s | Overshoot | 0.5 km/h | 1.47, **fails** | 1.44, **fails** |

## Why they differ
Both use the same gains (Kp = 1, Ki = 0.15, Kb = 2).

- **Manual:** the target jumps from 80 to 90. The error is large at once, the controller hits its 2 m/s² limit, and the anti-windup has to clean up.
- **AI:** the target walks from 80 to 90 at 1 m/s². The controller follows a moving target that already includes the engine delay. It never reaches the limit.
- **On the hill** they are the same, because neither knows about the hill. Only the PI part works there, and that part is identical.

The AI design is the better one for comfort. An experienced engineer would choose it too. The lesson is not "AI wins". The lesson is: **after building the simple version, you can explain why the other one is better.**

## 1,000 cars that are not perfect
Weight 1200 to 2200 kg, engine delay 0.1 to 0.8 s, drag and tyres ±20%. The controllers still believe 1500 kg and 0.3 s. Calculated with `random_cars.js` (needs Node.js), not in Simulink. The ranges are assumptions for teaching.

| Passes | Manual | AI |
|---|---|---|
| 80 to 90 (REQ-06) | 285 of 1000 | 544 of 1000 |
| 5% hill (REQ-08) | 1000 of 1000 | 1000 of 1000 |

Both had green tests. Both fail for many real cars. No requirement said for which cars it must work, so neither the human nor the AI checked it. **A missing requirement is not found by any test.**

## What the AI tests never checked
In all four drives the AI controller asks for at most 1.44 m/s². Its limit is 2. So its anti-windup is never used, and no result says whether it is right. In the calculated model you can remove it and nothing changes. In the hand-built model the same change makes REQ-06 fail.

## Work, not only results

| | Manual | AI |
|---|---|---|
| Time | 2 to 3 days (estimate, includes learning the theory) | Not recorded |
| What you see | About 80 blocks, every step visible | Three clear parts, the control law in 32 lines of code |
| Can be rebuilt from zero | No, the file is the source | Yes, one command |
| Long press for + and − | Not built | Built |
| Stability margins | Not checked | 64° and 36 dB |
| Tests | 9, plus [nine faults](../labs/fault_results.md) put in on purpose, eight noticed | 15 checks, no fault tests |
| Mistakes found on the way | [9 in the log](../manual/LOG.md) | Not recorded |
| What stays with you | You can explain every wire | Only what you read and checked |

**Is AI faster?** Probably, but this project cannot prove it. The AI time was not recorded, and the manual time includes learning. Feeling faster is not a measurement either: in a [controlled study in 2025](https://arxiv.org/abs/2507.09089), 16 experienced developers believed AI had made them about 20% faster, and were measured 19% slower. The same group's [2026 update](https://metr.org/blog/2026-02-24-uplift-update/) thinks newer tools do speed people up, but calls its own data weak.

### How to prove it in the next project
Use a stopwatch for both versions and fill this in. Do the AI version *second* on one half of the parts and *first* on the other half, or you measure learning instead of AI.

| Step | Manual [min] | AI: writing the task | AI: running | AI: checking and fixing | Faults found later |
|---|---|---|---|---|---|
| Vehicle | | | | | |
| Controller | | | | | |
| Mode logic | | | | | |
| Tests | | | | | |

"Faster with better quality" is true when the sum of the three AI columns is smaller **and** the last column is not larger.
