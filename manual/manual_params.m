% manual_params.m - every number the model and the tests use
% Which model the tests use. Normally the hand-built one.
if ~exist('use_model', 'var'), use_model = 'Cruise_control_manual'; end
mdl = use_model;
if strcmp(mdl, 'cruise_control_learn')      % labelled copy: clear block names
    brake_block = [mdl '/brake_button'];
    switch_block = [mdl '/cc_switch'];
else                                        % original names
    brake_block = [mdl '/Pulse Generator5'];
    switch_block = [mdl '/Step'];
end

% Vehicle
m    = 1500;                     % mass [kg]
Cd   = 0.30;                     % air drag coefficient
A    = 2.2;                      % front area [m^2]
rho  = 1.225;                    % air density [kg/m^3]
Crr  = 0.012;                    % rolling resistance
g    = 9.81;                     % gravity [m/s^2]
tau  = 0.30;                     % engine delay [s]
Fmax = 4500; Fmin = -1500;       % force limits [N]

% Values worked out from the above
k_drag = 0.5*rho*Cd*A;
v0 = 80/3.6;                     % start speed [m/s]
F0 = k_drag*v0^2 + Crr*m*g;      % force that holds the start speed [N]

% Controller
Ts = 0.01; Kp = 1.0; Ki = 0.15; Kb = 2.0;

% Test inputs, 0 = off. Each test switches on only what it needs.
hill = 0;                        % road grade from 40 s [%]
jump = 0;                        % set-speed jump at 40 s [km/h]
