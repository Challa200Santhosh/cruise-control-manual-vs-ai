# 1. What cruise control has to do

**You will learn:** the two questions every cruise control answers, and why we write requirements before we place a block.

## Two questions

| Question | Who answers it | Block in the model |
|---|---|---|
| **May** I push the car now? | Mode logic | `mode_logic` |
| **How hard** must I push? | Controller | `controller` |

Keep them apart. When you look for a mistake later, you'll know where to look: a car that pushes at the wrong moment is a logic problem, and a car that swings around 90 km/h is a controller problem.

## The loop

![The whole system](../images/system.png)

Read it from left to right:

1. The driver presses **SET**.
2. The mode logic checks the rules, stores 80 km/h and says "you may push" (`engaged = 1`).
3. The controller compares the target speed with the real speed and asks for a force.
4. The engine delivers that force, a little late and never more than it can.
5. The force changes the speed of the car.
6. The speed **goes back** to the controller. This is the feedback.

Without step 6 the controller would be blind. On a hill the car would slow down and nobody would notice.

## The requirements

| ID | In short |
|---|---|
| REQ-01 | Engage only if CC is on, SET is pressed, speed is 30 to 130 km/h and the brake is off |
| REQ-02 | SET stores the current speed, rounded to 1 km/h |
| REQ-03 | + and − change it by 1 km/h, always between 30 and 130 (long press, 5 km/h: only in the AI model) |
| REQ-04 | The brake switches cruise off within 50 ms, and cruise commands 0 N |
| REQ-05 | RESUME goes back to the last set speed |
| REQ-06 | 80 to 90 km/h: overshoot up to 0.5 km/h, settled within 10 s |
| REQ-07 | Cruise never asks for more than ±2 m/s² |
| REQ-08 | 5% hill: drops up to 3 km/h, back within 15 s |
| REQ-09 | The driver's pedal takes over, the set speed is kept, cruise comes back |

Full text: [ai/docs/SPEC.md](../../ai/docs/SPEC.md). Both models are built from it.

**Why first?** If you choose the limits after you see the result, every result looks good.

## Do it
Run `start_here` in MATLAB. Then find these six blocks in the model: `set_button`, `mode_logic`, `kph_to_mps`, `controller`, `engine`, `vehicle`.

**Check yourself:** which block would you open first if the car keeps pushing while the driver brakes?

<details><summary>Answer</summary>

`mode_logic`. It is about *may I push*, not *how hard*. Then check the wire `engaged` to the controller.
</details>

Next: [2. The car](02_the_car.md)
