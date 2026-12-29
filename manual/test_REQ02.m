% REQ-02: SET stores the current speed, rounded to 1 km/h.
manual_params
v0 = 67.4/3.6;                      % not 80, so a fixed 80 cannot pass
F0 = k_drag*v0^2 + Crr*m*g;
out = sim(mdl);

v_before = value_at(out.log_vset, 1.9)     % before SET: 0
v_stored = value_at(out.log_vset, 3)       % after SET: 67

if v_before == 0 && v_stored == 67
    disp('REQ-02 PASS')
else
    disp('REQ-02 FAIL')
end
