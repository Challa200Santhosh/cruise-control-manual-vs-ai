# 4. The controller: P, I, limits and feed-forward

**You will learn:** what each part adds, and what goes wrong without it.

![PI controller](../images/pi_controller.png)

## Step by step

| Step | Equation | What it adds | Without it |
|---|---|---|---|
| Error | `error = target - speed` | The question | Nothing to correct |
| P | `P = Kp * error` | Reacts now | Slow |
| I | `I_next = I_now + Ts * Ki * error` | Remembers | On a hill the car stays 1.77 km/h too slow, forever |
| Limit | between −2 and +2 m/s² | Comfort | Asks for almost 3 m/s² |
| Anti-windup | `+ Ts * Kb * (limited - unlimited)` | Stops the memory while the limit is active | Overshoot 1.45 instead of 0.20 km/h |
| Feed-forward | `+ k_drag * v^2 + Crr*m*g` | Gives the known losses at once | The memory has to learn them first |

Last step: force = mass × acceleration, `F = m * a_request + feed-forward`.

## Why P alone cannot hold a hill
The hill needs 735 N all the time. P gives `m * Kp * error`. If the error becomes 0, P gives 0 N, and the car slows down again. It settles where the error is just big enough: 735 / 1500 = 0.49 m/s = 1.76 km/h.

The integral keeps growing until the error is 0, and then **holds** its value.

## The integrator, built by hand
`I_next = I_now + Ts * input`

- `times_Ts`: how much changes in one 10 ms step
- `I_next`: old value plus change
- `memory_I`: a Unit Delay. It holds the value until the next step

This is what the ready-made Discrete-Time Integrator does inside, and it is exactly what the C code on an ECU does.

## Windup, in one picture in your head
You push a stuck door harder and harder. It opens suddenly and you fall in. The memory collected effort that could not be used. Anti-windup says: "your wish was not granted, stop collecting."

![Controller](../images/controller.png)

## The AI's controller

![AI speed control](../images/ai_speed_control.png)

You already know most of it. The gains are the same. Three parts are new (orange):

| Part | Equation, every 10 ms | In words |
|---|---|---|
| `ramp` | `vref = vref + limit(target - vref, 0.01)` | The target walks at 1 m/s² instead of jumping |
| `target_acceleration` | `a_ff = change of vref / 0.01` | "The target is moving, so push now" |
| `engine_model` | `vrm = vrm + 0.01/0.3 * (vref - vrm)` | Where the car should be, engine delay included |

**What changes:** by hand, the error jumps to 10 km/h and the request hits the 2 m/s² limit. By AI, the error stays near 0 and the request stays near 1 m/s².

![80 to 90](../../compare/figures/resume_80_to_90.png)

| 80 to 90 | By hand | By AI |
|---|---|---|
| Overshoot | 0.34 km/h | 0.06 km/h |
| Settled after | 2.26 s | 2.78 s |
| Weak point | Needs its anti-windup | Trusts that the engine needs 0.3 s |

**Try it:** which one is better for a delivery van with a slow engine? Move the engine delay on the [website](https://challa200santhosh.github.io/cruise-control-manual-vs-ai/).

**Check yourself:** in which test does the anti-windup do nothing at all?

<details><summary>Answer</summary>

The 5% hill. The request stays below 0.6 m/s², so the limit is never active. A test only checks the parts it uses.
</details>

Next: [5. The mode logic](05_the_mode_logic.md)
