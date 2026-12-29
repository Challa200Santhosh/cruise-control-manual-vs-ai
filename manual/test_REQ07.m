% REQ-07: the acceleration cruise asks for stays within -2 to +2 m/s^2.
manual_params
jump = 10;                              % needs hard acceleration
out = sim(mdl);
a_up = max(out.log_a.Data)              % highest request
a_down = min(out.log_a.Data)            % lowest request (after the pedal at 15 s)

manual_params
hill = 5;
out = sim(mdl);
a_hill = max(abs(out.log_a.Data(out.log_a.Time >= 40)))

worked_hard = a_up > 1.5 && a_down < -1.5;     % was the limit really tested?
tol = 1e-9;                                    % rounding only

if worked_hard && a_up <= 2+tol && a_down >= -2-tol && a_hill <= 2+tol
    disp('REQ-07 PASS')
else
    disp('REQ-07 FAIL')
end
