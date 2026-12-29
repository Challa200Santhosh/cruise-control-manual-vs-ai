function [set_rise, res_rise, delta] = fcn_SetSpeed_Mgr(set_btn, res_btn, acc_btn, dec_btn, C)
%FCN_SETSPEED_MGR  Code of the SetSpeed_Mgr MATLAB Function block (REQ-02, REQ-03).
%   set_rise / res_rise : rising edges of SET / RESUME
%   delta [km/h]        : +1/-1 on release of a short press (< C.long_t),
%                         +5/-5 every C.long_t while a button is held (auto-repeat)
persistent p_set p_res p_acc p_dec h_acc h_dec n_acc n_dec
if isempty(p_set)
    p_set = false; p_res = false; p_acc = false; p_dec = false;
    h_acc = 0; h_dec = 0; n_acc = 0; n_dec = 0;
end
s = set_btn > 0.5; r = res_btn > 0.5; a = acc_btn > 0.5; d = dec_btn > 0.5;
set_rise = double(s && ~p_set);
res_rise = double(r && ~p_res);
[da, h_acc, n_acc] = press_logic(a, p_acc, h_acc, n_acc, C);
[dd, h_dec, n_dec] = press_logic(d, p_dec, h_dec, n_dec, C);
delta = da - dd;
p_set = s; p_res = r; p_acc = a; p_dec = d;
end

function [dlt, h, n] = press_logic(now, prev, h, n, C)
dlt = 0;
if now
    h = h + C.Ts;
    if h >= C.long_t*(n + 1) - 1e-9
        dlt = C.step_long;
        n = n + 1;
    end
else
    if prev && n == 0
        dlt = C.step_short;
    end
    h = 0; n = 0;
end
end
