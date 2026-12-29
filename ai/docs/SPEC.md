# SPEC — Conventional Cruise Control (CC) using Model-Based Design

**Status:** FROZEN v1.0 · **Tooling:** MATLAB/Simulink R2024b Update 10, Stateflow, Control System Toolbox, Simulink Control Design (optional if present: Simulink Test, Requirements Toolbox, Simulink Check, Simulink Coverage, Embedded Coder — detect, never assume)

Purpose: a small but complete MBD example — requirements → architecture → plant → controller design → mode logic → integration → MIL verification → report — with traceability at every step.

---

## 1. Requirements (single source of truth)

| ID | Requirement | Verification |
|---|---|---|
| REQ-01 | CC shall engage only when CC_ON is active, SET is pressed, vehicle speed is 30–130 km/h, and brake is not pressed. | TC-01, TC-02 |
| REQ-02 | On SET, the set speed shall equal the current vehicle speed (rounded to 1 km/h). | TC-01 |
| REQ-03 | Each ACCEL (+) / DECEL (−) press shall change set speed by +/−1 km/h (short press) and +/−5 km/h (long press ≥ 0.8 s), limited to 30–130 km/h. | TC-03 |
| REQ-04 | Pressing the brake pedal shall disengage CC within 50 ms and command zero traction force from CC. | TC-04 |
| REQ-05 | RESUME shall re-engage CC to the last set speed if the conditions in REQ-01 hold. | TC-05 |
| REQ-06 | For a 10 km/h set-speed step at 80 km/h on flat road: overshoot ≤ 5 %, settling time (±0.5 km/h) ≤ 10 s, steady-state error ≤ 0.5 km/h. | TC-06 |
| REQ-07 | Commanded longitudinal acceleration from CC shall be limited to −2.0 … +2.0 m/s² (comfort). | TC-06, TC-07 |
| REQ-08 | On a 0 → 5 % uphill grade step at 80 km/h, speed deviation shall be ≤ 3 km/h and recover to within 0.5 km/h in ≤ 15 s. | TC-07 |
| REQ-09 | Driver accelerator override (pedal > 10 %) shall suspend CC (OVERRIDE) without losing set speed; CC resumes automatically when pedal < 5 %. | TC-08 |
| REQ-10 | Controller shall be discrete, fixed-step 10 ms, with integrator anti-windup, and contain no algebraic loops. | Model check |
| REQ-11 | Closed-loop linear stability margins at 50/80/120 km/h: phase margin ≥ 50°, gain margin ≥ 6 dB. | Design report |

---

## 2. Architecture

```
cc_system.slx  (top / test harness, variable inputs from scenario)
├── Driver_Inputs        (scenario: CC_ON, SET, RESUME, ACCEL, DECEL, brake, accel pedal, grade)
├── cc_controller.slx    (Model Reference — the "software"; discrete 10 ms)
│     ├── CC_ModeLogic   (Stateflow chart)
│     ├── SetSpeed_Mgr   (button handling, limits, rate limiter)
│     └── Speed_Ctrl     (PI with back-calculation anti-windup + accel limiter + feed-forward)
└── plant_vehicle.slx    (Model Reference — continuous, variable-step or fixed 1 ms)
      ├── Powertrain_Actuator  (first-order lag on force + saturation)
      └── Longitudinal_Dyn     (vehicle equations below)
```
Interfaces via **bus objects** defined in `data/cc_buses.m` (`DriverBus`, `CCOutBus`, `VehStateBus`). All parameters in a Simulink data dictionary `data/cc_data.sldd` (fall back to `data/cc_params.m` + base workspace only if dictionary creation fails — log it).

### 2.1 Mode logic (Stateflow)
States: `OFF` → `STANDBY` (CC_ON) → `ENGAGED` (SET/RESUME and REQ-01 conditions) → `OVERRIDE` (accel pedal > 10 %) → back to `ENGAGED` (pedal < 5 %); `ENGAGED`/`OVERRIDE` → `STANDBY` on brake or speed out of range; any → `OFF` on CC_ON off. Outputs: `cc_active`, `mode_enum` (Simulink.IntEnumType `CCMode`).

### 2.2 Speed controller
- Error e = v_set − v (m/s); PI: a_cmd = Kp·e + Ki·∫e, plus grade/drag feed-forward optional (document if used).
- Accel limit ±2 m/s² (REQ-07); back-calculation anti-windup gain Kb.
- Force command F_cmd = m·a_cmd + F_drag_est (feed-forward), saturated to actuator limits.
- When not ENGAGED: output 0 and reset integrator to bumpless value.

---

## 3. Plant parameters (frozen)

| Parameter | Symbol | Value |
|---|---|---|
| Vehicle mass | m | 1500 kg |
| Drag coefficient | C_d | 0.30 |
| Frontal area | A | 2.2 m² |
| Air density | ρ | 1.225 kg/m³ |
| Rolling resistance | C_rr | 0.012 |
| Gravity | g | 9.81 m/s² |
| Actuator time constant | τ | 0.30 s |
| Max traction force | F_max | 4500 N |
| Max CC braking force (engine braking only) | F_min | −1500 N |
| Controller sample time | Ts | 0.01 s |

Dynamics:
```
m·dv/dt = F_act − ½·ρ·C_d·A·v² − C_rr·m·g·cos(θ) − m·g·sin(θ)
τ·dF_act/dt = sat(F_cmd, F_min, F_max) − F_act
θ = atan(grade/100)
```

---

## 4. Test cases (MIL)

| TC | Scenario | Pass criteria | Req |
|---|---|---|---|
| TC-01 | Accelerate to 60 km/h, CC_ON, SET | Engaged, v_set = 60, holds ±0.5 km/h | 01, 02 |
| TC-02 | SET at 25 km/h and at 135 km/h | Stays STANDBY | 01 |
| TC-03 | Engaged at 80; 3 short ACCEL, 1 long DECEL | v_set = 83 → 78; limits respected at 130/30 | 03 |
| TC-04 | Engaged at 80, brake at t = 20 s | STANDBY ≤ 50 ms, CC force = 0 | 04 |
| TC-05 | After TC-04, RESUME | Re-engaged to 80 | 05 |
| TC-06 | Engaged at 80, set → 90 | REQ-06 metrics met, accel within ±2 m/s² | 06, 07 |
| TC-07 | Engaged at 80, grade 0 → 5 % at t = 20 s | REQ-08 metrics met | 07, 08 |
| TC-08 | Engaged at 80, accel pedal 30 % for 5 s | OVERRIDE, set speed kept, resumes after release | 09 |

Implement as `matlab.unittest` tests (`tests/tCruiseControl.m`), each running `cc_system` with a scenario struct; if Simulink Test is installed, additionally create a test file `tests/cc_tests.mldatx`.

---

## 5. Deliverables
1. `requirements/requirements.md` + traceability matrix (REQ ↔ model element ↔ TC).
2. Models: `cc_system.slx`, `cc_controller.slx`, `plant_vehicle.slx`, data dictionary, buses, enum.
3. Design scripts: `design/linearize_plant.m`, `design/tune_pi.m` (pidtune + margins at 50/80/120 km/h, Bode plots).
4. Tests: `tests/tCruiseControl.m`, test report `results/test_report.md` (PASS/FAIL per TC with measured values).
5. Figures (`results/figures/`, PNG 300 dpi): speed vs set speed, force, acceleration, mode, grade, Bode plots, Stateflow chart snapshot.
6. Model quality: `results/model_check.md` — algebraic loops, sample-time consistency (`Simulink.BlockDiagram.getSampleTimes`), unconnected ports, Model Advisor checks if Simulink Check present.
7. `report/cc_design_report.md`: requirements, architecture, plant, controller design & margins, mode logic, MIL results, traceability, limitations.
8. Optional: code generation readiness report (only if Embedded Coder present).
