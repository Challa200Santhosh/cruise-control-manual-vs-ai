# 2. The car: from force to speed

**You will learn:** how one equation becomes blocks, and how to choose the solver.

## The equation

$$ m \frac{dv}{dt} = F_{engine} - F_{roll} - F_{hill} - F_{drag} $$

In words: what is left of the engine force after the losses changes the speed.

| Force | Formula | At 80 km/h, flat road |
|---|---|---|
| Rolling resistance | $C_{rr}\, m\, g \cos\theta$ | 177 N |
| Hill | $m\, g \sin\theta$ | 0 N (735 N on a 5% hill) |
| Air drag | $k_{drag}\, v^2$ | 200 N |

So holding 80 km/h on a flat road needs 177 + 200 = **376 N** (rounded).

## Turn it into "output = inputs"

A block needs its output on the left side:

1. $a = (F_{engine} - F_{roll} - F_{hill} - F_{drag}) / m$
2. $v = v_0 + \int a\, dt$

Line 1 is a Sum and a Gain `1/m`. Line 2 is an Integrator that starts at `v0`. That is the whole trick for any physical system: solve for the highest derivative, then integrate.

![Vehicle](../images/vehicle.png)

## What an integrator does

It adds up many small changes. Every 1 ms: `v = v + a * 0.001`. If `a` is 0, `v` stays as it is. That is why a car with balanced forces keeps its speed.

## Solver settings

| Setting | Value | Why |
|---|---|---|
| Type | Fixed-step | The controller runs at fixed times, so the simulation must hit those times |
| Solver | ode4 | Looks four times inside each step, so it is accurate |
| Step | 0.001 s | The fastest thing in the car is the 0.3 s engine. A step 300 times smaller is safe |
| Stop time | 60 s | Long enough for the slowest test |

## Mistakes that look right
- **`v0 * v` instead of `v * v`.** Perfect at 80 km/h, wrong everywhere else. Test a model away from its starting point.
- **`acos` instead of `cos`.** This happened in this project. The hill test still passed (78.44 against 78.43 km/h). Only the engine force showed it: 1204 instead of 1111 N.

**Check yourself:** you double the mass. What happens to the speed on a flat road if the engine force stays at 376 N?

<details><summary>Answer</summary>

It slowly drops. Rolling resistance doubles to 353 N, so the losses (553 N) are now larger than the push.
</details>

Next: [3. The engine](03_the_engine.md)
