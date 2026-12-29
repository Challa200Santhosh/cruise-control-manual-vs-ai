function [F_cc_N, a_cmd_mps2, v_ref_kph] = fcn_Speed_Ctrl(mode, v_set_kph, v_mps, C, P)
%FCN_SPEED_CTRL  Code of the Speed_Ctrl MATLAB Function block (REQ-06/07/08/10).
%   2-DOF speed controller:
%     v_ref  : set speed rate-limited to C.ramp            (smooth target)
%     a_ff   : d(v_ref)/dt                                 (accel feed-forward)
%     v_rm   : v_ref through actuator-lag reference model  (no integrator charging during ramps)
%     a_cmd  = sat(a_ff + Kp*(v_rm - v) + I, +-2 m/s^2)    (REQ-07)
%     I     += Ki*Ts*e + Kb*Ts*(a_cmd - a_unsat)           (back-calculation anti-windup)
%     F_cc   = sat(m*a_cmd + road-load feed-forward, Fmin..Fmax)
%   Outside ENGAGED: zero force, states reset to measured speed (bumpless re-engage, REQ-04).
persistent vref vrm I
if isempty(vref)
    vref = v_mps; vrm = v_mps; I = 0;
end
F_ff = P.k_drag*v_mps^2 + P.Crr*P.m*P.g;
if mode == CCMode.ENGAGED
    tgt  = v_set_kph/3.6;
    dv   = min(max(tgt - vref, -C.ramp*C.Ts), C.ramp*C.Ts);
    vref = vref + dv;
    a_ff = dv/C.Ts;
    vrm  = vrm + C.Ts/P.tau*(vref - vrm);
    e    = vrm - v_mps;
    a_uns      = a_ff + C.Kp*e + I;
    a_cmd_mps2 = min(max(a_uns, C.a_min), C.a_max);
    I          = I + C.Ki*C.Ts*e + C.Kb*C.Ts*(a_cmd_mps2 - a_uns);
    F_cc_N     = min(max(P.m*a_cmd_mps2 + F_ff, P.Fmin), P.Fmax);
else
    vref = v_mps; vrm = v_mps; I = 0;
    a_cmd_mps2 = 0; F_cc_N = 0;
end
v_ref_kph = vref*3.6;
end
