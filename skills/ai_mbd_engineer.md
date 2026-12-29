# Becoming an AI + MBD engineer

**In one sentence:** someone who can build a control system by hand, lets AI do most of the building, and can prove that the result is right.

The job title is not fixed. You'll see "AI MBD engineer", "agentic AI expert for model-based engineering" and "AI engineer, automotive". Search for the skills, not the title.

## What is changing in the industry

| Before | Now | Why |
|---|---|---|
| Place blocks by hand | An agent reads, builds and tests Simulink models | MathWorks publishes a [Simulink Agentic Toolkit](https://github.com/matlab/simulink-agentic-toolkit) that connects AI agents such as Claude Code to Simulink |
| Search the documentation | Ask inside the tool | [Simulink Copilot](https://www.mathworks.com/help/simulink-copilot/get-started-with-simulink-copilot.html) explains models and errors |
| Tests come at the end | Tests and variations are cheap, so they come first | Running a simulation costs little, judging it still costs time |
| Value = building | Value = deciding and proving | Building gets cheaper. Being wrong does not |

**Fast does not mean finished.** In [SimuVerity](https://arxiv.org/abs/2610.02304), a 2026 benchmark with 101 Simulink tasks, the best of six agent systems scored 42.86 overall. The authors also found that a model can look like the reference and still perform badly. The toolkit page itself tells you to review tool calls and keep a human in the loop.

**The rules did not change.** ISO 26262 still asks for evidence: requirements, reviews, tests, and confidence in the tools you use. ISO/PAS 8800 covers AI *inside* the car. An AI that helps you *build* the car is a tool, and you answer for its output.

## The skills

| | Skill | You have it when you can ... | Practise here |
|---|---|---|---|
| **Foundation** | Physics to blocks | turn an equation into output = inputs and get 376 N on paper | Lessons 2, 3 |
| | Control | explain P, I, windup and feed-forward without notes | Lesson 4, labs 4, 5 |
| | State logic | turn a requirement sentence into a transition | Lesson 5, labs 2, 3 |
| | Units and sample times | find a km/h or m/s mistake by reading the wires | Lesson 1 |
| **Proof** | Requirements | find the missing one ("for which cars?") | [1,000 cars](../compare/manual_vs_ai.md#1000-cars-that-are-not-perfect) |
| | Test design | show each test failing once | Lesson 6, labs 6, 7 |
| | MIL, SIL, PIL, HIL | say what each step proves and what it doesn't | Lesson 6 |
| **AI** | Write a specification for an agent | get the right part on the first or second try | Lab 10 |
| | Read generated code and models | explain every line of `fcn_Speed_Ctrl.m` | Lesson 7 |
| | Split the work | keep design, tests and verdict in separate hands | Lesson 7 |
| | Connect tools | set up MCP, agent skills, scripts and CI | The agentic toolkits |
| | Measure AI | say how long it took and what it got wrong | [Stopwatch table](../compare/manual_vs_ai.md#how-to-prove-it-in-the-next-project) |
| **People** | Decide and explain | tell a delivery team what is proven and what isn't | The template below |

Two groups of jobs need different depth in the AI rows:
- **MBD engineer who uses AI:** deep foundation and proof, good AI use. This repo is for you.
- **AI engineer who builds MBD tools:** also strong software skills. One [2026 posting](https://eu-recruit.com/jobs/agentic-ai-expert-for-model-based-engineering/) asks for Python and Java, LLM APIs, MCP servers, multi-agent systems, RAG and regression testing, plus knowledge of block diagrams and state machines.

## How to build this cruise control with AI, faster and with proof

| Step | Rule | Who |
|---|---|---|
| 1 | Write requirements with numbers, **including the range of cars** | You |
| 2 | Calculate three numbers by hand: 376 N to hold 80, 735 N for the hill, 1.76 km/h without memory | You |
| 3 | Ask AI for a plan with signals and units. Approve it | Both |
| 4 | Build one part, compare with your number, then the next | AI builds, you check |
| 5 | A **new** session writes tests from the requirements only | AI |
| 6 | Put in faults. Every test must fail once | AI runs, you choose the faults |
| 7 | Run 1,000 cars. Find where it stops working | AI |
| 8 | Write what is proven and what isn't. Sign it | You |

Steps 2, 6 and 8 are where quality comes from. They are also the steps people skip.

## What to tell a delivery team
> **Proven:** nine requirements in simulation. Nine faults were put in on purpose. The tests noticed eight.
> **Range:** tested for a car of 1500 kg and an engine delay of 0.3 s. In a calculation with 1,000 varied cars, about half did not meet REQ-06.
> **Not proven:** generated code, real ECU, sensor failures, real car.
> **I decided:** ... because ...
> **Next step to reduce the risk:** ...

People trust someone who says where it stops working.

## A 12-week plan

| Weeks | Do | Show at the end |
|---|---|---|
| 1, 2 | Lessons 1 to 6, labs 1 to 8 | Explain the whole model in 10 minutes, without notes |
| 3, 4 | EV motor controller by hand. Requirements first | Nine tests, each with a fault |
| 5, 6 | The same motor with an agent, with a stopwatch | The filled time table |
| 7, 8 | Robustness: improve the cruise control until 900 of 1,000 cars pass | Before and after |
| 9, 10 | Generate C code, compare it with the model (SIL). Needs Embedded Coder or Simulink Coder | A table: model against code |
| 11 | Agent setup: a skill or script that runs your fault tests automatically | One command, one report |
| 12 | Write and present | A 5-minute video and one page of evidence |

## Questions you should be able to answer in an interview
1. Why does the car stay 1.77 km/h too slow on a hill without the integral?
2. Your AI wrote 15 tests and all pass. Why don't you believe it yet?
3. Which decision in this project did you not leave to the AI, and why?
4. What would you test first on a real car?
5. Where does your controller stop working?
