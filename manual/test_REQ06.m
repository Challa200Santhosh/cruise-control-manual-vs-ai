% REQ-06: 80 -> 90 km/h. Overshoot <= 5% of the 10 km/h step = 0.5 km/h,
%         settled within 10 s, final error <= 0.5 km/h.
manual_params
jump = 10;                              % ask for 90 at 40 s
out = sim(mdl);
t = out.log_v.Time;
v = out.log_v.Data;

after     = t >= 40;                    % samples after the jump
overshoot = max(v(after)) - 90          % how far above 90

outside   = after & abs(v - 90) > 0.5;             % not settled yet
t_settle  = t(find(outside, 1, 'last')) - 40       % settling time

final_error = abs(v(end) - 90)          % error at the end

if overshoot <= 0.5 && t_settle <= 10 && final_error <= 0.5
    disp('REQ-06 PASS')
else
    disp('REQ-06 FAIL')
end
