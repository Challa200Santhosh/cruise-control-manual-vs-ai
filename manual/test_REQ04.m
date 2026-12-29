% REQ-04: the brake disengages cruise within 50 ms and the cruise force is 0.
manual_params
out = sim(mdl);
b = out.log_brake;
e = out.log_engaged;
F = out.log_F;                                              % force command

t_brake = b.Time(find(b.Data > 0, 1));                      % brake pressed
was_on  = e.Data(find(e.Time < t_brake, 1, 'last')) == 1;   % cruise was on before
t_off   = e.Time(find(e.Time >= t_brake & e.Data == 0, 1)); % cruise went off
delay_ms = (t_off - t_brake) * 1000

after = F.Time >= t_brake + 0.05 & F.Time <= 24.9;          % until RESUME at 25 s
F_after = max(abs(F.Data(after)))                           % must be 0 N

if was_on && ~isempty(t_off) && delay_ms <= 50 && F_after == 0
    disp('REQ-04 PASS')
else
    disp('REQ-04 FAIL')
end
