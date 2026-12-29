# Cruise Control — MIL test report (Python reference simulation)

Same equations, parameters and logic as the Simulink models (SPEC.md §3, controller Ts = 10 ms, plant 1 ms).

| Test | Requirement | Result | Measured | Limit |
|---|---|---|---|---|
| TC-01 | REQ-01/02 | PASS | v_set=60 km/h, maxv-60 after 25 s=0.01 km/h | v_set=60, ±0.5 km/h |
| TC-02a | REQ-01 | PASS | SET at 25 km/h → max mode=1 (1=STANDBY) | never ENGAGED |
| TC-02b | REQ-01 | PASS | SET at 135 km/h → max mode=1 (1=STANDBY) | never ENGAGED |
| TC-03 | REQ-03 | PASS | after 3 short ACCEL: 83; after long DECEL: 78 | 83 then 78 |
| TC-03b | REQ-03 | PASS | 3 ACCEL from 128: v_set max=130 | clamped at 130 |
| TC-04 | REQ-04 | PASS | disengage latency=0 ms, F_cc=0 | ≤50 ms, F_cc=0 |
| TC-05 | REQ-05 | PASS | after RESUME mode=2, v=80.00 km/h | ENGAGED, back to 80 |
| TC-06 | REQ-06 | PASS | overshoot=0.2 %, settling=3.0 s (from first set-speed change), ss error=0.00 km/h | ≤5 %, ≤10 s, ≤0.5 km/h |
| TC-06 | REQ-07 | PASS | max a_cmd=1.01 m/s² | ≤2.0 m/s² |
| TC-07 | REQ-08 | PASS | max deviation=1.57 km/h, recovery to ±0.5 in 8.9 s | ≤3 km/h, ≤15 s |
| TC-07 | REQ-07 | PASS | max a_cmd=0.55 m/s² | ≤2.0 m/s² |
| TC-08 | REQ-09 | PASS | OVERRIDE during pedal=True, v_set kept=True, resumed & v_end=80.00 | OVERRIDE, v_set kept, resume |
| Lin@50 | REQ-11 | PASS | PM=64.2°, GM=36.2 dB, ωc=0.97 rad/s | PM≥50°, GM≥6 dB |
| Lin@80 | REQ-11 | PASS | PM=64.2°, GM=36.2 dB, ωc=0.97 rad/s | PM≥50°, GM≥6 dB |
| Lin@120 | REQ-11 | PASS | PM=64.3°, GM=36.2 dB, ωc=0.97 rad/s | PM≥50°, GM≥6 dB |

**15/15 checks passed.**

Controller: Kp = 1.0, Ki = 0.15 1/s, back-calculation Kb = 2.0, set-speed ramp 1.0 m/s², accel limit ±2.0 m/s², 2-DOF reference model (τ = 0.3 s), road-load + accel feed-forward.
