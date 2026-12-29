# 3. The engine: limits and delay

**You will learn:** why a perfect engine hides bad controllers.

$$ \tau \frac{dF}{dt} = F_{limited} - F $$

Again, solve for the derivative: $dF/dt = (F_{limited} - F)/\tau$, then integrate.

![Engine](../images/engine.png)

| Part | Value | Meaning |
|---|---|---|
| `force_limits` | −1500 to 4500 N | It can push hard but only brake gently |
| `divide_by_tau` | τ = 0.3 s | The delay |
| `force_integrator` | starts at 376 N | The car is already rolling at 80 km/h |

After a step in the request:

| Time after the step | Force reached |
|---|---|
| 0.05 s | 15% |
| 0.3 s | 63% |
| 0.9 s | 95% |

## Two consequences
- **The brake test.** Cruise commands 0 N at once (REQ-04 passes). The engine still gives 85% of its force after 50 ms. The requirement is about the *command*, so be careful what you claim.
- **The limit you didn't set.** After the driver releases the pedal at 92 km/h, the controller asks for −2 m/s². That needs about −2560 N, but only −1500 N exists. The car slows down at about 1.3 m/s².

**Check yourself:** the supplier delivers an engine with τ = 0.8 s. Your tests were done with 0.3 s. Are they still valid?

<details><summary>Answer</summary>

No. Both the hand-built and the AI-built controller then overshoot by more than 1.4 km/h in the 80 to 90 drive, and the limit is 0.5. See [the comparison](../../compare/manual_vs_ai.md).
</details>

Next: [4. The controller](04_the_controller.md)
