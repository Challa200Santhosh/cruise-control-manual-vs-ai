# 7. Building it with AI

**You will learn:** how to set up an agent, how to lead it step by step, and which decisions stay with you.

## How the AI version was made

| Input | Tool | Output | Time |
|---|---|---|---|
| A written specification, [SPEC.md](../../ai/docs/SPEC.md) | Claude Code, connected to MATLAB | Scripts that build three models, a test bench and a report | 10 to 20 minutes (author's estimate, without writing the specification) |

![AI-built system](../images/ai_system.png)

The specification did most of the work: requirements with numbers, a structure, all parameters, and the test cases. **A good specification is the new "drawing the model".**

## Set it up
From the [Simulink Agentic Toolkit](https://github.com/matlab/simulink-agentic-toolkit) page. Check there for changes, it is updated often.

1. You need MATLAB R2023a or later with Simulink, and an AI agent such as Claude Code or GitHub Copilot.
2. Download `agenticToolkitInstaller.mltbx` from the releases page and open it.
3. In MATLAB: `setupAgenticToolkit("install")`
4. In each MATLAB session (Windows):
```matlab
addpath(fullfile(getenv('USERPROFILE'), '.matlab', 'agentic-toolkits', 'simulink'))
satk_initialize
```
5. First question to the agent: *"Describe the structure of the currently open model."* Compare the answer with what you know.

**Safety rules before you start:** give the agent only the project folder. Use Git, so you can undo everything. Never give it customer or company data without permission. Read what it wants to do before you allow it.

## Lead it in seven steps

| Step | You | AI | Go on only when |
|---|---|---|---|
| 1. Requirements | Write numbers, limits and ranges | Looks for gaps and contradictions | You can defend every number |
| 2. Hand calculation | 376 N at 80 km/h, 735 N for the hill | Nothing yet | You know what a right answer looks like |
| 3. Plan | Approve the structure | Proposes parts, signals, units | You can draw it from memory |
| 4. Build | Read it, part by part | Builds one part at a time | Your hand calculation matches |
| 5. Tests | Fix the limits, choose the faults | Writes the tests in a **new** session | Every test has failed once |
| 6. Independent check | Compare two answers | Another session, or a colleague | They agree |
| 7. Reality | Give real ranges and data | Runs a thousand variations | You know where it stops working |

**The rule:** never let the same AI session write the design, the tests *and* the verdict. It would repeat its own misunderstanding three times.

## Prompts you can copy

**1. Find gaps**
> Read these requirements for a cruise control. Do not design anything. List what is missing, unclear or impossible to test. For each point, say which decision I have to make.

**2. Plan first**
> Propose the structure: parts, signals with units, sample times, states. Do not build yet. List every decision you are making that is not in the requirements.

**3. Build one part**
> Build only the vehicle model. Input F_act_N, output v_mps. First show the equations as output = inputs and tell me the steady force at 80 km/h. Name every block and wire, with units. Lines must not overlap.

**4. Tests from the requirements only**
> Here are the requirements. You cannot see the model. Write one test per requirement, with a check that the situation really happened.

**5. Attack it**
> Here are the requirements and the finished model. You did not build it. Find a fault that all current tests would miss, and write a test that catches it.

## Can you read what it writes?
From [`fcn_Speed_Ctrl.m`](../../ai/build/fcn_Speed_Ctrl.m):
```matlab
dv   = min(max(tgt - vref, -C.ramp*C.Ts), C.ramp*C.Ts);   % move the target slowly
vref = vref + dv;
a_ff = dv/C.Ts;                                           % the acceleration of the target
vrm  = vrm + C.Ts/P.tau*(vref - vrm);                     % where the car should be, engine delay included
e    = vrm - v_mps;                                       % compare with that, not with the final target
I    = I + C.Ki*C.Ts*e + C.Kb*C.Ts*(a_cmd_mps2 - a_uns);  % the same integrator you built by hand
```
The last line is `I_next = I_now + Ts * input` from lesson 4. If you have built it once, you recognise it at once. **That is why you build by hand first.**

## What went wrong here, although all tests passed

| Problem | How it was found | What to ask for next time |
|---|---|---|
| The chart cannot be read | Opening it | "Labels must not overlap" |
| The anti-windup is never used | Comparing the highest request with the limit | "Show which parts no test uses" |
| Fails when the engine is slower | Changing the car, not the software | A range in the requirements |
| Decided what SET does while engaged, without saying so | Comparing both charts | "List every decision that is not in the requirements" |

**Check yourself:** the AI says "all 15 tests pass". What do you do next?

<details><summary>Answer</summary>

Break something and see which test fails. Then ask what no test uses, and for which cars it was tested.
</details>

Next: [Manual and AI compared](../../compare/README.md), then [From manual MBD to AI MBD](../../skills/README.md)
