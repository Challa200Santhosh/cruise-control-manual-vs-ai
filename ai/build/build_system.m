function build_system(root)
%BUILD_SYSTEM  Create models/cc_system.slx: test harness + Model References.
%   Scenario (From Workspace SCN) -> Driver_Inputs -> CC_Controller (model ref)
%   -> Vehicle_Plant (model ref) -> logging (LOG).
%   SCN columns: [t cc_on set res acc dec brake pedal_cmd grade drv_en drv_tgt_kph]
mdl = 'cc_system';
if bdIsLoaded(mdl), close_system(mdl, 0); end
f_slx = fullfile(root,'models',[mdl '.slx']); if exist(f_slx,'file'), delete(f_slx); end
new_system(mdl);
set_param(mdl, 'SolverType','Fixed-step', 'Solver','ode4', 'FixedStep','1e-3', ...
    'StopTime','T_END', 'AutoInsertRateTranBlk','on', 'ReturnWorkspaceOutputs','on');
B = @(n) [mdl '/' n];

% ---------- scenario ----------
add_block('simulink/Sources/From Workspace', B('Scenario'), 'Position',[20 180 110 220], ...
    'VariableName','SCN', 'Interpolate','off', 'SampleTime','0.01', ...
    'OutputAfterFinalValue','Holding final value');
add_block('simulink/Signal Routing/Demux', B('Driver_Inputs'), 'Position',[150 20 155 400], 'Outputs','10');

% ---------- driver model (test harness) ----------
blk = B('Driver_Model');
add_block('simulink/User-Defined Functions/MATLAB Function', blk, 'Position',[230 400 360 470]);
rt = sfroot; ch = rt.find('-isa','Stateflow.EMChart','Path',blk);
ch.Script = fileread(fullfile(root,'build','fcn_Driver_Model.m'));
for p = {'C','P'}
    d = ch.find('-isa','Stateflow.Data','Name',p{1}); d.Scope = 'Parameter';
end
add_block('simulink/Math Operations/MinMax', B('Pedal_Arbiter'), 'Position',[400 320 430 380], ...
    'Function','max', 'Inputs','2');

% ---------- controller & plant (model references) ----------
add_block('simulink/Ports & Subsystems/Model', B('CC_Controller'), 'Position',[520 40 700 420], ...
    'ModelName','cc_controller', 'BackgroundColor','yellow');
add_block('simulink/Math Operations/Gain', B('Pedal_to_Force'), 'Position',[760 440 810 470], 'Gain','P.Fmax');
add_block('simulink/Math Operations/Sum', B('F_total'), 'Position',[850 60 870 80], 'Inputs','++', 'IconShape','round');
add_block('simulink/Ports & Subsystems/Model', B('Vehicle_Plant'), 'Position',[920 40 1080 200], ...
    'ModelName','plant_vehicle', 'BackgroundColor','cyan');
add_block('simulink/Math Operations/Gain', B('v_kph'), 'Position',[1130 45 1170 75], 'Gain','3.6');
add_block('simulink/Signal Attributes/Data Type Conversion', B('mode_to_double'), 'Position',[760 150 810 180], ...
    'OutDataTypeStr','double');

% ---------- sensor sampling into the 10 ms controller ----------
add_block('simulink/Discrete/Zero-Order Hold', B('Sample_pedal'), 'Position',[455 335 485 365], 'SampleTime','0.01');
add_block('simulink/Discrete/Zero-Order Hold', B('Sample_v'), 'Position',[455 455 485 485], 'SampleTime','0.01');

% ---------- logging ----------
add_block('simulink/Signal Routing/Mux', B('Log_Mux'), 'Position',[1250 40 1255 520], 'Inputs','12');
add_block('simulink/Sinks/To Workspace', B('LOG'), 'Position',[1300 265 1370 295], ...
    'VariableName','LOG', 'SaveFormat','Structure With Time', 'SampleTime','0.01');

% ---------- wiring ----------
% controller inputs: cc_on set res acc dec brake pedal v_mps
for k = 1:6
    add_line(mdl, sprintf('Driver_Inputs/%d',k), sprintf('CC_Controller/%d',k), 'autorouting','on');
end
add_line(mdl, 'Scenario/1', 'Driver_Inputs/1');
add_line(mdl, 'Driver_Inputs/7', 'Pedal_Arbiter/1', 'autorouting','on');           % explicit pedal
add_line(mdl, 'Driver_Inputs/9', 'Driver_Model/1', 'autorouting','on');            % drv_en
add_line(mdl, 'Driver_Inputs/10','Driver_Model/2', 'autorouting','on');            % drv_tgt
add_line(mdl, 'Driver_Model/1', 'Pedal_Arbiter/2', 'autorouting','on');
h = add_line(mdl, 'Pedal_Arbiter/1', 'Sample_pedal/1', 'autorouting','on'); set_param(h,'Name','pedal');
add_line(mdl, 'Sample_pedal/1', 'CC_Controller/7', 'autorouting','on');
add_line(mdl, 'Pedal_Arbiter/1', 'Pedal_to_Force/1', 'autorouting','on');
h = add_line(mdl, 'Vehicle_Plant/1', 'Sample_v/1', 'autorouting','on'); set_param(h,'Name','v_mps');
add_line(mdl, 'Sample_v/1', 'CC_Controller/8', 'autorouting','on');
add_line(mdl, 'Vehicle_Plant/1', 'Driver_Model/3', 'autorouting','on');
add_line(mdl, 'Vehicle_Plant/1', 'v_kph/1', 'autorouting','on');
h = add_line(mdl, 'CC_Controller/1', 'F_total/1', 'autorouting','on'); set_param(h,'Name','F_cc_N');
add_line(mdl, 'Pedal_to_Force/1', 'F_total/2', 'autorouting','on');
h = add_line(mdl, 'F_total/1', 'Vehicle_Plant/1', 'autorouting','on'); set_param(h,'Name','F_cmd_N');
add_line(mdl, 'Driver_Inputs/6', 'Vehicle_Plant/2', 'autorouting','on');            % brake pedal
add_line(mdl, 'Driver_Inputs/8', 'Vehicle_Plant/3', 'autorouting','on');            % grade
add_line(mdl, 'CC_Controller/3', 'mode_to_double/1', 'autorouting','on');

% LOG columns: 1 v_kph 2 v_set 3 v_ref 4 mode 5 F_cc 6 F_act 7 F_drv 8 a_cmd 9 pedal 10 grade 11 brake 12 a_veh
src = {'v_kph/1','CC_Controller/4','CC_Controller/5','mode_to_double/1','CC_Controller/1', ...
       'Vehicle_Plant/3','Pedal_to_Force/1','CC_Controller/2','Pedal_Arbiter/1', ...
       'Driver_Inputs/8','Driver_Inputs/6','Vehicle_Plant/2'};
for k = 1:numel(src)
    add_line(mdl, src{k}, sprintf('Log_Mux/%d',k), 'autorouting','on');
end
add_line(mdl, 'Log_Mux/1', 'LOG/1');

add_note(mdl, 'Cruise Control MBD - system / MIL test harness (scenario -> controller -> plant)', [20 520]);
save_system(mdl, fullfile(root,'models',[mdl '.slx']));
fprintf('Built %s\n', mdl);
end
