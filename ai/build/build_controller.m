function build_controller(root)
%BUILD_CONTROLLER  Create models/cc_controller.slx (the "software", discrete 10 ms).
%   SetSpeed_Mgr  (MATLAB Function) : button edge detection, short/long press (REQ-02/03)
%   CC_ModeLogic  (Stateflow)       : OFF / STANDBY / ENGAGED / OVERRIDE (REQ-01/04/05/09)
%   Speed_Ctrl    (MATLAB Function) : 2-DOF PI + anti-windup + accel limit + feed-forward (REQ-06/07/08/10)
mdl = 'cc_controller';
if bdIsLoaded(mdl), close_system(mdl, 0); end
f_slx = fullfile(root,'models',[mdl '.slx']); if exist(f_slx,'file'), delete(f_slx); end
new_system(mdl);
set_param(mdl, 'SolverType','Fixed-step', 'Solver','FixedStepDiscrete', 'FixedStep','auto');

% ---------- inports (all 10 ms) ----------
in = {'cc_on','set_btn','res_btn','acc_btn','dec_btn','brake','pedal','v_mps'};
for k = 1:numel(in)
    add_block('simulink/Sources/In1', [mdl '/' in{k}], 'Position',[20 30+60*(k-1) 50 44+60*(k-1)], ...
        'Port',num2str(k), 'SampleTime','0.01');
end
out = {'F_cc_N','a_cmd_mps2','mode','v_set_kph','v_ref_kph'};
for k = 1:numel(out)
    add_block('simulink/Sinks/Out1', [mdl '/' out{k}], 'Position',[900 60+70*(k-1) 930 74+70*(k-1)], 'Port',num2str(k));
end

% ---------- SetSpeed_Mgr ----------
blk = [mdl '/SetSpeed_Mgr'];
add_block('simulink/User-Defined Functions/MATLAB Function', blk, 'Position',[140 60 300 250]);
set_mlfb(blk, fileread(fullfile(root,'build','fcn_SetSpeed_Mgr.m')), {'C'});

% ---------- speed conversion ----------
add_block('simulink/Math Operations/Gain', [mdl '/mps_to_kph'], 'Position',[140 445 190 475], 'Gain','3.6');

% ---------- CC_ModeLogic (Stateflow) ----------
build_mode_chart(mdl, [mdl '/CC_ModeLogic'], [380 40 560 470]);

% ---------- Speed_Ctrl ----------
blk = [mdl '/Speed_Ctrl'];
add_block('simulink/User-Defined Functions/MATLAB Function', blk, 'Position',[660 60 820 300]);
set_mlfb(blk, fileread(fullfile(root,'build','fcn_Speed_Ctrl.m')), {'C','P'});

% ---------- wiring ----------
add_line(mdl, 'set_btn/1', 'SetSpeed_Mgr/1');
add_line(mdl, 'res_btn/1', 'SetSpeed_Mgr/2');
add_line(mdl, 'acc_btn/1', 'SetSpeed_Mgr/3');
add_line(mdl, 'dec_btn/1', 'SetSpeed_Mgr/4');
% chart inputs: cc_on, set_rise, res_rise, delta, brake, pedal, v_kph
add_line(mdl, 'cc_on/1',          'CC_ModeLogic/1', 'autorouting','on');
add_line(mdl, 'SetSpeed_Mgr/1',   'CC_ModeLogic/2', 'autorouting','on');
add_line(mdl, 'SetSpeed_Mgr/2',   'CC_ModeLogic/3', 'autorouting','on');
add_line(mdl, 'SetSpeed_Mgr/3',   'CC_ModeLogic/4', 'autorouting','on');
add_line(mdl, 'brake/1',          'CC_ModeLogic/5', 'autorouting','on');
add_line(mdl, 'pedal/1',          'CC_ModeLogic/6', 'autorouting','on');
add_line(mdl, 'v_mps/1',          'mps_to_kph/1');
h = add_line(mdl, 'mps_to_kph/1', 'CC_ModeLogic/7', 'autorouting','on'); set_param(h,'Name','v_kph');
% speed controller inputs: mode, v_set_kph, v_mps
h = add_line(mdl, 'CC_ModeLogic/1', 'Speed_Ctrl/1', 'autorouting','on'); set_param(h,'Name','mode');
h = add_line(mdl, 'CC_ModeLogic/2', 'Speed_Ctrl/2', 'autorouting','on'); set_param(h,'Name','v_set_kph');
add_line(mdl, 'v_mps/1', 'Speed_Ctrl/3', 'autorouting','on');
add_line(mdl, 'Speed_Ctrl/1', 'F_cc_N/1', 'autorouting','on');
add_line(mdl, 'Speed_Ctrl/2', 'a_cmd_mps2/1', 'autorouting','on');
add_line(mdl, 'CC_ModeLogic/1', 'mode/1', 'autorouting','on');
add_line(mdl, 'CC_ModeLogic/2', 'v_set_kph/1', 'autorouting','on');
add_line(mdl, 'Speed_Ctrl/3', 'v_ref_kph/1', 'autorouting','on');

add_note(mdl, 'Cruise-control software component: discrete, Ts = 10 ms (REQ-10)', [140 520]);
save_system(mdl, fullfile(root,'models',[mdl '.slx']));
fprintf('Built %s\n', mdl);
end

% =====================================================================
function set_mlfb(blk, code, params)
%SET_MLFB  Put code into a MATLAB Function block and mark struct args as parameters.
rt = sfroot;
ch = rt.find('-isa','Stateflow.EMChart', 'Path', blk);
ch.Script = code;
for k = 1:numel(params)
    d = ch.find('-isa','Stateflow.Data', 'Name', params{k});
    d.Scope = 'Parameter';
end
end

% =====================================================================
function build_mode_chart(mdl, path, pos)
%BUILD_MODE_CHART  Stateflow mode logic per SPEC §2.1.
add_block('sflib/Chart', path, 'Position', pos);
rt = sfroot;
m  = rt.find('-isa','Simulink.BlockDiagram', 'Name', mdl);
ch = m.find('-isa','Stateflow.Chart', 'Path', path);
ch.ActionLanguage = 'MATLAB';
ch.ChartUpdate = 'DISCRETE';
ch.SampleTime  = '0.01';
% Transition priority is set explicitly via Transition.ExecutionOrder below;
% Stateflow.Chart has no execution-order property to enable in R2024b.

% ---- data (order defines port numbers) ----
inputs = {'cc_on','set_rise','res_rise','delta','brake','pedal','v_kph'};
for k = 1:numel(inputs)
    d = Stateflow.Data(ch); d.Name = inputs{k}; d.Scope = 'Input';
    d.DataType = 'double';
end
d = Stateflow.Data(ch); d.Name = 'mode';  d.Scope = 'Output';
d.DataType = 'Enum: CCMode'; d.Props.InitialValue = 'CCMode.OFF';
d = Stateflow.Data(ch); d.Name = 'v_set'; d.Scope = 'Output';
d.DataType = 'double'; d.Props.InitialValue = '0';
d = Stateflow.Data(ch); d.Name = 'v_set_last'; d.Scope = 'Local';
d.DataType = 'double'; d.Props.InitialValue = '0';
prm = {'CC_VMIN','CC_VMAX','CC_HYST','CC_OVR_ON','CC_OVR_OFF'};
for k = 1:numel(prm)
    d = Stateflow.Data(ch); d.Name = prm{k}; d.Scope = 'Parameter';
end

% ---- states ----
sOFF = Stateflow.State(ch); sOFF.Position = [40 40 160 70];
sOFF.LabelString = sprintf('OFF\nentry: mode = CCMode.OFF;');
sSTB = Stateflow.State(ch); sSTB.Position = [340 40 200 70];
sSTB.LabelString = sprintf('STANDBY\nentry: mode = CCMode.STANDBY;');
sENG = Stateflow.State(ch); sENG.Position = [300 230 300 130];
sENG.LabelString = sprintf(['ENGAGED\nentry: mode = CCMode.ENGAGED;\n' ...
    'during:\nif set_rise\n  v_set = round(v_kph);\nend\n' ...
    'v_set = min(max(v_set + delta, CC_VMIN), CC_VMAX);\nv_set_last = v_set;']);
sOVR = Stateflow.State(ch); sOVR.Position = [720 245 240 100];
sOVR.LabelString = sprintf(['OVERRIDE\nentry: mode = CCMode.OVERRIDE;\n' ...
    'during:\nv_set = min(max(v_set + delta, CC_VMIN), CC_VMAX);\nv_set_last = v_set;']);

% ---- default transition ----
t0 = Stateflow.Transition(ch); t0.Destination = sOFF; t0.DestinationOClock = 0;
t0.SourceEndpoint = t0.DestinationEndpoint - [0 30];
t0.Midpoint = t0.DestinationEndpoint - [0 15];

stay = '(v_kph >= CC_VMIN - CC_HYST) && (v_kph <= CC_VMAX + CC_HYST)';
inrg = '(v_kph >= CC_VMIN) && (v_kph <= CC_VMAX) && (brake < 0.5)';
tr = {
 % src  dst   label                                                                     order
  sOFF, sSTB, '[cc_on > 0.5]', 1
  sSTB, sOFF, '[cc_on < 0.5]', 1
  sSTB, sENG, ['[set_rise && ' inrg ']{v_set = round(v_kph);}'], 2
  sSTB, sENG, ['[res_rise && (v_set_last > 0) && ' inrg ']{v_set = v_set_last;}'], 3
  sENG, sOFF, '[cc_on < 0.5]', 1
  sENG, sSTB, ['[(brake > 0.5) || ~(' stay ')]{v_set_last = v_set;}'], 2
  sENG, sOVR, '[pedal > CC_OVR_ON]', 3
  sOVR, sOFF, '[cc_on < 0.5]', 1
  sOVR, sSTB, ['[(brake > 0.5) || ~(' stay ')]{v_set_last = v_set;}'], 2
  sOVR, sENG, '[pedal < CC_OVR_OFF]', 3
};
for k = 1:size(tr,1)
    t = Stateflow.Transition(ch);
    t.Source = tr{k,1}; t.Destination = tr{k,2};
    t.LabelString = tr{k,3};
    t.ExecutionOrder = tr{k,4};
end
end
