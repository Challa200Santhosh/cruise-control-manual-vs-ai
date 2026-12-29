# 5. The mode logic

**You will learn:** states, edges, priorities, and how to turn a sentence into a condition.

![Chart](../images/chart_manual.png)

| State | `mode` | `engaged` | Meaning |
|---|---|---|---|
| OFF | 0 | 0 | Main switch off |
| StandBy | 1 | 0 | Waiting, remembers the last set speed |
| Engaged | 2 | 1 | The controller may push |
| OverRide | 3 | 0 | The driver's pedal has taken over |

## From sentence to condition
"Engage only when CC is on, SET is pressed, the speed is 30 to 130 km/h and the brake is not pressed."

| Words | Condition |
|---|---|
| CC is on | We are already in StandBy, so it is true |
| SET is pressed | `set_press` |
| speed 30 to 130 | `v_kph>=30 && v_kph<=130` |
| brake is not pressed | `~brake` |

Together: `[set_press && v_kph>=30 && v_kph<=130 && ~brake]{v_set = round(v_kph);}`

Square brackets: *when*. Curly brackets: *do this on the way*.

## Three things beginners miss
1. **An edge, not a level.** You hold + for 0.2 s. The chart looks 20 times in that time. Without the `edge_plus` block, one press adds 20 km/h.
2. **Order matters.** In Engaged, the chart checks "switched off" first, then "brake", then "pedal". If the driver brakes and touches the pedal, the brake wins.
3. **Two limits, not one.** Override starts at 0.10 and ends at 0.05. With one limit, a trembling foot would switch the state many times a second. This is called hysteresis.

## Every variable needs a first value
`{v_set = 0;}` on the starting arrow. Without it, RESUME reads a value that was never written. Simulink stops with an error. In C code you might get a random number instead.

**Check yourself:** why does `v_set` not go back to 0 when the driver brakes?

<details><summary>Answer</summary>

RESUME needs it (REQ-05). StandBy changes only `mode` and `engaged`.
</details>

Next: [6. Testing](06_testing.md)
