# Faults put in on purpose

29-Dec-2026 17:04:49, MATLAB 24.2.0.3361896 (R2024b) Update 10. Made by `run_fault_tests`.

| Fault | Test | Noticed | Measured |
|---|---|---|---|
| Brake missing in the mode logic | REQ04 | yes | delay_ms = 0×1 empty double column vector F_after = 379.9828 |
| Edge block of the + button gone | REQ03 | yes | plus_step = 20 minus_step = -1 v_130 = 130 v_top = 130 |
| No memory (Ki = 0) | REQ08 | yes | dip = 1.7654 t_rec = 20 |
| No anti-windup (Kb = 0) | REQ06 | yes | overshoot = 1.4475 t_settle = 10.0590 final_error = 0.0824 |
| Comfort limit 3 instead of 2 | REQ07 | yes | a_up = 2.7855 a_down = -2 a_hill = 0.5506 |
| Hill divided by 1000, not 100 | REQ08 | yes | dip = 0.1254 t_rec = 0×1 empty double column vector |
| Engine delay 0.8 s, not 0.3 s | REQ06 | yes | overshoot = 1.1111 t_settle = 4.9380 final_error = 0.0127 |
| Mode logic gets m/s, not km/h | REQ02 | yes | v_before = 0 v_stored = 0 |
| cos replaced by acos | REQ08 | **no** | dip = 1.5146 t_rec = 8.7040 |
