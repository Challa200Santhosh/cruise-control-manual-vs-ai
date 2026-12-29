# Foundations on one page

Everything you need to understand this repo, and AI MBD, in short. Each part links to a place to learn more.

## 1. What MBD is
**Model-Based Design**: the model is the main document. You simulate it, test it, and generate code from it, before there is hardware.

| Step | Name | What runs | What it proves |
|---|---|---|---|
| 1 | MIL, model in the loop | Model of the software, model of the car | The idea works |
| 2 | SIL, software in the loop | Generated C code on your PC | The code does what the model does |
| 3 | PIL, processor in the loop | The code on the real chip | It also works on this chip, in time |
| 4 | HIL, hardware in the loop | The real ECU, a simulated car in real time | It works with real electronics and faults |
| 5 | Vehicle | Everything real | It works |

This repo covers step 1.

## 2. Physics and maths

| Idea | In one line | Where you see it |
|---|---|---|
| Newton | `F = m * a`, so `a = F / m` | `divide_by_mass` |
| Derivative | How fast something changes | Acceleration is the derivative of speed |
| Integral | Adding up many small changes | `speed_integrator`, `memory_I` |
| First-order lag | Moves towards its target, 63% after one τ | The engine, τ = 0.3 s |
| Units | 1 m/s = 3.6 km/h | `mps_to_kph` |

**The trick for any equation:** solve for the highest derivative, then integrate.

## 3. Control

| Word | Meaning | Without it |
|---|---|---|
| Feedback | Measure, compare, correct | The car slows down on a hill and nobody notices |
| Error | Target minus measured | Nothing to correct |
| P | Reacts to the error now | Slow |
| I | Remembers past errors | Never fully reaches the target on a hill |
| Saturation | A limit | Uncomfortable, or impossible for the engine |
| Windup | The memory grows while the limit is active | Overshoot |
| Feed-forward | Push you already know you need | The controller has to find it out first |
| Overshoot | How far you go past the target | You cannot say if the ride is comfortable |
| Settling time | When you stay close to the target | You cannot say if it is fast enough |
| Margins | How much delay or gain the loop can take before it swings | You don't know how close to the edge you are |

## 4. State logic

| Word | Meaning |
|---|---|
| State | What the system is doing now, one at a time |
| Transition | A rule for changing state: `[when]{do this}` |
| Edge | The moment a button goes from 0 to 1, not the time it is held |
| Hysteresis | Different limits for going in and out, so it does not flicker |
| Priority | Which rule is checked first. The brake wins over the pedal |

## 5. Simulink settings that matter

| Setting | Here | Rule of thumb |
|---|---|---|
| Solver type | Fixed-step | Needed when software runs at fixed times |
| Step | 0.001 s | At least 10 times smaller than the fastest thing you model |
| Controller sample time | 0.01 s | At least 10 times faster than the car reacts |
| Data type | double | Fine for simulation. Real ECUs often use smaller types |

Name blocks and wires with units. The industry rules for readable models are the [MAB modeling guidelines](https://www.mathworks.com/help/simulink/mab-modeling-guidelines.html).

## 6. Testing

| Word | Meaning |
|---|---|
| Requirement | A number and a situation, fixed before you see the result |
| Test | A script that measures and compares |
| Fault injection | Breaking something on purpose to see if the test notices |
| Regression | Running the old tests again after a change |
| Coverage | Which parts of the design the tests really used |
| Traceability | From each requirement to its block and its test, and back |
| Robustness | It still works when the car is not the one you assumed |

## 7. AI agents

| Word | Meaning |
|---|---|
| Model (LLM) | The AI that reads and writes text. Not to be confused with a Simulink model |
| Agent | An AI that uses tools in a loop: plan, act, look at the result, try again |
| Tool | Something the agent can do: read a model, add a block, run a simulation |
| MCP | Model Context Protocol, a standard plug between agents and tools such as MATLAB |
| Skill | A text file that teaches the agent how to do a job well |
| Context | What the agent can see now. What is not in it, the agent guesses |
| Specification | Your requirements, units and limits, written so the agent does not have to guess |
| Hallucination | A confident answer that is wrong |
| Human in the loop | You approve plans and important actions |

**How an agent builds a model:** it reads your specification, writes MATLAB commands, sends them to MATLAB through MCP, reads the result or the error, and repeats. It is fast because it does not click. It is risky because it never gets suspicious of its own assumptions.

## 8. Where to learn more

| Topic | Resource | Cost |
|---|---|---|
| Simulink | [Simulink Onramp](https://matlabacademy.mathworks.com/details/simulink-onramp/simulink) | Free |
| State charts | [Stateflow Onramp](https://matlabacademy.mathworks.com/details/stateflow-onramp/stateflow) | Free |
| Control in Simulink | [Control Design Onramp](https://matlabacademy.mathworks.com/details/control-design-onramp-with-simulink/controls) | Free |
| Control, step by step | [Control Tutorials for MATLAB and Simulink](https://www.mathworks.com/campaigns/products/control-tutorials.html) | Free |
| Control, the book | [Feedback Systems, Åström and Murray](https://www.cds.caltech.edu/~murray/amwiki/). Cruise control is a [running example](https://www.cds.caltech.edu/~murray/amwiki/Cruise_control.html) | Free online edition |
| Clean models | [MAB modeling guidelines](https://www.mathworks.com/help/simulink/mab-modeling-guidelines.html) | Free |
| Agents and MATLAB | [Guide to agentic AI with MATLAB and Simulink](https://www.mathworks.com/campaigns/offers/next/agentic-ai-with-matlab.html) | Free |
| Agent tools for Simulink | [Simulink Agentic Toolkit](https://github.com/matlab/simulink-agentic-toolkit) | Free, needs a Simulink licence |

The order in which to use them: [From manual MBD to AI MBD](../skills/README.md)
