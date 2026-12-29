% REQ-05: RESUME goes back to the last set speed.
manual_params
out = sim(mdl);
mode_before = value_at(out.log_mode, 24.9)    % 1 = StandBy, after the brake
mode_after  = value_at(out.log_mode, 25.1)    % 2 = Engaged, RESUME at 25 s
v_old = value_at(out.log_vset, 19.9)          % set speed before the brake
v_new = value_at(out.log_vset, 25.1)          % set speed after RESUME

t = out.log_v.Time;
v = out.log_v.Data;
low    = value_at(out.log_v, 25) < v_old - 2;                       % speed really dropped
window = t > 25 & t < 28;
back   = any(abs(v(window) - v_old) <= 0.5);                        % car got back

if mode_before == 1 && mode_after == 2 && v_new == v_old && low && back
    disp('REQ-05 PASS')
else
    disp('REQ-05 FAIL')
end
