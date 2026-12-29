function build_plant(root)
%BUILD_PLANT  Create models/plant_vehicle.slx (SPEC §3).
%   Powertrain_Actuator : saturation + first-order lag (tau)
%   Longitudinal_Dyn    : m dv/dt = F - 1/2 rho Cd A v^2 - Crr m g cos(th) - m g sin(th) - F_brake
mdl = 'plant_vehicle';
if bdIsLoaded(mdl), close_system(mdl, 0); end
f_slx = fullfile(root,'models',[mdl '.slx']); if exist(f_slx,'file'), delete(f_slx); end
new_system(mdl);
set_param(mdl, 'SolverType','Fixed-step', 'Solver','ode4', 'FixedStep','1e-3');
% a_mps2 is direct feedthrough but v_mps is not; resolve feedthrough per port so the
% Model block does not create an artificial algebraic loop through v_mps.
set_param(mdl, 'ModelReferenceMinAlgLoopOccurrences', 'on');

% ---------- top-level ports ----------
add_block('simulink/Sources/In1',  [mdl '/F_cmd_N'],     'Position',[30 63 60 77]);
add_block('simulink/Sources/In1',  [mdl '/brake_pedal'], 'Position',[30 163 60 177], 'Port','2', 'SampleTime','0.01');
add_block('simulink/Sources/In1',  [mdl '/grade_pct'],   'Position',[30 213 60 227], 'Port','3', 'SampleTime','0.01');
add_block('simulink/Sinks/Out1',   [mdl '/v_mps'],       'Position',[640 113 670 127]);
add_block('simulink/Sinks/Out1',   [mdl '/a_mps2'],      'Position',[640 163 670 177], 'Port','2');
add_block('simulink/Sinks/Out1',   [mdl '/F_act_N'],     'Position',[640 43 670 57],   'Port','3');

% ---------- Powertrain_Actuator ----------
act = [mdl '/Powertrain_Actuator'];
add_block('built-in/Subsystem', act, 'Position',[130 45 270 95], 'BackgroundColor','lightBlue');
add_block('simulink/Sources/In1', [act '/F_cmd_N'], 'Position',[20 53 50 67]);
add_block('simulink/Discontinuities/Saturation', [act '/Force_Limits'], 'Position',[90 45 130 75], ...
    'UpperLimit','P.Fmax', 'LowerLimit','P.Fmin');
add_block('simulink/Math Operations/Sum', [act '/Sum'], 'Position',[170 50 190 70], 'Inputs','+-', 'IconShape','round');
add_block('simulink/Math Operations/Gain', [act '/inv_tau'], 'Position',[220 45 270 75], 'Gain','1/P.tau');
add_block('simulink/Continuous/Integrator', [act '/F_state'], 'Position',[300 45 335 75], 'InitialCondition','P.F0');
add_block('simulink/Sinks/Out1', [act '/F_act_N'], 'Position',[390 53 420 67]);
add_line(act, 'F_cmd_N/1', 'Force_Limits/1');
add_line(act, 'Force_Limits/1', 'Sum/1');
add_line(act, 'Sum/1', 'inv_tau/1');
add_line(act, 'inv_tau/1', 'F_state/1');
h = add_line(act, 'F_state/1', 'F_act_N/1'); set_param(h, 'Name','F_act_N');
add_line(act, 'F_state/1', 'Sum/2', 'autorouting','on');

% ---------- Longitudinal_Dyn ----------
dyn = [mdl '/Longitudinal_Dyn'];
add_block('built-in/Subsystem', dyn, 'Position',[360 95 520 195], 'BackgroundColor','lightBlue');
L = @(n) [dyn '/' n];
add_block('simulink/Sources/In1', L('F_act_N'),     'Position',[20 33 50 47]);
add_block('simulink/Sources/In1', L('brake_pedal'), 'Position',[20 333 50 347], 'Port','2');
add_block('simulink/Sources/In1', L('grade_pct'),   'Position',[20 213 50 227], 'Port','3');
% aero drag  k_drag * v^2
add_block('simulink/Math Operations/Product', L('v_sq'), 'Position',[230 100 260 130], 'Inputs','2');
add_block('simulink/Math Operations/Gain', L('k_drag'), 'Position',[290 100 340 130], 'Gain','P.k_drag');
% grade: theta = atan(grade/100)
add_block('simulink/Math Operations/Gain', L('pct_to_frac'), 'Position',[80 205 120 235], 'Gain','1/100');
add_block('simulink/Math Operations/Trigonometric Function', L('atan'), 'Position',[150 205 190 235], 'Operator','atan');
add_block('simulink/Math Operations/Trigonometric Function', L('cos'),  'Position',[230 165 260 195], 'Operator','cos');
add_block('simulink/Math Operations/Trigonometric Function', L('sin'),  'Position',[230 245 260 275], 'Operator','sin');
add_block('simulink/Math Operations/Gain', L('F_roll'),  'Position',[290 165 340 195], 'Gain','P.Crr*P.m*P.g');
add_block('simulink/Math Operations/Gain', L('F_grade'), 'Position',[290 245 340 275], 'Gain','P.m*P.g');
% brake: active only while moving
add_block('simulink/Math Operations/Gain', L('F_brake_max'), 'Position',[80 325 130 355], 'Gain','P.Fbrake');
add_block('simulink/Sources/Constant', L('zero'), 'Position',[200 380 230 400], 'Value','0');
add_block('simulink/Signal Routing/Switch', L('brake_if_moving'), 'Position',[290 320 330 400], ...
    'Criteria','u2 > Threshold', 'Threshold','0.05');
% force balance
add_block('simulink/Math Operations/Sum', L('Force_Balance'), 'Position',[400 20 430 360], 'Inputs','+----', 'IconShape','rectangular');
add_block('simulink/Math Operations/Gain', L('inv_mass'), 'Position',[470 175 520 205], 'Gain','1/P.m');
add_block('simulink/Continuous/Integrator', L('v_state'), 'Position',[560 175 595 205], ...
    'InitialCondition','P.v0_mps', 'LimitOutput','on', 'LowerSaturationLimit','0', 'UpperSaturationLimit','inf');
add_block('simulink/Sinks/Out1', L('v_mps'),  'Position',[660 183 690 197]);
add_block('simulink/Sinks/Out1', L('a_mps2'), 'Position',[660 243 690 257], 'Port','2');

add_line(dyn, 'F_act_N/1', 'Force_Balance/1');
add_line(dyn, 'k_drag/1', 'Force_Balance/2');
add_line(dyn, 'F_roll/1', 'Force_Balance/3');
add_line(dyn, 'F_grade/1', 'Force_Balance/4');
add_line(dyn, 'brake_if_moving/1', 'Force_Balance/5');
add_line(dyn, 'Force_Balance/1', 'inv_mass/1');
h = add_line(dyn, 'inv_mass/1', 'v_state/1'); set_param(h,'Name','a_mps2');
add_line(dyn, 'inv_mass/1', 'a_mps2/1', 'autorouting','on');
h = add_line(dyn, 'v_state/1', 'v_mps/1'); set_param(h,'Name','v_mps');
add_line(dyn, 'v_state/1', 'v_sq/1', 'autorouting','on');
add_line(dyn, 'v_state/1', 'v_sq/2', 'autorouting','on');
add_line(dyn, 'v_state/1', 'brake_if_moving/2', 'autorouting','on');
add_line(dyn, 'v_sq/1', 'k_drag/1');
add_line(dyn, 'grade_pct/1', 'pct_to_frac/1');
add_line(dyn, 'pct_to_frac/1', 'atan/1');
add_line(dyn, 'atan/1', 'cos/1', 'autorouting','on');
add_line(dyn, 'atan/1', 'sin/1', 'autorouting','on');
add_line(dyn, 'cos/1', 'F_roll/1');
add_line(dyn, 'sin/1', 'F_grade/1');
add_line(dyn, 'brake_pedal/1', 'F_brake_max/1');
add_line(dyn, 'F_brake_max/1', 'brake_if_moving/1', 'autorouting','on');
add_line(dyn, 'zero/1', 'brake_if_moving/3', 'autorouting','on');

% ---------- top-level wiring ----------
h = add_line(mdl, 'F_cmd_N/1', 'Powertrain_Actuator/1'); set_param(h,'Name','F_cmd_N');
h = add_line(mdl, 'Powertrain_Actuator/1', 'Longitudinal_Dyn/1'); set_param(h,'Name','F_act_N');
add_line(mdl, 'Powertrain_Actuator/1', 'F_act_N/1', 'autorouting','on');
add_line(mdl, 'brake_pedal/1', 'Longitudinal_Dyn/2', 'autorouting','on');
add_line(mdl, 'grade_pct/1', 'Longitudinal_Dyn/3', 'autorouting','on');
h = add_line(mdl, 'Longitudinal_Dyn/1', 'v_mps/1'); set_param(h,'Name','v_mps');
h = add_line(mdl, 'Longitudinal_Dyn/2', 'a_mps2/1'); set_param(h,'Name','a_mps2');

add_note(mdl, 'Vehicle plant: m dv/dt = F_act - k_drag v^2 - Crr m g cos(th) - m g sin(th) - F_brake', [130 260]);
save_system(mdl, fullfile(root,'models',[mdl '.slx']));
fprintf('Built %s\n', mdl);
end
