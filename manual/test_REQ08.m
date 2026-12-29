% REQ-08: 5% hill at 80 km/h. Speed drops <= 3 km/h and is back within
%         0.5 km/h in <= 15 s.
manual_params
hill = 5;                               % 5% hill, after manual_params
out = sim(mdl);
t = out.log_v.Time;
v = out.log_v.Data;

on_hill = t >= 40;                      % samples after the hill starts
v_low   = min(v(on_hill));              % lowest speed on the hill
dip     = 80 - v_low                    % how far below 80

outside = on_hill & abs(v - 80) > 0.5;          % not recovered yet
t_rec   = t(find(outside, 1, 'last')) - 40      % recovery time

hill_seen = dip > 0.5;                  % did the hill really happen?

if hill_seen && dip <= 3 && t_rec <= 15
    disp('REQ-08 PASS')
else
    disp('REQ-08 FAIL')
end
