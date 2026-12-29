function make_learning_model()
% Makes cruise_control_learn.slx: the hand-built model with clear names,
% colours, notes, units and a tidy layout. The original is not changed.
%
% Only labels and layout change. Every wire is read from the original,
% then drawn again between the same ports. run_learning_tests proves that
% the behaviour is the same.
here = fileparts(mfilename('fullpath'));
src  = fullfile(here, '..', '..', 'manual', 'Cruise_control_manual.slx');
mdl  = 'cruise_control_learn';
dst  = fullfile(here, [mdl '.slx']);
if bdIsLoaded(mdl), close_system(mdl, 0); end
copyfile(src, dst, 'f'); fileattrib(dst, '+w');
load_system(dst);

% Each row: block number in the original, new name, position, colour, note under the block, wire name

%% PI controller
T = {
  68, 'v_sampled_mps', [50, 93, 80, 107], 'white', '', 'v_sampled_mps'
  87, 'v_target_mps', [50, 173, 80, 187], 'white', '', 'v_target_mps'
  40, 'speed_error', [170, 90, 190, 110], 'white', 'target - speed', 'error'
  41, 'Kp_gain', [520, 80, 570, 120], '[0.78,0.93,0.78]', 'Kp * error  (Kp = 1)', 'P_part'
  54, 'Ki_gain', [270, 200, 320, 240], '[0.78,0.93,0.78]', 'Ki * error  (Ki = 0.15)', ''
  59, 'add_correction', [390, 210, 410, 230], 'white', '+ anti-windup', ''
  48, 'times_Ts', [470, 200, 515, 240], 'white', '* 0.01 s', ''
  52, 'I_next', [590, 200, 620, 240], 'white', 'I_now + change', 'I_next'
  51, 'memory_I', [690, 200, 735, 240], '[1.00,0.94,0.68]', 'keeps I for 10 ms', 'I_part'
  55, 'P_plus_I', [790, 90, 810, 110], 'white', 'P + I', 'a_unlimited'
  56, 'comfort_limit', [900, 80, 945, 120], '[0.78,0.93,0.78]', '-2 to +2 m/s^2', 'a_request'
  69, 'a_request', [1080, 93, 1110, 107], 'white', '', ''
  57, 'limit_cut_off', [830, 325, 850, 345], 'white', 'limited - unlimited', ''
  58, 'Kb_gain', [600, 315, 650, 355], '[0.78,0.93,0.78]', 'Kb * cut  (Kb = 2)', ''
};
label_system(mdl, Simulink.ID.getFullName([mdl ':67']), T, [], [57, 58], [40, 59, 55, 57], 'PI CONTROLLER:  a_request  =  limit( Kp * error  +  integral ,  -2 to +2 m/s^2 )', 'Top row: react now (P).  Middle row: remember (I), built by hand as I_next = I_now + Ts * input.  Bottom row: anti-windup, stop remembering when the limit is active.', {});

%% Controller
T = {
  37, 'v_mps', [60, 148, 90, 162], 'white', '', ''
  88, 'v_target_mps', [60, 218, 90, 232], 'white', '', 'v_target_mps'
  89, 'engaged', [380, 45, 400, 65], 'white', '', ''
  39, 'sample_speed', [170, 135, 210, 175], '[1.00,0.94,0.68]', 'every 10 ms', 'v_sampled_mps'
  67, 'pi_controller', [310, 120, 470, 260], '[0.78,0.93,0.78]', '', 'a_request'
  42, 'times_mass', [570, 170, 630, 210], 'white', 'F = m * a', 'F_pi_N'
  70, 'v_squared', [310, 294, 340, 326], 'white', 'v * v', ''
  71, 'expected_drag', [440, 290, 510, 330], 'white', 'k_drag * v^2', 'F_drag_ff_N'
  72, 'expected_rolling', [430, 410, 520, 450], 'white', 'Crr*m*g', 'F_roll_ff_N'
  66, 'add_all_forces', [760, 130, 800, 490], 'white', 'PI + drag + rolling', 'F_cc_N'
  38, 'F_cc_N', [920, 303, 950, 317], 'white', '', ''
  121, 'log_a', [570, 75, 660, 105], '[0.90,0.90,0.90]', '', ''
};
label_system(mdl, Simulink.ID.getFullName([mdl ':36']), T, [43, 45], [], [], 'CONTROLLER:  F  =  m * a_request  +  the force needed anyway (air drag + rolling resistance)', 'The two lower rows are feed-forward: they give the known losses at once, so the PI part only has to correct what is left.', {});

%% Vehicle
T = {
  2, 'F_act_N', [60, 133, 90, 147], 'white', '', 'F_act_N'
  82, 'road_grade', [40, 245, 70, 275], '[1.00,0.84,0.64]', '0, then hill at 40 s', 'grade_pct'
  75, 'percent_to_ratio', [130, 240, 185, 280], 'white', 'grade / 100', ''
  77, 'slope_angle', [240, 245, 270, 275], 'white', 'atan(ratio)', 'theta'
  83, 'cos_theta', [330, 205, 360, 235], 'white', 'cos(theta)', ''
  84, 'sin_theta', [330, 285, 360, 315], 'white', 'sin(theta)', ''
  80, 'rolling_resistance', [440, 200, 520, 240], '[0.76,0.92,0.95]', 'Crr*m*g*cos(theta)', 'F_roll_N'
  81, 'hill_force', [440, 280, 520, 320], '[0.76,0.92,0.95]', 'm*g*sin(theta)', 'F_hill_N'
  14, 'v_squared', [330, 364, 360, 396], 'white', 'v * v', ''
  9, 'air_drag', [440, 360, 520, 400], '[0.76,0.92,0.95]', 'k_drag * v^2', 'F_drag_N'
  74, 'net_force', [600, 100, 640, 420], 'white', 'push - losses', 'F_net_N'
  5, 'divide_by_mass', [720, 240, 780, 280], 'white', 'a = F / m', 'a_mps2'
  6, 'speed_integrator', [860, 240, 900, 280], '[1.00,0.94,0.68]', 'v = v0 + sum of a*dt', 'v_mps'
  3, 'v_mps', [1040, 253, 1070, 267], 'white', '', ''
  12, 'mps_to_kph', [980, 320, 1030, 360], 'white', 'v * 3.6', ''
  115, 'log_v', [1100, 325, 1190, 355], '[0.90,0.90,0.90]', '', ''
};
label_system(mdl, Simulink.ID.getFullName([mdl ':1']), T, [11, 63], [], [], 'VEHICLE:  m * dv/dt  =  engine force  -  rolling resistance  -  hill force  -  air drag', 'Newton: the forces are added, divided by the mass to get acceleration, and the acceleration is added up over time to get the speed.', {});

%% Engine
T = {
  19, 'F_cmd_N', [60, 143, 90, 157], 'white', '', 'F_cmd_N'
  25, 'force_limits', [180, 130, 220, 170], '[0.76,0.92,0.95]', '-1500 to 4500 N', ''
  26, 'force_still_missing', [310, 140, 330, 160], 'white', 'request - actual', ''
  30, 'divide_by_tau', [410, 130, 460, 170], 'white', 'gap / 0.3 s', 'dF_dt'
  29, 'force_integrator', [560, 130, 600, 170], '[1.00,0.94,0.68]', 'F = F0 + sum of dF', 'F_act_N'
  20, 'F_act_N', [720, 143, 750, 157], 'white', '', ''
};
label_system(mdl, Simulink.ID.getFullName([mdl ':18']), T, [32, 33], [], [26], 'ENGINE:  tau * dF/dt  =  limited request  -  actual force      (tau = 0.3 s)', 'After a step request, 63 percent of the force is there after 0.3 s and 95 percent after 0.9 s.', {});

%% The whole system
T = {
  100, 'brake_button', [60, 165, 90, 195], '[1.00,0.84,0.64]', '', 'brake'
  101, 'cc_switch', [60, 255, 90, 285], '[1.00,0.84,0.64]', '', 'cc_on'
  99, 'pedal_press', [60, 345, 90, 375], '[1.00,0.84,0.64]', '', 'pedal_press'
  108, 'driver_holds_speed', [390, 390, 420, 420], '[1.00,0.84,0.64]', '', 'pedal_hold'
  109, 'add_pedal', [465, 350, 485, 370], 'white', 'press + hold', 'pedal'
  95, 'set_button', [60, 435, 90, 465], '[1.00,0.84,0.64]', '', 'set_raw'
  102, 'sample_set', [180, 435, 215, 465], '[1.00,0.94,0.68]', 'every 10 ms', ''
  91, 'edge_set', [310, 435, 355, 465], '[1.00,0.94,0.68]', 'one pulse per press', 'set_press'
  97, 'resume_button', [60, 525, 90, 555], '[1.00,0.84,0.64]', '', 'resume_raw'
  103, 'sample_resume', [180, 525, 215, 555], '[1.00,0.94,0.68]', 'every 10 ms', ''
  92, 'edge_resume', [310, 525, 355, 555], '[1.00,0.94,0.68]', 'one pulse per press', 'res_press'
  96, 'plus_button', [60, 705, 90, 735], '[1.00,0.84,0.64]', '', 'plus_raw'
  104, 'sample_plus', [180, 705, 215, 735], '[1.00,0.94,0.68]', 'every 10 ms', ''
  94, 'edge_plus', [310, 705, 355, 735], '[1.00,0.94,0.68]', 'one pulse per press', 'inc_press'
  98, 'minus_button', [60, 795, 90, 825], '[1.00,0.84,0.64]', '', 'minus_raw'
  105, 'sample_minus', [180, 795, 215, 825], '[1.00,0.94,0.68]', 'every 10 ms', ''
  93, 'edge_minus', [310, 795, 355, 825], '[1.00,0.94,0.68]', 'one pulse per press', 'dec_press'
  90, 'mode_logic', [570, 135, 790, 855], '[0.80,0.89,1.00]', '', 'v_set,engaged,mode'
  116, 'test_speed_jump', [880, 640, 910, 670], '[1.00,0.84,0.64]', 'jump at 40 s', 'v_jump_kph'
  117, 'add_jump', [965, 725, 985, 745], 'white', 'v_set + jump', 'v_target_kph'
  106, 'kph_to_mps', [1050, 715, 1105, 755], 'white', 'v / 3.6', 'v_target_mps'
  36, 'controller', [1205, 630, 1425, 770], '[0.78,0.93,0.78]', '', 'F_cc_N'
  110, 'pedal_to_force', [1205, 890, 1265, 930], 'white', 'Fmax * pedal', 'F_driver_N'
  107, 'add_forces', [1500, 690, 1520, 710], 'white', 'F_cc + F_driver', 'F_cmd_N'
  18, 'engine', [1600, 660, 1760, 740], '[0.76,0.92,0.95]', '', 'F_act_N'
  1, 'vehicle', [1860, 660, 2060, 740], '[0.76,0.92,0.95]', '', 'v_mps'
  112, 'mps_to_kph', [900, 985, 945, 1015], 'white', 'v * 3.6', 'v_kph'
  111, 'scope', [1860, 300, 1960, 460], '[0.90,0.90,0.90]', '', ''
  113, 'log_brake', [640, 50, 730, 80], '[0.90,0.90,0.90]', '', ''
  114, 'log_engaged', [880, 180, 970, 210], '[0.90,0.90,0.90]', '', ''
  118, 'log_mode', [880, 420, 970, 450], '[0.90,0.90,0.90]', '', ''
  119, 'log_vset', [880, 815, 970, 845], '[0.90,0.90,0.90]', '', ''
  120, 'log_F', [1500, 530, 1590, 560], '[0.90,0.90,0.90]', '', ''
};
label_system(mdl, mdl, T, [], [112], [109, 107], 'CRUISE CONTROL: read from left to right.  Driver buttons -> Mode logic -> Controller -> Engine -> Vehicle -> speed comes back', 'Units: m/s inside the controller and the vehicle. km/h only at the mode logic and the plots. Names ending in _N are newtons, _mps are m/s, _kph are km/h.', {[20, 110, 530, 880], '1  DRIVER INPUTS (test signals)', '[1, 0.97, 0.88]'; [545, 110, 820, 880], '2  MODE LOGIC: am I allowed to push?', '[0.90, 0.95, 1]'; [850, 590, 1130, 880], '3  TARGET SPEED', '[1, 0.97, 0.88]'; [1180, 590, 1450, 830], '4  CONTROLLER: how hard to push?', '[0.89, 0.97, 0.89]'; [1570, 590, 1790, 830], '5  ENGINE', '[0.88, 0.97, 0.98]'; [1830, 590, 2090, 830], '6  VEHICLE', '[0.88, 0.97, 0.98]'});

save_system(mdl, dst);   % the model is kept on disk; open it with start_here
fprintf('Saved %s\n', dst);
end

% ======================================================================
function label_system(mdl, sys, T, drop, face_left, name_above, head, foot, areas)
% 1. Remember every wire as: source block, source port, target block, target port
wires = {};
blocks = find_system(sys, 'SearchDepth', 1, 'FindAll', 'on', 'type', 'block');
blocks = blocks(blocks ~= get_param(sys, 'Handle'));
for b = blocks'
    pc = get_param(b, 'PortConnectivity');
    for p = pc'
        if ~isempty(p.SrcBlock) && all(p.SrcBlock > 0)
            wires(end+1, :) = {p.SrcBlock, p.SrcPort + 1, b, p.Type}; %#ok<AGROW>
        end
    end
end

% 2. Remove the old wires and notes, and the blocks that are not needed
for l = find_system(sys, 'SearchDepth', 1, 'FindAll', 'on', 'type', 'line')'
    if ishandle(l), delete_line(l); end
end
for a = find_system(sys, 'SearchDepth', 1, 'FindAll', 'on', 'type', 'annotation')'
    if ishandle(a), delete(a); end
end
gone = arrayfun(@(n) get_param(Simulink.ID.getFullName(sprintf('%s:%d', mdl, n)), 'Handle'), drop);
for g = gone, delete_block(g); end

% 3. New names, places, colours and notes
h = zeros(size(T, 1), 1);
for k = 1:size(T, 1)
    h(k) = get_param(Simulink.ID.getFullName(sprintf('%s:%d', mdl, T{k,1})), 'Handle');
    set_param(h(k), 'Name', sprintf('tmp_%d', k));
end
for k = 1:size(T, 1)
    set_param(h(k), 'Name', T{k,2}, 'Position', T{k,3}, 'BackgroundColor', T{k,4}, ...
        'AttributesFormatString', T{k,5}, 'ShowName', 'on', 'HideAutomaticName', 'off');
    if ismember(T{k,1}, face_left)
        set_param(h(k), 'Orientation', 'left');
    elseif ~strcmp(get_param(h(k), 'BlockType'), 'EnablePort')
        set_param(h(k), 'Orientation', 'right');
    end
    if ismember(T{k,1}, name_above), set_param(h(k), 'NamePlacement', 'alternate'); end
    if strcmp(get_param(h(k), 'BlockType'), 'SubSystem'), set_param(h(k), 'ContentPreviewEnabled', 'off'); end
    if T{k,1} == 117, set_param(h(k), 'Inputs', '++|'); end     % jump enters from the top
end

% 4. Draw the same wires again and name them
for w = 1:size(wires, 1)
    if any(gone == wires{w,1}) || any(gone == wires{w,3}), continue, end
    from = get_param(wires{w,1}, 'PortHandles');
    to   = get_param(wires{w,3}, 'PortHandles');
    if strcmp(wires{w,4}, 'enable')
        target = to.Enable;
    else
        target = to.Inport(str2double(wires{w,4}));
    end
    add_line(sys, from.Outport(wires{w,2}), target, 'autorouting', 'smart');
end
for k = 1:size(T, 1)
    names = strsplit(T{k,6}, ',');
    ports = get_param(h(k), 'PortHandles');
    for n = 1:numel(names)
        if numel(ports.Outport) < n, continue, end
        l = get_param(ports.Outport(n), 'Line');
        if l < 0, continue, end
        if strcmp(get_param(h(k), 'BlockType'), 'Inport'), names{n} = ''; end   % the port already shows it
        if ~strcmp(get_param(l, 'Name'), names{n}), set_param(l, 'Name', names{n}); end
    end
end

% 5. Coloured areas, the main equation on top and an explanation below
for k = 1:size(areas, 1)
    add_block('built-in/Area', [sys '/' areas{k,2}], 'Position', areas{k,1}, 'ForegroundColor', 'black');
    a = find_system(sys, 'SearchDepth', 1, 'FindAll', 'on', 'type', 'annotation', 'Name', areas{k,2});
    set_param(a(1), 'BackgroundColor', areas{k,3}, 'FontSize', 13, 'FontWeight', 'bold');
end
P = cell2mat(T(:,3));
t = Simulink.Annotation(sys, head);
t.Position = [40, min(P(:,2)) - 60, 60, min(P(:,2)) - 40]; t.FontSize = 16; t.FontWeight = 'bold';
t = Simulink.Annotation(sys, foot);
t.Position = [40, max(P(:,4)) + 70, 60, max(P(:,4)) + 90]; t.FontSize = 13;
end
