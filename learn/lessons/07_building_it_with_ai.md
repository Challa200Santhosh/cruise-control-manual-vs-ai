# 7. Building it with AI

**You will learn:** how the same system is built with an AI agent, and which decisions stay with you.

## How the AI version was made
An AI agent (Claude Code, connected to MATLAB) worked from a written specification, [SPEC.md](../../ai/docs/SPEC.md). It wrote scripts that create all models, so the project can be rebuilt with one command.

![AI-built system](../images/ai_system.png)

![AI-built controller](../images/ai_controller.png)

Compare this with the hand-built controller. The structure is good: three parts with clear jobs. But the control law is inside `Speed_Ctrl`, as [code](../../ai/build/fcn_Speed_Ctrl.m). You can't follow it with your finger. You must be able to read it.

## Can you read these lines?
```matlab
dv   = min(max(tgt - vref, -C.ramp*C.Ts), C.ramp*C.Ts);   % move the target slowly
vref = vref + dv;
a_ff = dv/C.Ts;                                           % the acceleration of the target
vrm  = vrm + C.Ts/P.tau*(vref - vrm);                     % where the car should be, engine delay included
e    = vrm - v_mps;                                       % compare with that, not with the final target
I    = I + C.Ki*C.Ts*e + C.Kb*C.Ts*(a_cmd_mps2 - a_uns);  % the same integrator you built by hand
```

The last line is `I_next = I_now + Ts * input` from lesson 4. If you have built it once, you recognise it at once. **That is the reason to build things by hand first.**

## A way of working that stays under your control

| Step | You | AI | Do not continue until |
|---|---|---|---|
| 1. Requirements | Write numbers and limits | Looks for gaps and contradictions | You can defend every number |
| 2. Hand calculation | One page: 376 N at 80 km/h, 735 N for the hill | - | You know what a right answer looks like |
| 3. Plan | Approve the structure | Proposes parts, signals, units | You can draw it from memory |
| 4. Build | Read it, part by part | Builds one part at a time | Your hand calculation matches |
| 5. Tests | Fix the limits, choose the faults | Writes the tests | Every test has failed once |
| 6. Independent check | Second model or other person | A new session that has not seen the design | Two separate answers agree |
| 7. Reality | Real ranges, real data | Runs the variations | You know where it stops working |

**The rule:** never let the same AI session write the design, the tests *and* the verdict. It will repeat its own misunderstanding three times.

## Three prompts to start with

**Gaps in the requirements**
> Read these requirements for a cruise control. Do not design anything. List what is missing, unclear or impossible to test. For each point, say which decision I have to make.

**One part at a time**
> Build only the vehicle model. Signals with units: input F_act_N, output v_mps. Before you build, show the equations as output = inputs, and tell me the steady force at 80 km/h. I will compare it with my own calculation.

**Attack the design**
> Here are the requirements and the finished model. You did not build it. Find a fault that all current tests would miss, and write a test that catches it.

**Check yourself:** the AI says "all 15 tests pass". What do you do next?

<details><summary>Answer</summary>

Break something and see which test fails. In this project you would find that removing the anti-windup changes nothing in any of the measured drives.
</details>

Next: [Manual and AI compared](../../compare/manual_vs_ai.md), then the [labs](../../labs/labs.md)
