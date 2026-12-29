function pedal_drv = fcn_Driver_Model(drv_en, drv_tgt_kph, v_mps, C, P)
%FCN_DRIVER_MODEL  Test-harness driver: holds/accelerates to a target speed with the pedal.
%   pedal = trim (road load / Fmax) + K*(target - v), clipped to [0 1]; active only when drv_en.
pedal_drv = 0;
if drv_en > 0.5
    trim = (P.k_drag*v_mps^2 + P.Crr*P.m*P.g)/P.Fmax;
    pedal_drv = min(max(trim + C.drv_K*(drv_tgt_kph/3.6 - v_mps), 0), 1);
end
end
