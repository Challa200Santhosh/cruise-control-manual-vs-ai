% REQ-01: engage only if CC is on, SET is pressed, speed is 30-130 km/h
%         and the brake is not pressed.
manual_params
pass = true;

% SET is pressed at 2 s in every case
names  = {'80 km/h, all conditions OK', '25 km/h, too slow', ...
          '135 km/h, too fast', 'brake pressed', 'cruise switched off'};
speeds = [80 25 135 80 80];
should_engage = [true false false false false];

for k = 1:5
    v0 = speeds(k)/3.6;
    F0 = k_drag*v0^2 + Crr*m*g;             % driver holds this speed
    in = Simulink.SimulationInput(mdl);     % changes this run only, not the model
    if k == 4
        in = in.setBlockParameter(brake_block, 'PhaseDelay', '1.9');
    elseif k == 5
        in = in.setBlockParameter(switch_block, 'After', '0');
    end
    out = sim(in);
    engaged = any(out.log_mode.Data == 2);  % 2 = Engaged, at any time
    fprintf('  %-28s engaged = %d\n', names{k}, engaged);
    pass = pass && (engaged == should_engage(k));
end

if pass
    disp('REQ-01 PASS')
else
    disp('REQ-01 FAIL')
end
