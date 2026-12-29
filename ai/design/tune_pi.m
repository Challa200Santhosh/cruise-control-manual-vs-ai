function M = tune_pi(makePlot)
%TUNE_PI  Linearise the Simulink plant at 50/80/120 km/h and check loop margins (REQ-11).
%   Uses Simulink Control Design (linearize) on plant_vehicle, closes the road-load
%   feed-forward (F = m*a + k_lin*v), adds ZOH + 1-sample delay, and computes margins
%   of L(s) = C_PI(s) * G_av(s) with the gains in cc_params.m.
if nargin < 1, makePlot = true; end
root = fileparts(fileparts(mfilename('fullpath')));
evalin('base','cc_params'); P = evalin('base','P'); C = evalin('base','C');
load_system('plant_vehicle');
s = tf('s');
Cpi = C.Kp + C.Ki/s;
speeds = [50 80 120];
M = struct('v_kph',{},'PM',{},'GM',{},'wc',{});
if makePlot, f = figure('Visible','off','Color','w'); end
for k = 1:numel(speeds)
    Pk = P; Pk.v0_mps = speeds(k)/3.6; Pk.F0 = Pk.k_drag*Pk.v0_mps^2 + Pk.Crr*Pk.m*Pk.g;
    assignin('base','P',Pk);
    io(1) = linio('plant_vehicle/F_cmd_N', 1, 'input');
    io(2) = linio('plant_vehicle/Longitudinal_Dyn', 1, 'output');
    G_Fv  = linearize('plant_vehicle', io);          % F_cmd -> v  [m/s per N]
    k_lin = 2*Pk.k_drag*Pk.v0_mps;                    % d(road load FF)/dv
    G_av  = minreal(Pk.m*G_Fv/(1 - k_lin*G_Fv));      % a_cmd -> v with feed-forward
    Lp    = Cpi*G_av; Lp.InputDelay = 1.5*C.Ts;       % ZOH + compute delay
    [Gm, Pm, ~, Wcp] = margin(Lp);
    M(k) = struct('v_kph',speeds(k),'PM',Pm,'GM',20*log10(Gm),'wc',Wcp);
    fprintf('v = %3d km/h : PM = %5.1f deg, GM = %5.1f dB, wc = %.2f rad/s\n', speeds(k), Pm, 20*log10(Gm), Wcp);
    if makePlot, bode(Lp, {1e-2 1e2}); hold on; end
end
assignin('base','P',P);
if makePlot
    grid on; legend(compose('%d km/h',speeds)); title('Open-loop L(j\omega) at 50/80/120 km/h (REQ-11)');
    exportgraphics(f, fullfile(root,'results','figures','bode_margins.png'), 'Resolution',150); close(f);
end
end
