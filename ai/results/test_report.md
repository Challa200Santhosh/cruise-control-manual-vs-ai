# Cruise Control - MIL test report (Simulink)

Generated 29-Dec-2026 16:50:47

| Test | Requirement | Result | Measured | Limit |
|---|---|---|---|---|
| TC-01 | REQ-01/02 | PASS | v_set=60 km/h, max dev after 25 s=0.01 km/h | v_set=60, +-0.5 km/h |
| TC-02a | REQ-01 | PASS | max mode=1 (1=STANDBY) | never ENGAGED |
| TC-02b | REQ-01 | PASS | max mode=1 (1=STANDBY) | never ENGAGED |
| TC-03 | REQ-03 | PASS | after 3 short ACCEL: 83; after long DECEL: 78 | 83 then 78 |
| TC-03b | REQ-03 | PASS | v_set max=130 | clamped at 130 |
| TC-04 | REQ-04 | PASS | latency=0 ms, F_cc=0: 1 | <=50 ms, F_cc=0 |
| TC-05 | REQ-05 | PASS | mode=2, v_end=80.00 km/h | ENGAGED, back to 80 |
| TC-06 | REQ-06 | PASS | overshoot=0.2 %, settling=3.0 s, ss error=0.00 km/h | <=5 %, <=10 s, <=0.5 km/h |
| TC-06 | REQ-07 | PASS | max |a_cmd|=1.02 m/s^2 | <=2.0 m/s^2 |
| TC-07 | REQ-08 | PASS | max deviation=1.57 km/h, recovery 8.9 s | <=3 km/h, <=15 s |
| TC-07 | REQ-07 | PASS | max |a_cmd|=0.55 m/s^2 | <=2.0 m/s^2 |
| TC-08 | REQ-09 | PASS | OVERRIDE during pedal, v_set kept, v_end=80.00 | OVERRIDE, keep v_set, resume |
| Lin@50 | REQ-11 | PASS | PM=64.2 deg, GM=36.2 dB | PM>=50 deg, GM>=6 dB |
| Lin@80 | REQ-11 | PASS | PM=64.2 deg, GM=36.2 dB | PM>=50 deg, GM>=6 dB |
| Lin@120 | REQ-11 | PASS | PM=64.3 deg, GM=36.2 dB | PM>=50 deg, GM>=6 dB |

**15/15 checks passed.**
