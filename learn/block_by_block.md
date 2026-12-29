# Every block and wire

Both models, made from the model files. The website shows the same information when you click a block.

**How to read a name:** `_N` newtons, `_mps` metres per second, `_mps2` metres per second squared, `_kph` km/h.

**Built by hand:** [The whole system](#built-by-hand-the-whole-system), [Controller](#built-by-hand-controller), [PI controller](#built-by-hand-pi-controller), [Engine](#built-by-hand-engine), [Vehicle](#built-by-hand-vehicle)

**Built by AI:** [Whole system](#built-by-ai-whole-system), [Controller](#built-by-ai-controller), [Speed control](#built-by-ai-speed-control), [Engine](#built-by-ai-engine), [Vehicle](#built-by-ai-vehicle)

The mode logic of both models is a state chart: see [lesson 5](lessons/05_the_mode_logic.md).

## Built by hand: The whole system

![The whole system](images/system.png)

Units: m/s inside the controller and the vehicle. km/h only at the mode logic and the plots. Names ending in _N are newtons, _mps are m/s, _kph are km/h.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `brake_button` | Nothing, it makes a signal | 1 while the brake is pressed (20 to 20.5 s) | 0 or 1 | The brake must always win over cruise control (REQ-04). | If this wire is missing, the driver brakes and cruise keeps pushing. |
| `cc_switch` | Nothing, it makes a signal | 0 until 1 s, then 1 | 0 or 1 | The main switch. Without it nothing else is allowed (REQ-01). | Always 1: the driver cannot switch the system off. |
| `pedal_press` | Nothing, it makes a signal | 0.3 from 10 to 15 s, otherwise 0 | 0 to 1 | Lets the driver overtake while cruise is on (REQ-09). | Below 0.10 the logic ignores it, by design. |
| `driver_holds_speed` | Nothing, it makes a signal | 0.084 until 2 s, then 0 | 0 to 1 | Cruise is off at the start, so a driver has to hold 80 km/h: 376 N / 4500 N = 0.084. | Missing: the car slows down before SET, and SET stores the wrong speed. |
| `add_pedal` | pedal_press and pedal_hold | The total pedal position (`press + hold`) | 0 to 1 | There is only one real pedal, so the two test signals are added. | Only one of the two pedal signals reaches the car: no override, or no driver before SET. |
| `set_button` | Nothing, it makes a signal | 1 from 2.0 to 2.2 s | 0 or 1 | Stores the current speed and engages (REQ-02). | No press, no SET: cruise stays in StandBy for the whole drive. |
| `sample_set` | set_raw | The same signal, read once every 10 ms | 0 or 1 | A real controller reads its buttons at fixed times, not continuously. | Without it the edge block and the chart run at different rates and a press can be missed. |
| `edge_set` | The sampled button | 1 for a single 10 ms sample when the button goes from 0 to 1 (`one pulse per press`) | 0 or 1 | A press is an event, not a level. One press must count once. | Without it, + would add 1 km/h every 10 ms while held. |
| `resume_button` | Nothing, it makes a signal | 1 from 25.0 to 25.2 s | 0 or 1 | Goes back to the remembered speed (REQ-05). | After braking, cruise stays in StandBy and REQ-05 fails. |
| `sample_resume` | resume_raw | The sampled button (`every 10 ms`) | 0 or 1 | Same reason as sample_set. | A press can be missed, so RESUME sometimes does nothing. |
| `edge_resume` | The sampled button | One pulse per press (`one pulse per press`) | 0 or 1 | Same reason as edge_set. | While RESUME is held, cruise would engage again straight after a brake. |
| `plus_button` | Nothing, it makes a signal | 1 from 5.0 to 5.2 s | 0 or 1 | Raises the set speed by 1 km/h (REQ-03). | The set speed never rises and REQ-03 fails. |
| `sample_plus` | plus_raw | The sampled button (`every 10 ms`) | 0 or 1 | Same reason as sample_set. | A press can be missed or counted at the wrong moment. |
| `edge_plus` | The sampled button | One pulse per press (`one pulse per press`) | 0 or 1 | The best place to see why edges matter: the button is held for 20 samples but must count once. | v_set would jump from 80 to 100 instead of 81. |
| `minus_button` | Nothing, it makes a signal | 1 from 28.0 to 28.2 s | 0 or 1 | Lowers the set speed by 1 km/h (REQ-03). | The set speed never drops and REQ-03 fails. |
| `sample_minus` | minus_raw | The sampled button (`every 10 ms`) | 0 or 1 | Same reason as sample_set. | A press can be missed or counted at the wrong moment. |
| `edge_minus` | The sampled button | One pulse per press (`one pulse per press`) | 0 or 1 | Same reason as edge_plus. | One press of 0.2 s lowers the speed by 20 km/h instead of 1. |
| `mode_logic` | brake, cc_on, pedal, four button pulses and the car speed in km/h | v_set (speed to hold), engaged (may the controller push?), mode (0 Off, 1 StandBy, 2 Engaged, 3 OverRide) | km/h, 0 or 1, 0 to 3 | Decides IF cruise may act. It knows nothing about forces. | A mistake here is a safety mistake: the car pushes when it must not. |
| `test_speed_jump` | Nothing, it makes a signal | 0, or the jump at 40 s when a test asks for it | km/h | Only for REQ-06, which needs a 10 km/h step. The + button gives only 1. | It must be 0 in every other test. |
| `add_jump` | v_jump_kph and v_set | The target speed (`v_set + jump`) | km/h | Keeps the test signal separate from the driver logic. | If its output is not connected, REQ-06 fails with an overshoot of -10. |
| `kph_to_mps` | v_target_kph | The same speed in m/s (`v / 3.6`) | m/s | The controller and the physics work in m/s. 3.6 km/h = 1 m/s. | Missing: the controller sees a target 3.6 times too large. |
| `controller` | The car speed (m/s), the target speed (m/s) and engaged | The force cruise asks for | N | Decides HOW HARD to push. It is an Enabled Subsystem: engaged = 0 means the output is 0 N and its memory is cleared. | Without the enable port it would keep pushing after you brake. |
| `pedal_to_force` | pedal | The force the driver asks for (`Fmax * pedal`) | N | Pedal 1.0 means full engine force, 4500 N. | Pedal 0.3 would mean 0.3 N, so the driver has no effect. |
| `add_forces` | F_cc_N and F_driver_N | The total force request (`F_cc + F_driver`) | N | The engine takes one request. Either the driver or cruise makes it. | With only one input connected, either cruise or the driver cannot move the car. |
| `engine` | F_cmd_N | The force that really reaches the wheels | N | A real engine has limits and needs time. | A perfect engine makes every controller look good. |
| `vehicle` | F_act_N | The car speed | m/s | Turns force into speed. This is the physics we want to control. | A wrong plant gives green tests and a car that does not work. |
| `mps_to_kph` | v_mps | The same speed in km/h (`v * 3.6`) | km/h | The driver, the buttons and the requirements all use km/h. | The logic would think 80 km/h is 22, and refuse to engage. |
| `scope` | mode, v_target_kph, v_set and v_kph | A plot | mixed | To look at. A plot is not a test. | Only the plot is missing. The car behaves the same. |
| `log_brake` | brake | out.log_brake in MATLAB | 0 or 1 | Used by test_REQ04. | test_REQ04 stops with an error. |
| `log_engaged` | engaged | out.log_engaged in MATLAB | 0 or 1 | Used by test_REQ04. | test_REQ04 stops with an error. |
| `log_mode` | mode | out.log_mode in MATLAB | 0 to 3 | Used by the REQ-01, 05 and 09 tests. | Three tests stop with an error. |
| `log_vset` | v_set | out.log_vset in MATLAB | km/h | Used by the REQ-02, 03, 05 and 09 tests. | Logged after the jump, it would show the test signal and not the driver's set speed. |
| `log_F` | F_cc_N | out.log_F in MATLAB | N | Used by the REQ-04 and 09 tests. | Logged after add_forces, it would include the driver and REQ-04 would fail. |

<details><summary>Wires</summary>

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

</details>

## Built by hand: Controller

![Controller](images/controller.png)

The two lower rows are feed-forward: they give the known losses at once, so the PI part only has to correct what is left.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `v_mps` | The car speed | The same speed | m/s | What the car is doing. | Not connected reads as 0: the car would speed up to about 134 km/h. |
| `v_target_mps` | The target speed | The same speed | m/s | What the driver wants. | In km/h by mistake, the target is 3.6 times too high. |
| `engaged` | engaged from the mode logic | Runs this subsystem, or stops it and clears its memory | 0 or 1 | The connection between IF and HOW HARD. | States must reset, or the old integral comes back at RESUME as a jerk. |
| `sample_speed` | v_mps | The speed, measured once every 10 ms | m/s | An ECU samples. It does not see the world continuously. | The controller would react between its own time steps. No ECU can do that. |
| `pi_controller` | The measured and the target speed | The acceleration to ask for, never more than 2 | m/s^2 | The brain. It compares and corrects. | Without it only feed-forward is left: the car never corrects an error. |
| `times_mass` | a_request | The force for that acceleration (`F = m * a`) | N | Newton again: F = m * a. | The request of 2 m/s^2 would become 2 N instead of 3000 N. |
| `v_squared` | v_sampled_mps twice | The speed squared (`v * v`) | m^2/s^2 | Same physics as in the vehicle. | With v instead of v^2, the drag estimate is 22 times too small at 80 km/h. |
| `expected_drag` | v squared | 200 N at 80 km/h (`k_drag * v^2`) | N | Feed-forward: we know this loss, so we do not wait for an error. | Removed, the integral has to learn it and the response gets slower. |
| `expected_rolling` | Nothing, it is a constant | 177 N (`Crr*m*g`) | N | Also a known loss. It has no hill part, because the controller cannot see the hill. | Left out, the memory has to find these 177 N first. |
| `add_all_forces` | Three forces | The total force request (`PI + drag + rolling`) | N | Known losses plus correction. | A minus sign on a feed-forward doubles the loss instead of covering it. |
| `F_cc_N` | F_cc_N | The force, to the engine | N | Set to 0 when disabled, so REQ-04 holds. | If it holds its last value, the car keeps pulling after you brake. |
| `log_a` | a_request | out.log_a in MATLAB | m/s^2 | Used by test_REQ07. | Logged after times_mass, it would be in newtons and REQ-07 would fail. |

<details><summary>Wires</summary>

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

</details>

## Built by hand: PI controller

![PI controller](images/pi_controller.png)

Top row: react now (P).  Middle row: remember (I), built by hand as I_next = I_now + Ts * input.  Bottom row: anti-windup, stop remembering when the limit is active.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `v_sampled_mps` | The measured speed | The same speed | m/s | What the car is doing now. | A delayed or wrong speed makes the controller correct the past. |
| `v_target_mps` | The target speed | The same speed | m/s | What the driver wants. | If it is 0, the controller brakes the car. |
| `speed_error` | Target (+) and measured speed (-) | Positive: too slow. Negative: too fast. (`target - speed`) | m/s | Everything the controller does starts with this number. | Swapped signs make the car speed up when it is already too fast. |
| `Kp_gain` | error | The instant reaction (`Kp * error  (Kp = 1)`) | m/s^2 | 1 m/s too slow asks for 1 m/s^2. | Alone it cannot hold a hill: no error would mean no force. |
| `Ki_gain` | error | How fast the memory should grow (`Ki * error  (Ki = 0.15)`) | m/s^3 | Small, because memory reacts slowly on purpose. | Ki = 0: on the hill the car stays 1.77 km/h too slow and never recovers. |
| `add_correction` | Ki * error and the anti-windup correction | What to add to the memory (`+ anti-windup`) | m/s^3 | Normally only Ki * error passes. When the limit is active, the correction pulls the memory back. | A minus sign turns anti-windup into more windup. |
| `times_Ts` | The rate of change | The change for one 10 ms step (`* 0.01 s`) | m/s^2 | Forward Euler: change = rate * time. | Forgotten, the memory grows 100 times too fast. |
| `I_next` | The change and the old memory | The new memory (`I_now + change`) | m/s^2 | Together with memory_I this is a discrete integrator made by hand. | Without the old value it is no memory at all, only the last change. |
| `memory_I` | I_next | The value from the step before (`keeps I for 10 ms`) | m/s^2 | A Unit Delay is one memory cell. It is 0 again each time cruise engages. | Without it Simulink reports an algebraic loop. |
| `P_plus_I` | P_part and I_part | The request before the limit (`P + I`) | m/s^2 | Now (P) plus memory (I). Neither is enough alone. | Without I the hill is lost, without P the reaction is slow. |
| `comfort_limit` | a_unlimited | The request the car may get (`-2 to +2 m/s^2`) | m/s^2 | Comfort and safety (REQ-07). | Without a limit, 80 to 90 asks for almost 3 m/s^2. |
| `a_request` | a_request | The request, to times_mass | m/s^2 | It is the output of the PI controller. | Taken before the limit, the car would get almost 3 m/s^2. |
| `limit_cut_off` | The request before and after the limit | 0 normally. Not 0 when the limit is active. (`limited - unlimited`) | m/s^2 | It tells the memory that its wish was not granted. | Swapped signs push the memory further away. |
| `Kb_gain` | The part that was cut off | A correction that pulls the memory back (`Kb * cut  (Kb = 2)`) | m/s^3 | This is back-calculation anti-windup. | Kb = 0: the memory winds up and the car overshoots. |

<details><summary>Wires</summary>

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

</details>

## Built by hand: Engine

![Engine](images/engine.png)

After a step request, 63 percent of the force is there after 0.3 s and 95 percent after 0.9 s.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `F_cmd_N` | The force request | The same request | N | What the driver or cruise asks for. | Not connected means 0 N: the car slows down. |
| `force_limits` | F_cmd_N | The request, cut at the limits (`-1500 to 4500 N`) | N | No engine gives endless force. When slowing down, only engine braking is available. | Without it the car could stop as hard as the controller likes. |
| `force_still_missing` | The limited request and the actual force | How much force is still missing (`request - actual`) | N | The bigger the gap, the faster the force changes. | Swapped signs: the force runs away from the request. |
| `divide_by_tau` | The gap | How fast the force changes (`gap / 0.3 s`) | N/s | tau is the engine delay. | A larger tau makes a slower engine and more overshoot. |
| `force_integrator` | dF_dt | The actual force (`F = F0 + sum of dF`) | N | It starts at F0 = 376 N, the force that holds 80 km/h. | Starting at 0 the car slows down for the first second. |
| `F_act_N` | F_act_N | The force, to the vehicle | N | It is the output of the engine. | Taking the signal before the delay gives a perfect engine and too good results. |

<details><summary>Wires</summary>

| Wire | From | To | Unit |
|---|---|---|---|
| no name | `force_still_missing` | `divide_by_tau` | N |
| `dF_dt` | `divide_by_tau` | `force_integrator` | N/s |
| `F_cmd_N` | `F_cmd_N` | `force_limits` | N |
| no name | `force_limits` | `force_still_missing` | N |
| `F_act_N` | `force_integrator` | `force_still_missing`, `F_act_N` | N |

</details>

## Built by hand: Vehicle

![Vehicle](images/vehicle.png)

Newton: the forces are added, divided by the mass to get acceleration, and the acceleration is added up over time to get the speed.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `F_act_N` | The engine force from outside | The same force | N | The only force that pushes the car forward. | Not connected means 0 N: the car only slows down. |
| `road_grade` | Nothing, it makes a signal | 0, or the slope at 40 s when a test asks for it (`0, then hill at 40 s`) | percent | Lets test_REQ08 put a 5 percent hill under the car. | It must be 0 in the other tests. |
| `percent_to_ratio` | grade_pct | 5 becomes 0.05 (`grade / 100`) | ratio | A 5 percent hill rises 5 m in 100 m. | Dividing by 1000 makes the hill almost disappear. |
| `slope_angle` | The ratio | The angle of the road (`atan(ratio)`) | rad | Sine and cosine need an angle. | Without it the angle is only roughly right. On a 5% hill the difference is tiny, on a steep hill it is not. |
| `cos_theta` | theta | About 1 for normal roads (`cos(theta)`) | no unit | The part of the weight that presses on the road. | acos instead of cos still passed the REQ-08 test. Only the force showed the mistake. |
| `sin_theta` | theta | 0.05 on a 5 percent hill (`sin(theta)`) | no unit | The part of the weight that pulls the car back. | With cos here, a flat road would pull the car back with its full weight. |
| `rolling_resistance` | cos(theta) | 177 N on a flat road (`Crr*m*g*cos(theta)`) | N | Tyres lose energy as they roll. | It is part of the force needed to hold a speed. |
| `hill_force` | sin(theta) | 735 N on a 5 percent hill (`m*g*sin(theta)`) | N | The biggest disturbance the controller has to beat. | No hill is felt, and the hill test passes for the wrong reason. |
| `v_squared` | v twice | The speed squared (`v * v`) | m^2/s^2 | Air drag grows with the square of the speed. | A Gain of v0 looks right at 80 km/h and is wrong at every other speed. |
| `air_drag` | v squared | 200 N at 80 km/h, 449 N at 120 km/h (`k_drag * v^2`) | N | k_drag = 0.5 * rho * Cd * A = 0.404. | Too small: the car seems to hold any speed for free. |
| `net_force` | Four forces: + - - - | The force left over to change the speed (`push - losses`) | N | If it is 0 the speed stays constant. That is how cruise holds 80 km/h. | One wrong sign and drag pushes the car forward. |
| `divide_by_mass` | F_net_N | The acceleration (`a = F / m`) | m/s^2 | Newton: F = m * a, so a = F / m. | Heavier car, same force, less acceleration. |
| `speed_integrator` | The acceleration | The speed (`v = v0 + sum of a*dt`) | m/s | Speed is acceleration added up over time. It starts at v0 = 80 km/h. | Starting value 0 means the car starts parked. |
| `v_mps` | v_mps | The speed, to the rest of the system | m/s | Kept in m/s. It is converted only where someone needs km/h. | Sending km/h here makes the controller error 3.6 times too big. |
| `mps_to_kph` | v_mps | The speed in km/h, for the log (`v * 3.6`) | km/h | The tests compare with limits in km/h. | The tests would compare m/s with limits in km/h. |
| `log_v` | The speed in km/h | out.log_v in MATLAB | km/h | Used by the REQ-05, 06 and 08 tests. | Three tests stop with an error. |

<details><summary>Wires</summary>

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
| no name | `cos_theta` | `rolling_resistance` | no unit |
| `v_mps` | `speed_integrator` | `mps_to_kph`, `v_squared`, `v_mps` | m/s |
| no name | `sin_theta` | `hill_force` | no unit |
| `a_mps2` | `divide_by_mass` | `speed_integrator` | m/s^2 |
| no name | `mps_to_kph` | `log_v` | km/h |

</details>

## Built by AI: Whole system

![Whole system](images/ai_system.png)

One table holds all inputs over time, so every test is only another table.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `CC_Controller` | 8 signals: switch, buttons, brake, pedal, speed | Force, acceleration request, mode, set speed, reference speed | mixed | The software. It is its own file (cc_controller), so it can be tested and turned into code alone. | A mistake here goes into the ECU. |
| `Driver_Inputs` | The table | 10 single signals: switch, 4 buttons, brake, pedal, grade, driver on, driver target | mixed | Splits the bundle into wires. | The order must match the table, or the brake becomes a button. |
| `Driver_Model` | Driver on, target speed, real speed | A pedal position that holds the speed | 0 to 1 | Plays the human before cruise is on. The hand-built model uses a fixed pedal instead. | The car arrives at SET with the wrong speed. |
| `F_total` | F_cc_N and the driver force | F_cmd_N | N | The engine takes one request. | Cruise or the driver would have no effect. |
| `LOG` | The bundle | out.LOG in MATLAB | mixed | All tests read this one log. | No test can measure anything. |
| `Log_Mux` | 12 signals | One bundle | mixed | Keeps the log in one block. | A changed order mixes up all results. |
| `Pedal_Arbiter` | Scripted pedal and driver model | The larger of the two | 0 to 1 | One car has one pedal. | Two pedals would add up. |
| `Pedal_to_Force` | pedal | Fmax * pedal | N | Turns the pedal into the force the driver asks for. | The driver could not move the car. |
| `Sample_pedal` | pedal | The pedal, every 10 ms | 0 to 1 | The controller runs every 10 ms. | The controller would see changes between its time steps. |
| `Sample_v` | v_mps | The speed, every 10 ms | m/s | Same reason. This is the speed sensor. | The controller would react faster than an ECU can. |
| `Scenario` | A table in MATLAB | All 10 inputs, every 10 ms | mixed | One table per test case. New test, new table, same model. | Every test uses the wrong inputs. |
| `Vehicle_Plant` | Force request, brake, grade | Speed, acceleration, real force | m/s, m/s^2, N | The car, in its own file (plant_vehicle). It includes a real brake force, which the hand-built model does not have. | Green tests for a car that does not exist. |
| `mode_to_double` | mode as a name (ENGAGED) | mode as a number | 0 to 3 | The log can only store numbers together. | The log stops with a type error. |
| `v_kph` | v_mps | v * 3.6 | km/h | For the log and the plots. | Results in the wrong unit. |

<details><summary>Wires</summary>

| Wire | From | To | Unit |
|---|---|---|---|
| `cc_on` | `Driver_Inputs` | `CC_Controller` | 0 or 1 |
| `set` | `Driver_Inputs` | `CC_Controller` | 0 or 1 |
| `resume` | `Driver_Inputs` | `CC_Controller` | 0 or 1 |
| `plus` | `Driver_Inputs` | `CC_Controller` | 0 or 1 |
| `minus` | `Driver_Inputs` | `CC_Controller` | 0 or 1 |
| `brake` | `Driver_Inputs` | `CC_Controller`, `Vehicle_Plant`, `Log_Mux` | 0 or 1 |
| no name | `Scenario` | `Driver_Inputs` | mixed |
| `pedal` | `Driver_Inputs` | `Pedal_Arbiter` | 0 to 1 |
| `driver_on` | `Driver_Inputs` | `Driver_Model` | 0 or 1 |
| `driver_target` | `Driver_Inputs` | `Driver_Model` | km/h |
| `pedal_drv` | `Driver_Model` | `Pedal_Arbiter` | 0 to 1 |
| `pedal` | `Pedal_Arbiter` | `Sample_pedal`, `Pedal_to_Force`, `Log_Mux` | 0 to 1 |
| no name | `Sample_pedal` | `CC_Controller` | 0 to 1 |
| `v_mps` | `Vehicle_Plant` | `Sample_v`, `Driver_Model`, `v_kph` | m/s |
| no name | `Sample_v` | `CC_Controller` | m/s |
| `F_cc_N` | `CC_Controller` | `F_total`, `Log_Mux` | N |
| no name | `Pedal_to_Force` | `F_total`, `Log_Mux` | N |
| `F_cmd_N` | `F_total` | `Vehicle_Plant` | N |
| `grade_pct` | `Driver_Inputs` | `Vehicle_Plant`, `Log_Mux` | percent |
| `mode` | `CC_Controller` | `mode_to_double` | name |
| no name | `v_kph` | `Log_Mux` | km/h |
| `v_set_kph` | `CC_Controller` | `Log_Mux` | km/h |
| `v_ref_kph` | `CC_Controller` | `Log_Mux` | km/h |
| no name | `mode_to_double` | `Log_Mux` | 0 to 3 |
| `F_act_N` | `Vehicle_Plant` | `Log_Mux` | N |
| `a_cmd_mps2` | `CC_Controller` | `Log_Mux` | m/s^2 |
| `a_mps2` | `Vehicle_Plant` | `Log_Mux` | m/s^2 |
| no name | `Log_Mux` | `LOG` | mixed |

</details>

## Built by AI: Controller

![Controller](images/ai_controller.png)

Clear parts, but the control law is hidden in code inside Speed_Ctrl. See the next tab.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `cc_on` | Main switch | cc_on | 0 or 1 | REQ-01. | Cruise can never start, or never stop. |
| `set_btn` | SET button | set_btn | 0 or 1 | REQ-02. | No set speed. |
| `res_btn` | RESUME button | res_btn | 0 or 1 | REQ-05. | No way back after braking. |
| `acc_btn` | + button | acc_btn | 0 or 1 | REQ-03. | The set speed never rises. |
| `dec_btn` | - button | dec_btn | 0 or 1 | REQ-03. | The set speed never drops. |
| `brake` | Brake | brake | 0 or 1 | REQ-04. It must always win. | Cruise pushes against the brake. |
| `pedal` | Pedal | pedal | 0 to 1 | REQ-09. | The driver cannot overtake. |
| `v_mps` | Measured speed | v_mps | m/s | The feedback. | The controller is blind. |
| `CC_ModeLogic` | Switch, edges, delta, brake, pedal, speed | mode and v_set | name, km/h | A Stateflow chart with the same four states as the hand-built one. | Cruise pushes when it must not. |
| `SetSpeed_Mgr` | 4 buttons | set_rise, res_rise, delta (+1, -1, +5 or -5 km/h) | 0 or 1, km/h | Knows short and long presses. In the hand-built model this is a sampler and an edge block per button, without long press. | One press counts many times. |
| `Speed_Ctrl` | mode, v_set_kph, v_mps | Force, acceleration request, reference speed | N, m/s^2, km/h | The whole control law in 32 lines of code. | You have to read the code to find the mistake. |
| `mps_to_kph` | v_mps | v * 3.6 | km/h | The logic uses km/h. | 80 km/h looks like 22, so cruise refuses to engage. |
| `F_cc_N` | Force | F_cc_N | N | To the engine. | No push. |
| `a_cmd_mps2` | Request | a_cmd_mps2 | m/s^2 | For test REQ-07. | The limit cannot be tested. |
| `mode` | Mode | mode | name | For the driver display and the tests. | Nobody knows the state. |
| `v_set_kph` | Set speed | v_set_kph | km/h | For the driver display and the tests. | The driver sees no set speed. |
| `v_ref_kph` | Reference | v_ref_kph | km/h | Shows the slowly moving target. | The ramp cannot be checked. |

<details><summary>Wires</summary>

| Wire | From | To | Unit |
|---|---|---|---|
| `set_btn` | `set_btn` | `SetSpeed_Mgr` | 0 or 1 |
| `res_btn` | `res_btn` | `SetSpeed_Mgr` | 0 or 1 |
| `acc_btn` | `acc_btn` | `SetSpeed_Mgr` | 0 or 1 |
| `dec_btn` | `dec_btn` | `SetSpeed_Mgr` | 0 or 1 |
| `cc_on` | `cc_on` | `CC_ModeLogic` | 0 or 1 |
| `set_rise` | `SetSpeed_Mgr` | `CC_ModeLogic` | 0 or 1 |
| `res_rise` | `SetSpeed_Mgr` | `CC_ModeLogic` | 0 or 1 |
| `delta` | `SetSpeed_Mgr` | `CC_ModeLogic` | km/h |
| `brake` | `brake` | `CC_ModeLogic` | 0 or 1 |
| `pedal` | `pedal` | `CC_ModeLogic` | 0 to 1 |
| `v_mps` | `v_mps` | `mps_to_kph`, `Speed_Ctrl` | m/s |
| `v_kph` | `mps_to_kph` | `CC_ModeLogic` | km/h |
| `mode` | `CC_ModeLogic` | `Speed_Ctrl`, `mode` | name |
| `v_set_kph` | `CC_ModeLogic` | `Speed_Ctrl`, `v_set_kph` | km/h |
| `F_cc_N` | `Speed_Ctrl` | `F_cc_N` | N |
| `a_cmd_mps2` | `Speed_Ctrl` | `a_cmd_mps2` | m/s^2 |
| `v_ref_kph` | `Speed_Ctrl` | `v_ref_kph` | km/h |

</details>

## Built by AI: Speed control

![Speed control](images/ai_speed_control.png)

The green and white part is the PI controller you know. The three orange blocks make the AI version smoother.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `v_set_kph` | The set speed | The same speed, divided by 3.6 | m/s | What the driver wants. | No target. |
| `ramp` | The target in m/s | vref: a target that walks to the set speed (`moves slowly`) | m/s | The target does not jump, so the error stays small and the limit is never needed. | Without it the controller jumps like the hand-built one. |
| `engine_model` | vref | vrm: vref, as late as the engine (`where the car should be`) | m/s | Without this, the normal engine delay looks like an error, and the memory fills up for nothing. | If the real engine is slower than 0.3 s, this guess is wrong and the car overshoots. |
| `speed_error` | vrm and the measured speed | The error (`vrm - v`) | m/s | Compared with where the car should be now, not with the final target. | Everything after it is wrong. |
| `v_mps` | The measured speed | The same speed | m/s | The feedback. | The controller is blind. |
| `Kp` | The error | The instant reaction (`Kp * error (Kp = 1)`) | m/s^2 | Same as by hand. | Slow reaction. |
| `integral` | The error and what the limit cut off | The memory (`Ki, Kb, 10 ms`) | m/s^2 | The same integrator as by hand, in one line of code, including the anti-windup. | The hill is never fully corrected. |
| `add_parts` | P, I and the target acceleration | The request before the limit (`P + I + a_ff`) | m/s^2 | One part more than by hand. | One of the three has no effect. |
| `target_acceleration` | How fast the target moves | 1 m/s^2 while it walks, then 0 (`d(vref)/dt`) | m/s^2 | Tells the engine to push at once. No error is needed first. | The car follows late. |
| `comfort_limit` | The request | The limited request (`-2 to +2 m/s^2`) | m/s^2 | REQ-07. In the measured drives it is never reached. | Uncomfortable, but no current test would notice. |
| `times_mass` | The limited request | The force for it (`F = m * a`) | N | Newton. | 1500 times too small. |
| `known_losses` | The measured speed | The force needed anyway (`k*v^2 + Crr*m*g`) | N | The same feed-forward as by hand. | The memory has to learn it. |
| `add_forces` | Both forces | The total | N | Correction plus known losses. | Too little force. |
| `force_limit` | The total | What the engine can give (`-1500 to 4500 N`) | N | The software knows the engine limits. By hand, only the engine itself has them. | The software believes in a force that does not come. |
| `F_cc_N` | The force | To the engine | N | 0 N outside ENGAGED, for REQ-04. | The car keeps pulling after you brake. |

<details><summary>Wires</summary>

| Wire | From | To | Unit |
|---|---|---|---|
| no name | `v_set_kph` | `ramp` | m/s |
| `vref` | `ramp` | `engine_model`, `target_acceleration` | m/s |
| `vrm` | `engine_model` | `speed_error` | m/s |
| `v` | `v_mps` | `speed_error`, `known_losses` | m/s |
| `error` | `speed_error` | `Kp`, `integral` | m/s |
| `P` | `Kp` | `add_parts` | m/s^2 |
| `I` | `integral` | `add_parts` | m/s^2 |
| `a_ff` | `target_acceleration` | `add_parts` | m/s^2 |
| `a_uns` | `add_parts` | `comfort_limit`, `integral` | m/s^2 |
| `a_cmd` | `comfort_limit` | `times_mass` | m/s^2 |
| no name | `times_mass` | `add_forces` | N |
| no name | `known_losses` | `add_forces` | N |
| no name | `add_forces` | `force_limit` | N |
| no name | `force_limit` | `F_cc_N` | N |

</details>

## Built by AI: Engine

Built separately, block for block the same idea. Only the names differ.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `F_cmd_N` | Force request | F_cmd_N | N | What the driver or cruise asks for. | 0 N: the car slows down. |
| `F_state` | Rate of change | The actual force | N | Adds up the changes. Starts at the force that holds the speed. | A jerk at the start. |
| `Force_Limits` | The request | The request between -1500 and 4500 N | N | A real engine has limits. | The car brakes harder than any engine can. |
| `Sum` | Limited request and actual force | What is still missing | N | The bigger the gap, the faster the change. | The force runs away. |
| `inv_tau` | The gap | gap / 0.3 s | N/s | The engine delay. | Too fast or too slow an engine. |
| `F_act_N` | Actual force | F_act_N | N | To the car. | A perfect engine without delay. |

<details><summary>Wires</summary>

| Wire | From | To | Unit |
|---|---|---|---|
| `F_cmd_N` | `F_cmd_N` | `Force_Limits` | N |
| no name | `Force_Limits` | `Sum` | N |
| no name | `Sum` | `inv_tau` | N |
| no name | `inv_tau` | `F_state` | N/s |
| `F_act_N` | `F_state` | `F_act_N`, `Sum` | N |

</details>

## Built by AI: Vehicle

The brake force is the difference: here the brake slows the car, in the hand-built model it only switches cruise off.

| Block | Reads | Gives | Unit | Why it is there | If it is wrong |
|---|---|---|---|---|---|
| `F_act_N` | Engine force | F_act_N | N | Pushes the car. | The car only slows down. |
| `brake_pedal` | Brake pedal | brake_pedal | 0 or 1 | The real brake. | The driver cannot stop. |
| `grade_pct` | Road grade | grade_pct | percent | The hill. | No hill is felt. |
| `F_brake_max` | Brake pedal | Up to 9000 N | N | The service brake. | The car cannot stop. |
| `F_grade` | sin(angle) | Hill force | N | 735 N on a 5% hill. | The hill test means nothing. |
| `F_roll` | cos(angle) | Rolling resistance | N | 177 N on a flat road. | The steady force is wrong. |
| `Force_Balance` | Five forces: + - - - - | What is left | N | Newton: the sum of the forces. | One wrong sign and drag pushes the car. |
| `atan` | Ratio | Angle | rad | Sine and cosine need an angle. | Only roughly right on steep hills. |
| `brake_if_moving` | Brake force, speed, 0 | The brake force only while the car moves | N | A brake can stop a car but not reverse it. | The car drives backwards after braking. |
| `cos` | Angle | cos(angle) | no unit | The part of the weight on the road. | Wrong rolling resistance. |
| `inv_mass` | Net force | a = F / m | m/s^2 | F = m * a. | A car of the wrong weight. |
| `k_drag` | v squared | Air drag | N | 200 N at 80 km/h. | The car seems to hold any speed for free. |
| `pct_to_frac` | Percent | grade / 100 | ratio | 5% rises 5 m in 100 m. | A hill 100 times too steep. |
| `sin` | Angle | sin(angle) | no unit | The part of the weight that pulls back. | A flat road acts like a wall. |
| `v_sq` | v, twice | v * v | m^2/s^2 | Drag grows with the square. | Right at one speed only. |
| `v_state` | Acceleration | Speed, never below 0 | m/s | Adds up acceleration over time. | The car starts parked or drives backwards. |
| `zero` | Nothing | 0 | N | The brake force when the car stands still. | A brake would push a standing car backwards. |
| `v_mps` | Speed | v_mps | m/s | To the controller. | No feedback. |
| `a_mps2` | Acceleration | a_mps2 | m/s^2 | For comfort checks. | Acceleration must be calculated later. |

<details><summary>Wires</summary>

| Wire | From | To | Unit |
|---|---|---|---|
| `F_act_N` | `F_act_N` | `Force_Balance` | N |
| no name | `k_drag` | `Force_Balance` | N |
| no name | `F_roll` | `Force_Balance` | N |
| no name | `F_grade` | `Force_Balance` | N |
| no name | `brake_if_moving` | `Force_Balance` | N |
| no name | `Force_Balance` | `inv_mass` | N |
| `a_mps2` | `inv_mass` | `v_state`, `a_mps2` | m/s^2 |
| `v_mps` | `v_state` | `v_mps`, `v_sq`, `brake_if_moving` | m/s |
| no name | `v_sq` | `k_drag` | m^2/s^2 |
| `grade_pct` | `grade_pct` | `pct_to_frac` | percent |
| no name | `pct_to_frac` | `atan` | ratio |
| no name | `atan` | `cos`, `sin` | rad |
| no name | `cos` | `F_roll` | no unit |
| no name | `sin` | `F_grade` | no unit |
| `brake_pedal` | `brake_pedal` | `F_brake_max` | 0 or 1 |
| no name | `F_brake_max` | `brake_if_moving` | N |
| no name | `zero` | `brake_if_moving` | N |

</details>
