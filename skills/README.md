# From manual MBD to AI MBD

**An AI MBD engineer** can build a control system by hand, lets AI do most of the building, and can prove that the result is right.

Job titles vary: "AI MBD engineer", "agentic AI expert for model-based engineering", "AI engineer, automotive". Search for the skills, not the title.

## What moves, step by step

| Work | By hand | With AI | Your new job | Learn it here |
|---|---|---|---|---|
| Requirements | Write and discuss | AI finds gaps | Write so that nothing can be misread | [Requirements](../requirements/README.md) |
| Plant model | Equation to blocks | AI builds it from your equation | Check it with one hand calculation | [Lesson 2](../learn/lessons/02_the_car.md) |
| Controller | Try, tune, repeat | AI proposes structures | Choose, and say why | [Lesson 4](../learn/lessons/04_the_controller.md) |
| State logic | Draw every arrow | AI writes the chart | Check priorities and hidden decisions | [Lesson 5](../learn/lessons/05_the_mode_logic.md) |
| Tests | A few, at the end | Many, from the start | Set limits, put in faults | [Lesson 6](../learn/lessons/06_testing.md) |
| Robustness | Often skipped | Thousands of cars | Give real ranges, read the failures | [1,000 cars](../compare/README.md#1000-cars-that-are-not-perfect) |
| Documents | Written afterwards | Written along the way | Check that they are true | [Lesson 7](../learn/lessons/07_building_it_with_ai.md) |
| Release | You sign | You sign | Nothing changes here | [What to tell a team](#what-to-tell-a-delivery-team) |

**Why the industry moves:** building becomes cheap, being wrong does not. In this project, AI built in 10 to 20 minutes what took 2 to 3 days by hand. MathWorks now offers an [agent toolkit](https://github.com/matlab/simulink-agentic-toolkit) and [Simulink Copilot](https://www.mathworks.com/help/simulink-copilot/get-started-with-simulink-copilot.html).

**Why engineers are still needed:** in [SimuVerity](https://arxiv.org/abs/2610.02304), a 2026 benchmark with 101 Simulink tasks, the best of six agent systems reached an overall score of 42.86. Its authors also saw that a model can look like the reference and still perform badly, or work and be very hard to read. The AI chart in this repo is an example.

## The path

Do the levels in order. Each one has a test you can give yourself.

### Level 1: Foundations
| Learn | Manual or course | Practise here | You are ready when |
|---|---|---|---|
| Simulink | [Simulink Onramp](https://matlabacademy.mathworks.com/details/simulink-onramp/simulink) (free) | Lesson 2 | You build the vehicle from an empty page |
| Control | [Control Design Onramp](https://matlabacademy.mathworks.com/details/control-design-onramp-with-simulink/controls) (free), [Control Tutorials](https://www.mathworks.com/campaigns/products/control-tutorials.html) | Lesson 4, labs 4 and 5 | You explain P, I and windup without notes |
| State logic | [Stateflow Onramp](https://matlabacademy.mathworks.com/details/stateflow-onramp/stateflow) (free) | Lesson 5, labs 2 and 3 | You turn a sentence into a transition |
| Theory | [Feedback Systems](https://www.cds.caltech.edu/~murray/amwiki/) (free book, uses cruise control as an example) | [Foundations](../learn/foundations.md) | You know why delay is dangerous |

### Level 2: Proof
| Learn | Manual or course | Practise here | You are ready when |
|---|---|---|---|
| Requirements and traceability | [Our table](../requirements/README.md) as a template | Requirements | You find the missing requirement |
| Tests that can fail | [Lesson 6](../learn/lessons/06_testing.md) | Labs 6 to 8 | Each test you write has failed once |
| Readable models | [MAB guidelines](https://www.mathworks.com/help/simulink/mab-modeling-guidelines.html) | The labelled copy | A colleague reads your model without you |
| Tests on every change | [MATLAB Actions](https://github.com/matlab-actions/setup-matlab) | [tests.yml](../.github/workflows/tests.yml) in this repo | GitHub runs your tests for you |

### Level 3: AI
| Learn | Manual or course | Practise here | You are ready when |
|---|---|---|---|
| How agents work | [Guide to agentic AI with MATLAB and Simulink](https://www.mathworks.com/campaigns/offers/next/agentic-ai-with-matlab.html) | [Foundations, part 7](../learn/foundations.md#7-ai-agents) | You explain agent, tool, MCP and skill |
| Agents in Simulink | [Simulink Agentic Toolkit](https://github.com/matlab/simulink-agentic-toolkit) | Lesson 7 | The agent describes your open model correctly |
| Specifications for agents | [SPEC.md](../ai/docs/SPEC.md) as an example | Lab 10 | The agent builds the right part in one or two tries |
| Reading generated code | [`fcn_Speed_Ctrl.m`](../ai/build/fcn_Speed_Ctrl.m) | Lesson 7 | You draw it as blocks |

### Level 4: Mastery
| Learn | Manual or course | Practise here | You are ready when |
|---|---|---|---|
| Your own skills and tools for agents | [Building with agent skills](https://modelcontextprotocol.io/docs/develop/build-with-agent-skills) | Turn `run_fault_tests` into a skill | Any agent in your team can run your checks |
| Separate roles | [Lesson 7](../learn/lessons/07_building_it_with_ai.md#lead-it-in-seven-steps) | One session builds, one tests, one attacks | Your attacker finds a real fault |
| Robustness | [random_cars.js](../compare/random_cars.js) | Improve the controller until 900 of 1,000 cars pass | You can say where it stops working |
| Code and hardware | SIL, PIL and HIL in [Foundations, part 1](../learn/foundations.md#1-what-mbd-is) | Generate C code, compare it with the model | Model and code give the same numbers |

## Two directions

| Direction | Daily work | Go deep in | Also needed |
|---|---|---|---|
| MBD engineer who uses AI | Vehicle functions, tests, release | Levels 1, 2 and 3 | Safety standards such as ISO 26262 |
| AI engineer who builds MBD tools | Agents, tools, pipelines for engineers | Levels 3 and 4 | Python, LLM APIs, MCP servers, retrieval, evaluation |

An example of the second: a [2026 posting](https://eu-recruit.com/jobs/agentic-ai-expert-for-model-based-engineering/) for an "Agentic AI expert for Model-Based Engineering" asks for Python and Java, LLM APIs, MCP servers, multi-agent systems and regression testing, plus knowledge of block diagrams and state machines.

## A 12-week plan

| Weeks | Level | Do | Show at the end |
|---|---|---|---|
| 1 to 3 | 1 | Lessons 1 to 5, labs 1 to 5, three Onramps | Explain the hand-built model in 10 minutes, without notes |
| 4 and 5 | 2 | Lesson 6, labs 6 to 9 | A new test that finds the `acos` fault |
| 6 and 7 | 3 | Lesson 7, lab 10 | One part rebuilt with AI, and a list of its hidden decisions |
| 8 and 9 | 3 | A second system, such as an EV motor: by hand, then with AI | Both, same tests, with measured times |
| 10 and 11 | 4 | Improve robustness, make one agent skill | Before and after, with 1,000 variations |
| 12 | 4 | Write and present | A 5-minute video and one page of evidence |

## How to claim "faster and better" honestly
Write down four things for each part, by hand and with AI:
1. Minutes to write the task
2. Minutes to build
3. Minutes to check and fix
4. Faults found later

AI is faster when 1 + 2 + 3 is smaller. It is better when 4 is not larger. For this project, the author estimates 2 to 3 days by hand and 10 to 20 minutes for the AI build. Checking time was not measured separately, so measure it in your next one.

## What to tell a delivery team
> **Proven:** nine requirements in simulation. Nine faults were put in on purpose, the tests noticed eight.
> **Range:** tested for a car of 1500 kg and an engine delay of 0.3 s. In a calculation with 1,000 varied cars, about half did not meet REQ-06.
> **Not proven:** generated code, real ECU, sensor failures, real car.
> **Decided by me:** a smooth start is worth 0.5 s more settling time.
> **Next step:** agree the range of cars, then repeat.

People trust someone who says where it stops working.

## Questions to be ready for
1. Why does the car stay 1.77 km/h too slow on a hill without the integral?
2. Your AI wrote 15 tests and all pass. Why don't you believe it yet?
3. What did the AI decide without telling you?
4. Why is the AI's controller smoother, and what does it trust too much?
5. Where does your controller stop working?
