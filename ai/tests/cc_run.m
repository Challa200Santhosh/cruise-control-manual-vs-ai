function L = cc_run(name)
warning('off','Simulink:Engine:WarnArtAlgLoopMdlPortDF');  % physical direct feedthrough brake/grade -> acceleration
%CC_RUN  Simulate cc_system for one test case and return a log struct.
[SCN, T, v0_kph, desc] = cc_scenario(name);
evalin('base', 'cc_params');
P = evalin('base', 'P');
P.v0_mps = v0_kph/3.6;
P.F0     = P.k_drag*P.v0_mps^2 + P.Crr*P.m*P.g;     % trimmed start
assignin('base', 'P', P);
assignin('base', 'SCN', SCN);
assignin('base', 'T_END', T);
out = sim('cc_system', 'StopTime', num2str(T));
d = out.LOG.signals.values;
L = struct('name',name, 'desc',desc, 't',out.LOG.time, ...
    'v',d(:,1), 'vset',d(:,2), 'vref',d(:,3), 'mode',round(d(:,4)), 'Fcc',d(:,5), ...
    'Fact',d(:,6), 'Fdrv',d(:,7), 'a_cmd',d(:,8), 'pedal',d(:,9), 'grade',d(:,10), ...
    'brake',d(:,11), 'a_veh',d(:,12));
end
