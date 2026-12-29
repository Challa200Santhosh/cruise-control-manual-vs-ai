% REQ-09: the driver's pedal suspends cruise, keeps the set speed, and
%         cruise comes back when the pedal is released (10 to 15 s).
manual_params
out = sim(mdl);
v_old    = value_at(out.log_vset, 9.9)
mode_mid = value_at(out.log_mode, 12)       % 3 = OverRide
F_mid    = value_at(out.log_F, 12)          % cruise force must be 0
v_mid    = value_at(out.log_vset, 12)
mode_end = value_at(out.log_mode, 15.1)     % 2 = Engaged again
v_end    = value_at(out.log_vset, 15.1)

if v_old > 0 && mode_mid == 3 && F_mid == 0 && v_mid == v_old ...
        && mode_end == 2 && v_end == v_old
    disp('REQ-09 PASS')
else
    disp('REQ-09 FAIL')
end
