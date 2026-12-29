% Drives the hand-built and the AI-built cruise control through the same
% scenarios and measures both in the same way.
%
% To compare only the controllers, both cars must be the same:
%  - same mass, drag, engine and driver
%  - the brake cancels cruise but does not slow the car in either model
%    (the AI model has a real brake, so its brake force is set to 0 here)
root = setup_paths();
warning('off', 'Simulink:Engine:WarnArtAlgLoopMdlPortDF');
clear use_model
none = 99;                          % an event that never happens

drives = struct( ...
  'name', {'full_drive', 'resume_80_to_90', 'hill_5_percent', 'slow_engine'}, ...
  'v0',     {80, 90, 80, 90}, ...
  'plus',   { 5, none, none, none}, ...
  'pedal',  {10, none, none, none}, ...
  'brake',  {20, 5, none, 5}, ...
  'resume', {25, 15, none, 15}, ...
  'minus',  {28, none, none, none}, ...
  'hill',   { 0, 0, 5, 0}, ...
  'tau',    {0.3, 0.3, 0.3, 0.8});

rows = {};
for d = drives
    M = run_manual(d);
    A = run_ai(d);
    R = {measure(d, M), measure(d, A)};
    rows(end+1, :) = {d.name, R{1}, R{2}}; %#ok<SAGROW>
    fprintf('\n%s\n', d.name); disp(struct2table([R{1}; R{2}], 'RowNames', {'manual', 'ai'}))
    t = (0:0.05:60)';
    T = table(t, at(M.t, M.v, t), at(A.t, A.v, t), at(M.t, M.vset, t), at(A.t, A.vset, t), ...
        at(M.t, M.mode, t), at(A.t, A.mode, t), at(M.t, M.F, t), at(A.t, A.F, t), ...
        'VariableNames', {'t','v_manual','v_ai','vset_manual','vset_ai','mode_manual','mode_ai','F_manual','F_ai'});
    writetable(T, fullfile(root, 'compare', 'data', [d.name '.csv']));
end
save_table(fullfile(root, 'compare', 'comparison_results.md'), rows);

% ----------------------------------------------------------------------
function L = run_manual(d)
evalin('base', 'manual_params');
P = evalin('base', 'struct(''mdl'',mdl,''k'',k_drag,''r'',Crr*m*g)');
in = Simulink.SimulationInput(P.mdl);
in = in.setVariable('v0', d.v0/3.6);
in = in.setVariable('F0', P.k*(d.v0/3.6)^2 + P.r);
in = in.setVariable('hill', d.hill);
in = in.setVariable('tau', d.tau);
delay = @(in, block, t) in.setBlockParameter([P.mdl '/' block], 'PhaseDelay', num2str(t));
nl = newline;
in = delay(in, ['Pulse' nl 'Generator1'], d.plus);
in = delay(in, ['Pulse' nl 'Generator2'], d.resume);
in = delay(in, ['Pulse' nl 'Generator3'], d.minus);
in = delay(in, ['Pulse' nl 'Generator4'], d.pedal);
in = delay(in, ['Pulse' nl 'Generator5'], d.brake);
out = sim(in);
t = out.log_v.Time;
L = struct('t', t, 'v', out.log_v.Data, 'F', at(out.log_F.Time, out.log_F.Data, t), ...
    'vset', at(out.log_vset.Time, out.log_vset.Data, t), 'mode', at(out.log_mode.Time, out.log_mode.Data, t), ...
    'a_req', out.log_a.Data);
end

function L = run_ai(d)
evalin('base', 'cc_params');
P = evalin('base', 'P');
P.v0_mps = d.v0/3.6;
P.F0 = P.k_drag*P.v0_mps^2 + P.Crr*P.m*P.g;
P.Fbrake = 0;                                   % same car as the hand-built model
t = (0:0.01:60)';
on = @(a, len) t >= a - 1e-9 & t < a + len - 1e-9;
U = [t, t >= 1, on(2,.2), on(d.resume,.2), on(d.plus,.2), on(d.minus,.2), on(d.brake,.5), ...
     0.3*on(d.pedal,5), d.hill*(t >= 40), t < 2, d.v0*ones(size(t))];
assignin('base', 'P', P); assignin('base', 'SCN', double(U)); assignin('base', 'T_END', 60);
load_system('cc_system'); load_system('plant_vehicle');
lag = 'plant_vehicle/Powertrain_Actuator/inv_tau';
if d.tau ~= P.tau, set_param(lag, 'Gain', sprintf('1/%g', d.tau)); end     % engine only, controller not told
out = sim('cc_system', 'StopTime', '60');
if d.tau ~= P.tau, set_param(lag, 'Gain', '1/P.tau'); set_param('plant_vehicle', 'Dirty', 'off'); end
x = out.LOG.signals.values;
L = struct('t', out.LOG.time, 'v', x(:,1), 'F', x(:,5), 'vset', x(:,2), 'mode', round(x(:,4)), 'a_req', x(:,8));
end

function y = at(t, y, tq)
% Value at time tq: the last sample at or before it
[t, k] = unique(t(:), 'last'); y = double(y(:)); y = y(k);
y = interp1(t, y, tq + 1e-7, 'previous', 'extrap');
end

function r = measure(d, L)
t = (0:0.01:60)'; v = at(L.t, L.v, t);
acc  = gradient(v/3.6, 0.01);
jerk = gradient(movmean(acc, 11), 0.01);
r = struct('overshoot_kph', NaN, 'settle_s', NaN, 'dip_kph', NaN, 'recover_s', NaN);
k = t > 2.2;
if d.v0 == 90                                   % resume from about 80 to 90
    k = t >= d.resume;
    r.overshoot_kph = max(v(k)) - 90;
    r.settle_s = last_outside(t, v, k, 90) - d.resume;
elseif d.hill > 0
    k = t >= 40;
    r.dip_kph = 80 - min(v(k));
    r.recover_s = last_outside(t, v, k, 80) - 40;
end
r.max_a_request = max(abs(L.a_req));
r.max_a_car = max(abs(acc(k)));
r.max_jerk = max(abs(jerk(k)));
r.final_speed = v(end);
end

function s = last_outside(t, v, k, target)
j = find(k & abs(v - target) > 0.5, 1, 'last');
if isempty(j), s = 0; else, s = t(j); end
end

function save_table(file, rows)
fid = fopen(file, 'w');
fprintf(fid, '# Measured: hand-built against AI-built\n\n%s, MATLAB %s. Made by `run_comparison`.\n\n', char(datetime('now')), version);
fprintf(fid, '| Drive | Measured | Manual | AI |\n|---|---|---|---|\n');
for k = 1:size(rows, 1)
    for f = fieldnames(rows{k,2})'
        a = rows{k,2}.(f{1}); b = rows{k,3}.(f{1});
        if ~isnan(a), fprintf(fid, '| %s | %s | %.2f | %.2f |\n', rows{k,1}, f{1}, a, b); end
    end
end
fclose(fid);
end
