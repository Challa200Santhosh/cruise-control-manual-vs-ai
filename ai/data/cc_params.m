%CC_PARAMS  All cruise-control parameters (SPEC.md §3). Run before build/sim.
%   Creates P (plant), C (controller) structs and flat CC_* scalars used by
%   the Stateflow chart, in the caller (base) workspace.

%% ---- Plant (SPEC §3, frozen) ----
P.m       = 1500;      % vehicle mass [kg]
P.Cd      = 0.30;      % drag coefficient [-]
P.A       = 2.2;       % frontal area [m^2]
P.rho     = 1.225;     % air density [kg/m^3]
P.Crr     = 0.012;     % rolling resistance [-]
P.g       = 9.81;      % gravity [m/s^2]
P.tau     = 0.30;      % powertrain actuator time constant [s]
P.Fmax    = 4500;      % max traction force [N]
P.Fmin    = -1500;     % max engine-braking force available to CC [N]
P.Fbrake  = 9000;      % service-brake force at full pedal [N] (test harness)
P.k_drag  = 0.5*P.rho*P.Cd*P.A;   % aero coefficient [N/(m/s)^2]
P.v0_mps  = 80/3.6;    % initial speed [m/s] (overwritten per test)
P.F0      = P.k_drag*P.v0_mps^2 + P.Crr*P.m*P.g;  % trimmed initial force [N]

%% ---- Controller (design: design/tune_pi.m) ----
C.Ts        = 0.01;    % controller sample time [s] (REQ-10)
C.Kp        = 1.0;     % proportional gain [1/s]
C.Ki        = 0.15;    % integral gain [1/s^2]
C.Kb        = 2.0;     % back-calculation anti-windup gain [1/s]
C.a_max     = 2.0;     % comfort accel limit [m/s^2] (REQ-07)
C.a_min     = -2.0;
C.ramp      = 1.0;     % set-speed reference ramp rate [m/s^2]
C.long_t    = 0.8;     % long-press threshold [s] (REQ-03)
C.step_short= 1;       % [km/h]
C.step_long = 5;       % [km/h]
C.drv_K     = 0.30;    % test-harness driver model gain [1/(m/s)]

%% ---- Mode-logic thresholds (flat scalars for Stateflow) ----
CC_VMIN    = 30;    % [km/h] engage range (REQ-01)
CC_VMAX    = 130;   % [km/h]
CC_HYST    = 5;     % [km/h] disengage hysteresis outside range (design decision)
CC_OVR_ON  = 0.10;  % accel pedal fraction to enter OVERRIDE (REQ-09)
CC_OVR_OFF = 0.05;  % accel pedal fraction to leave OVERRIDE
