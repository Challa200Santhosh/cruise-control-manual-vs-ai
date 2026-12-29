% REQ-03: + and - change the set speed by 1 km/h, limited to 30-130.
% NOT covered: long press = 5 km/h (not built), and the 30 km/h limit.
manual_params
out = sim(mdl);
s = out.log_vset;
plus_step  = value_at(s, 9)  - value_at(s, 4.9)     % + pressed at 5 s
minus_step = value_at(s, 30) - value_at(s, 27.9)    % - pressed at 28 s

% Upper limit: SET stores 130, then + is pressed
v0 = 129.9/3.6;
F0 = k_drag*v0^2 + Crr*m*g;
out = sim(mdl);
v_130 = value_at(out.log_vset, 4.9)
v_top = value_at(out.log_vset, 6)

if plus_step == 1 && minus_step == -1 && v_130 == 130 && v_top == 130
    disp('REQ-03 PASS (short press only)')
else
    disp('REQ-03 FAIL')
end
