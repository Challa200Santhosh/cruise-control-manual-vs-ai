function R = run_all_tests()
%RUN_ALL_TESTS  MIL verification of TC-01..TC-08 (SPEC §4) on cc_system.
%   Writes results/test_report.md and results/figures/*.png.
root = fileparts(fileparts(mfilename('fullpath')));
fig  = fullfile(root,'results','figures');
if ~exist(fig,'dir'), mkdir(fig); end
STB = 1; ENG = 2; OVR = 3;
R = struct('tc',{},'req',{},'pass',{},'meas',{},'lim',{});
add = @(R,tc,req,ok,meas,lim) [R struct('tc',tc,'req',req,'pass',logical(ok),'meas',meas,'lim',lim)];

% ---- TC-01 ----
L = cc_run('TC-01'); i = L.t >= 25; dev = max(abs(L.v(i)-60));
R = add(R,'TC-01','REQ-01/02', L.vset(end)==60 && dev<=0.5 && L.mode(end)==ENG, ...
    sprintf('v_set=%.0f km/h, max dev after 25 s=%.2f km/h', L.vset(end), dev), 'v_set=60, +-0.5 km/h');
plot_tc(L, fig, 'tc01_engage');
% ---- TC-02 ----
for nm = {'TC-02a','TC-02b'}
    L = cc_run(nm{1});
    R = add(R,nm{1},'REQ-01', ~any(L.mode==ENG), sprintf('max mode=%d (1=STANDBY)', max(L.mode)), 'never ENGAGED');
end
% ---- TC-03 ----
L = cc_run('TC-03'); v20 = L.vset(find(L.t>=20,1)); vend = L.vset(end);
R = add(R,'TC-03','REQ-03', v20==83 && vend==78, sprintf('after 3 short ACCEL: %.0f; after long DECEL: %.0f', v20, vend), '83 then 78');
plot_tc(L, fig, 'tc03_buttons');
L = cc_run('TC-03b');
R = add(R,'TC-03b','REQ-03', max(L.vset)==130, sprintf('v_set max=%.0f', max(L.vset)), 'clamped at 130');
% ---- TC-04/05 ----
L = cc_run('TC-04/05'); kb = find(L.t>=20,1); ks = find(L.mode==STB & L.t>=20,1);
lat = (L.t(ks)-L.t(kb))*1000; fz = all(L.Fcc(ks:min(ks+100,end))==0);
R = add(R,'TC-04','REQ-04', lat<=50 && fz, sprintf('latency=%.0f ms, F_cc=0: %d', lat, fz), '<=50 ms, F_cc=0');
R = add(R,'TC-05','REQ-05', L.mode(end)==ENG && abs(L.v(end)-80)<=0.5, ...
    sprintf('mode=%d, v_end=%.2f km/h', L.mode(end), L.v(end)), 'ENGAGED, back to 80');
plot_tc(L, fig, 'tc04_05_brake_resume');
% ---- TC-06 ----
L = cc_run('TC-06'); k85 = find(L.vset>=85,1); k90 = find(L.vset>=90,1);
os = (max(L.v(k90:end))-90)/10*100;
o  = find(abs(L.v(k90:end)-90)>0.5, 1, 'last'); ts = 0; if ~isempty(o), ts = L.t(k90+o-1)-L.t(k85); end
sse = abs(L.v(end)-90); am = max(abs(L.a_cmd));
R = add(R,'TC-06','REQ-06', os<=5 && ts<=10 && sse<=0.5, ...
    sprintf('overshoot=%.1f %%, settling=%.1f s, ss error=%.2f km/h', os, ts, sse), '<=5 %, <=10 s, <=0.5 km/h');
R = add(R,'TC-06','REQ-07', am<=2, sprintf('max |a_cmd|=%.2f m/s^2', am), '<=2.0 m/s^2');
plot_tc(L, fig, 'tc06_step');
% ---- TC-07 ----
L = cc_run('TC-07'); i = L.t>=20; dev = 80-min(L.v(i));
o = find(abs(L.v-80)>0.5, 1, 'last'); tr = 0; if ~isempty(o), tr = L.t(o)-20; end
am = max(abs(L.a_cmd));
R = add(R,'TC-07','REQ-08', dev<=3 && tr<=15, sprintf('max deviation=%.2f km/h, recovery %.1f s', dev, tr), '<=3 km/h, <=15 s');
R = add(R,'TC-07','REQ-07', am<=2, sprintf('max |a_cmd|=%.2f m/s^2', am), '<=2.0 m/s^2');
plot_tc(L, fig, 'tc07_grade');
% ---- TC-08 ----
L = cc_run('TC-08'); w = L.t>15.2 & L.t<20;
ok = all(L.mode(w)==OVR) && all(L.vset(L.t>15)==80) && L.mode(end)==ENG && abs(L.v(end)-80)<=0.5;
R = add(R,'TC-08','REQ-09', ok, sprintf('OVERRIDE during pedal, v_set kept, v_end=%.2f', L.v(end)), 'OVERRIDE, keep v_set, resume');
plot_tc(L, fig, 'tc08_override');
% ---- REQ-11 (from design script) ----
M = tune_pi(false);
for k = 1:numel(M)
    R = add(R,sprintf('Lin@%d',M(k).v_kph),'REQ-11', M(k).PM>=50 && M(k).GM>=6, ...
        sprintf('PM=%.1f deg, GM=%.1f dB', M(k).PM, M(k).GM), 'PM>=50 deg, GM>=6 dB');
end

% ---- report ----
fid = fopen(fullfile(root,'results','test_report.md'),'w');
fprintf(fid,'# Cruise Control - MIL test report (Simulink)\n\nGenerated %s\n\n', char(datetime('now')));
fprintf(fid,'| Test | Requirement | Result | Measured | Limit |\n|---|---|---|---|---|\n');
for k = 1:numel(R)
    s = 'FAIL'; if R(k).pass, s = 'PASS'; end
    fprintf(fid,'| %s | %s | %s | %s | %s |\n', R(k).tc, R(k).req, s, R(k).meas, R(k).lim);
    fprintf('%-4s %-8s %-10s %s\n', s, R(k).tc, R(k).req, R(k).meas);
end
fprintf(fid,'\n**%d/%d checks passed.**\n', sum([R.pass]), numel(R));
fclose(fid);
fprintf('\n%d/%d checks passed. Report: results/test_report.md\n', sum([R.pass]), numel(R));
end

% =====================================================================
function plot_tc(L, fig, fname)
f = figure('Visible','off','Color','w','Position',[100 100 800 820]);
tl = tiledlayout(f,4,1,'TileSpacing','compact');
vs = L.vset; vs(vs<=0) = NaN;
nexttile([1 1]); plot(L.t,L.v,'LineWidth',2); hold on; stairs(L.t,vs,'LineWidth',1.5);
ylabel('Speed (km/h)'); legend('Vehicle speed','Set speed','Location','southeast'); grid on;
title(sprintf('%s  %s', L.name, L.desc));
nexttile; plot(L.t,L.Fact,'LineWidth',2); hold on; plot(L.t,L.Fcc); plot(L.t,L.Fdrv);
ylabel('Force (N)'); legend('Actuator','CC command','Driver pedal','Location','best'); grid on;
nexttile; plot(L.t,L.a_cmd,'LineWidth',2); yline([2 -2],'--k'); ylim([-2.5 2.5]);
ylabel('a_{cmd} (m/s^2)'); grid on;
nexttile; stairs(L.t,L.mode,'LineWidth',2); yticks(0:3); yticklabels({'OFF','STANDBY','ENGAGED','OVERRIDE'});
ylim([-0.3 3.3]); xlabel('Time (s)'); grid on;
exportgraphics(f, fullfile(fig,[fname '.png']), 'Resolution',150);
close(f);
end
