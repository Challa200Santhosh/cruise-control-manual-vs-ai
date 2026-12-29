# Every block and wire

The same names are used in `learn/model/cruise_control_learn.slx`, on the website and here. This page is made from the model file.

**How to read a name:** `_N` newtons, `_mps` metres per second, `_mps2` metres per second squared, `_kph` km/h.

**Contents:** [The whole system](#the-whole-system), [Controller](#controller), [PI controller](#pi-controller), [Engine](#engine), [Vehicle](#vehicle)

## The whole system

![The whole system](images/system.png)

Units: m/s inside the controller and the vehicle. km/h only at the mode logic and the plots. Names ending in _N are newtons, _mps are m/s, _kph are km/h.

### Blocks

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `brake_button` | Nothing, it makes a signal | 1 while the brake is pressed (20 to 20.5 s) | 0 or 1 | The brake must always win over cruise control (REQ-04). | If this wire is missing, the driver brakes and cruise keeps pushing. |
| `cc_switch` | Nothing, it makes a signal | 0 until 1 s, then 1 | 0 or 1 | The main switch. Without it nothing else is allowed (REQ-01). | Always 1: the driver cannot switch the system off. |
| `pedal_press` | Nothing, it makes a signal | 0.3 from 10 to 15 s, otherwise 0 | 0 to 1 | Lets the driver overtake while cruise is on (REQ-09). | Below 0.10 the logic ignores it, by design. |
| `driver_holds_speed` | Nothing, it makes a signal | 0.084 until 2 s, then 0 | 0 to 1 | Cruise is off at the start, so a driver has to hold 80 km/h: 376 N / 4500 N = 0.084. | Missing: the car slows down before SET, and SET stores the wrong speed. |
| `add_pedal` | pedal_press and pedal_hold | The total pedal position (`press + hold`) | 0 to 1 | There is only one real pedal, so the two test signals are added. | - |
| `set_button` | Nothing, it makes a signal | 1 from 2.0 to 2.2 s | 0 or 1 | Stores the current speed and engages (REQ-02). | - |
| `sample_set` | set_raw | The same signal, read once every 10 ms (`every 10 ms`) | 0 or 1 | A real controller reads its buttons at fixed times, not continuously. | Without it the edge block and the chart run at different rates and a press can be missed. |
| `edge_set` | The sampled button | 1 for a single 10 ms sample when the button goes from 0 to 1 (`one pulse per press`) | 0 or 1 | A press is an event, not a level. One press must count once. | Without it, + would add 1 km/h every 10 ms while held. |
| `resume_button` | Nothing, it makes a signal | 1 from 25.0 to 25.2 s | 0 or 1 | Goes back to the remembered speed (REQ-05). | - |
| `sample_resume` | resume_raw | The sampled button (`every 10 ms`) | 0 or 1 | Same reason as sample_set. | - |
| `edge_resume` | The sampled button | One pulse per press (`one pulse per press`) | 0 or 1 | Same reason as edge_set. | - |
| `plus_button` | Nothing, it makes a signal | 1 from 5.0 to 5.2 s | 0 or 1 | Raises the set speed by 1 km/h (REQ-03). | - |
| `sample_plus` | plus_raw | The sampled button (`every 10 ms`) | 0 or 1 | Same reason as sample_set. | - |
| `edge_plus` | The sampled button | One pulse per press (`one pulse per press`) | 0 or 1 | The best place to see why edges matter: the button is held for 20 samples but must count once. | v_set would jump from 80 to 100 instead of 81. |
| `minus_button` | Nothing, it makes a signal | 1 from 28.0 to 28.2 s | 0 or 1 | Lowers the set speed by 1 km/h (REQ-03). | - |
| `sample_minus` | minus_raw | The sampled button (`every 10 ms`) | 0 or 1 | Same reason as sample_set. | - |
| `edge_minus` | The sampled button | One pulse per press (`one pulse per press`) | 0 or 1 | Same reason as edge_plus. | - |
| `mode_logic` | brake, cc_on, pedal, four button pulses and the car speed in km/h | v_set (speed to hold), engaged (may the controller push?), mode (0 Off, 1 StandBy, 2 Engaged, 3 OverRide) | km/h, 0 or 1, 0 to 3 | Decides IF cruise may act. It knows nothing about forces. | A mistake here is a safety mistake: the car pushes when it must not. |
| `test_speed_jump` | Nothing, it makes a signal | 0, or the jump at 40 s when a test asks for it (`jump at 40 s`) | km/h | Only for REQ-06, which needs a 10 km/h step. The + button gives only 1. | It must be 0 in every other test. |
| `add_jump` | v_jump_kph and v_set | The target speed (`v_set + jump`) | km/h | Keeps the test signal separate from the driver logic. | If its output is not connected, REQ-06 fails with an overshoot of -10. |
| `kph_to_mps` | v_target_kph | The same speed in m/s (`v / 3.6`) | m/s | The controller and the physics work in m/s. 3.6 km/h = 1 m/s. | Missing: the controller sees a target 3.6 times too large. |
| `controller` | The car speed (m/s), the target speed (m/s) and engaged | The force cruise asks for | N | Decides HOW HARD to push. It is an Enabled Subsystem: engaged = 0 means the output is 0 N and its memory is cleared. | Without the enable port it would keep pushing after you brake. |
| `pedal_to_force` | pedal | The force the driver asks for (`Fmax * pedal`) | N | Pedal 1.0 means full engine force, 4500 N. | - |
| `add_forces` | F_cc_N and F_driver_N | The total force request (`F_cc + F_driver`) | N | The engine takes one request. Either the driver or cruise makes it. | - |
| `engine` | F_cmd_N | The force that really reaches the wheels | N | A real engine has limits and needs time. | A perfect engine makes every controller look good. |
| `vehicle` | F_act_N | The car speed | m/s | Turns force into speed. This is the physics we want to control. | A wrong plant gives green tests and a car that does not work. |
| `mps_to_kph` | v_mps | The same speed in km/h (`v * 3.6`) | km/h | The driver, the buttons and the requirements all use km/h. | The logic would think 80 km/h is 22, and refuse to engage. |
| `scope` | mode, v_target_kph, v_set and v_kph | A plot | - | To look at. A plot is not a test. | - |
| `log_brake` | brake | out.log_brake in MATLAB | - | Used by test_REQ04. | - |
| `log_engaged` | engaged | out.log_engaged in MATLAB | - | Used by test_REQ04. | - |
| `log_mode` | mode | out.log_mode in MATLAB | - | Used by the REQ-01, 05 and 09 tests. | - |
| `log_vset` | v_set | out.log_vset in MATLAB | - | Used by the REQ-02, 03, 05 and 09 tests. | - |
| `log_F` | F_cc_N | out.log_F in MATLAB | - | Used by the REQ-04 and 09 tests. | - |

### Wires

| Wire | From | To | Unit |
|---|---|---|---|
| `brake` | `brake_button` | `mode_logic`, `log_brake` | 0 or 1 |
| `cc_on` | `cc_switch` | `mode_logic` | 0 or 1 |
| `pedal` | `add_pedal` | `mode_logic`, `pedal_to_force` | 0 to 1 |
| `set_press` | `edge_set` | `mode_logic` | 0 or 1 |
| `res_press` | `edge_resume` | `mode_logic` | 0 or 1 |
| `v_kph` | `mps_to_kph` | `mode_logic`, `scope` | km/h |
| `inc_press` | `edge_plus` | `mode_logic` | 0 or 1 |
| `dec_press` | `edge_minus` | `mode_logic` | 0 or 1 |
| `v_mps` | `vehicle` | `controller`, `mps_to_kph` | m/s |
| `v_target_mps` | `kph_to_mps` | `controller` | m/s |
| `engaged` | `mode_logic` | `controller`, `log_engaged` | 0 or 1 |
| no name | `sample_set` | `edge_set` | 0 or 1 |
| no name | `sample_resume` | `edge_resume` | 0 or 1 |
| no name | `sample_minus` | `edge_minus` | 0 or 1 |
| no name | `sample_plus` | `edge_plus` | 0 or 1 |
| `F_cmd_N` | `add_forces` | `engine` | N |
| `v_target_kph` | `add_jump` | `kph_to_mps`, `scope` | km/h |
| `mode` | `mode_logic` | `scope`, `log_mode` | 0 to 3 |
| `v_set` | `mode_logic` | `scope`, `add_jump`, `log_vset` | km/h |
| `F_cc_N` | `controller` | `add_forces`, `log_F` | N |
| `F_driver_N` | `pedal_to_force` | `add_forces` | N |
| `pedal_press` | `pedal_press` | `add_pedal` | 0 to 1 |
| `pedal_hold` | `driver_holds_speed` | `add_pedal` | 0 to 1 |
| `v_jump_kph` | `test_speed_jump` | `add_jump` | km/h |
| `set_raw` | `set_button` | `sample_set` | 0 or 1 |
| `resume_raw` | `resume_button` | `sample_resume` | 0 or 1 |
| `plus_raw` | `plus_button` | `sample_plus` | 0 or 1 |
| `minus_raw` | `minus_button` | `sample_minus` | 0 or 1 |
| `F_act_N` | `engine` | `vehicle` | N |

## Controller

![Controller](images/controller.png)

The two lower rows are feed-forward: they give the known losses at once, so the PI part only has to correct what is left.

### Blocks

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `v_mps` | The car speed | The same speed | m/s | What the car is doing. | Not connected reads as 0: the car would speed up to about 134 km/h. |
| `v_target_mps` | The target speed | The same speed | m/s | What the driver wants. | - |
| `engaged` | engaged from the mode logic | Runs this subsystem, or stops it and clears its memory | 0 or 1 | The connection between IF and HOW HARD. | States must reset, or the old integral comes back at RESUME as a jerk. |
| `sample_speed` | v_mps | The speed, measured once every 10 ms (`every 10 ms`) | m/s | An ECU samples. It does not see the world continuously. | - |
| `pi_controller` | The measured and the target speed | The acceleration to ask for, never more than 2 | m/s^2 | The brain. It compares and corrects. | - |
| `times_mass` | a_request | The force for that acceleration (`F = m * a`) | N | Newton again: F = m * a. | - |
| `v_squared` | v_sampled_mps twice | The speed squared (`v * v`) | m^2/s^2 | Same physics as in the vehicle. | - |
| `expected_drag` | v squared | 200 N at 80 km/h (`k_drag * v^2`) | N | Feed-forward: we know this loss, so we do not wait for an error. | Removed, the integral has to learn it and the response gets slower. |
| `expected_rolling` | Nothing, it is a constant | 177 N (`Crr*m*g`) | N | Also a known loss. It has no hill part, because the controller cannot see the hill. | - |
| `add_all_forces` | Three forces | The total force request (`PI + drag + rolling`) | N | Known losses plus correction. | - |
| `F_cc_N` | F_cc_N | The force, to the engine | N | Set to 0 when disabled, so REQ-04 holds. | If it holds its last value, the car keeps pulling after you brake. |
| `log_a` | a_request | out.log_a in MATLAB | - | Used by test_REQ07. | - |

### Wires

| Wire | From | To | Unit |
|---|---|---|---|
| `F_pi_N` | `times_mass` | `add_all_forces` | N |
| `F_drag_ff_N` | `expected_drag` | `add_all_forces` | N |
| `F_roll_ff_N` | `expected_rolling` | `add_all_forces` | N |
| no name | `v_squared` | `expected_drag` | m^2/s^2 |
| `a_request` | `pi_controller` | `times_mass`, `log_a` | m/s^2 |
| `v_sampled_mps` | `sample_speed` | `pi_controller`, `v_squared` | m/s |
| `v_target_mps` | `v_target_mps` | `pi_controller` | m/s |
| no name | `v_mps` | `sample_speed` | m/s |
| `F_cc_N` | `add_all_forces` | `F_cc_N` | N |

## PI controller

![PI controller](images/pi_controller.png)

Top row: react now (P).  Middle row: remember (I), built by hand as I_next = I_now + Ts * input.  Bottom row: anti-windup, stop remembering when the limit is active.

### Blocks

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `v_sampled_mps` | The measured speed | The same speed | m/s | - | - |
| `v_target_mps` | The target speed | The same speed | m/s | - | - |
| `speed_error` | Target (+) and measured speed (-) | Positive: too slow. Negative: too fast. (`target - speed`) | m/s | Everything the controller does starts with this number. | Swapped signs make the car speed up when it is already too fast. |
| `Kp_gain` | error | The instant reaction (`Kp * error  (Kp = 1)`) | m/s^2 | 1 m/s too slow asks for 1 m/s^2. | Alone it cannot hold a hill: no error would mean no force. |
| `Ki_gain` | error | How fast the memory should grow (`Ki * error  (Ki = 0.15)`) | m/s^3 | Small, because memory reacts slowly on purpose. | Ki = 0: on the hill the car stays 1.77 km/h too slow and never recovers. |
| `add_correction` | Ki * error and the anti-windup correction | What to add to the memory (`+ anti-windup`) | m/s^3 | Normally only Ki * error passes. When the limit is active, the correction pulls the memory back. | - |
| `times_Ts` | The rate of change | The change for one 10 ms step (`* 0.01 s`) | m/s^2 | Forward Euler: change = rate * time. | - |
| `I_next` | The change and the old memory | The new memory (`I_now + change`) | m/s^2 | Together with memory_I this is a discrete integrator made by hand. | - |
| `memory_I` | I_next | The value from the step before (`keeps I for 10 ms`) | m/s^2 | A Unit Delay is one memory cell. It is 0 again each time cruise engages. | Without it Simulink reports an algebraic loop. |
| `P_plus_I` | P_part and I_part | The request before the limit (`P + I`) | m/s^2 | Now (P) plus memory (I). Neither is enough alone. | - |
| `comfort_limit` | a_unlimited | The request the car may get (`-2 to +2 m/s^2`) | m/s^2 | Comfort and safety (REQ-07). | Without a limit, 80 to 90 asks for almost 3 m/s^2. |
| `a_request` | a_request | The request, to times_mass | m/s^2 | - | - |
| `limit_cut_off` | The request before and after the limit | 0 normally. Not 0 when the limit is active. (`limited - unlimited`) | m/s^2 | It tells the memory that its wish was not granted. | - |
| `Kb_gain` | The part that was cut off | A correction that pulls the memory back (`Kb * cut  (Kb = 2)`) | m/s^3 | This is back-calculation anti-windup. | Kb = 0: the memory winds up and the car overshoots. |

### Wires

| Wire | From | To | Unit |
|---|---|---|---|
| no name | `times_Ts` | `I_next` | m/s^2 |
| `I_part` | `memory_I` | `I_next`, `P_plus_I` | m/s^2 |
| `error` | `speed_error` | `Kp_gain`, `Ki_gain` | m/s |
| no name | `add_correction` | `times_Ts` | m/s^3 |
| no name | `limit_cut_off` | `Kb_gain` | m/s^2 |
| `a_unlimited` | `P_plus_I` | `comfort_limit`, `limit_cut_off` | m/s^2 |
| `v_sampled_mps` | `v_sampled_mps` | `speed_error` | m/s |
| `v_target_mps` | `v_target_mps` | `speed_error` | m/s |
| `P_part` | `Kp_gain` | `P_plus_I` | m/s^2 |
| `a_request` | `comfort_limit` | `limit_cut_off`, `a_request` | m/s^2 |
| no name | `Ki_gain` | `add_correction` | m/s^3 |
| no name | `Kb_gain` | `add_correction` | m/s^3 |
| `I_next` | `I_next` | `memory_I` | m/s^2 |

## Engine

![Engine](images/engine.png)

After a step request, 63 percent of the force is there after 0.3 s and 95 percent after 0.9 s.

### Blocks

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `F_cmd_N` | The force request | The same request | N | What the driver or cruise asks for. | - |
| `force_limits` | F_cmd_N | The request, cut at the limits (`-1500 to 4500 N`) | N | No engine gives endless force. When slowing down, only engine braking is available. | Without it the car could stop as hard as the controller likes. |
| `force_still_missing` | The limited request and the actual force | How much force is still missing (`request - actual`) | N | The bigger the gap, the faster the force changes. | - |
| `divide_by_tau` | The gap | How fast the force changes (`gap / 0.3 s`) | N/s | tau is the engine delay. | A larger tau makes a slower engine and more overshoot. |
| `force_integrator` | dF_dt | The actual force (`F = F0 + sum of dF`) | N | It starts at F0 = 376 N, the force that holds 80 km/h. | Starting at 0 the car slows down for the first second. |
| `F_act_N` | F_act_N | The force, to the vehicle | N | - | - |

### Wires

| Wire | From | To | Unit |
|---|---|---|---|
| no name | `force_still_missing` | `divide_by_tau` | N |
| `dF_dt` | `divide_by_tau` | `force_integrator` | N/s |
| `F_cmd_N` | `F_cmd_N` | `force_limits` | N |
| no name | `force_limits` | `force_still_missing` | N |
| `F_act_N` | `force_integrator` | `force_still_missing`, `F_act_N` | N |

## Vehicle

![Vehicle](images/vehicle.png)

Newton: the forces are added, divided by the mass to get acceleration, and the acceleration is added up over time to get the speed.

### Blocks

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `F_act_N` | The engine force from outside | The same force | N | The only force that pushes the car forward. | Not connected means 0 N: the car only slows down. |
| `road_grade` | Nothing, it makes a signal | 0, or the slope at 40 s when a test asks for it (`0, then hill at 40 s`) | percent | Lets test_REQ08 put a 5 percent hill under the car. | It must be 0 in the other tests. |
| `percent_to_ratio` | grade_pct | 5 becomes 0.05 (`grade / 100`) | ratio | A 5 percent hill rises 5 m in 100 m. | Dividing by 1000 makes the hill almost disappear. |
| `slope_angle` | The ratio | The angle of the road (`atan(ratio)`) | rad | Sine and cosine need an angle. | - |
| `cos_theta` | theta | About 1 for normal roads (`cos(theta)`) | - | The part of the weight that presses on the road. | acos instead of cos still passed the REQ-08 test. Only the force showed the mistake. |
| `sin_theta` | theta | 0.05 on a 5 percent hill (`sin(theta)`) | - | The part of the weight that pulls the car back. | - |
| `rolling_resistance` | cos(theta) | 177 N on a flat road (`Crr*m*g*cos(theta)`) | N | Tyres lose energy as they roll. | It is part of the force needed to hold a speed. |
| `hill_force` | sin(theta) | 735 N on a 5 percent hill (`m*g*sin(theta)`) | N | The biggest disturbance the controller has to beat. | - |
| `v_squared` | v twice | The speed squared (`v * v`) | m^2/s^2 | Air drag grows with the square of the speed. | A Gain of v0 looks right at 80 km/h and is wrong at every other speed. |
| `air_drag` | v squared | 200 N at 80 km/h, 449 N at 120 km/h (`k_drag * v^2`) | N | k_drag = 0.5 * rho * Cd * A = 0.404. | - |
| `net_force` | Four forces: + - - - | The force left over to change the speed (`push - losses`) | N | If it is 0 the speed stays constant. That is how cruise holds 80 km/h. | One wrong sign and drag pushes the car forward. |
| `divide_by_mass` | F_net_N | The acceleration (`a = F / m`) | m/s^2 | Newton: F = m * a, so a = F / m. | Heavier car, same force, less acceleration. |
| `speed_integrator` | The acceleration | The speed (`v = v0 + sum of a*dt`) | m/s | Speed is acceleration added up over time. It starts at v0 = 80 km/h. | Starting value 0 means the car starts parked. |
| `v_mps` | v_mps | The speed, to the rest of the system | m/s | Kept in m/s. It is converted only where someone needs km/h. | Sending km/h here makes the controller error 3.6 times too big. |
| `mps_to_kph` | v_mps | The speed in km/h, for the log (`v * 3.6`) | km/h | The tests compare with limits in km/h. | - |
| `log_v` | The speed in km/h | out.log_v in MATLAB | - | Used by the REQ-05, 06 and 08 tests. | - |

### Wires

| Wire | From | To | Unit |
|---|---|---|---|
| `F_act_N` | `F_act_N` | `net_force` | N |
| `F_roll_N` | `rolling_resistance` | `net_force` | N |
| `F_hill_N` | `hill_force` | `net_force` | N |
| `F_drag_N` | `air_drag` | `net_force` | N |
| no name | `percent_to_ratio` | `slope_angle` | ratio |
| `theta` | `slope_angle` | `cos_theta`, `sin_theta` | rad |
| `F_net_N` | `net_force` | `divide_by_mass` | N |
| `grade_pct` | `road_grade` | `percent_to_ratio` | percent |
| no name | `v_squared` | `air_drag` | m^2/s^2 |
| no name | `cos_theta` | `rolling_resistance` | - |
| `v_mps` | `speed_integrator` | `mps_to_kph`, `v_squared`, `v_mps` | m/s |
| no name | `sin_theta` | `hill_force` | - |
| `a_mps2` | `divide_by_mass` | `speed_integrator` | m/s^2 |
| no name | `mps_to_kph` | `log_v` | km/h |

The mode logic is a Stateflow chart, so it has states instead of blocks. See [lesson 5](lessons/05_the_mode_logic.md).
