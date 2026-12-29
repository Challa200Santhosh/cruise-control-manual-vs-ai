function build_all()
%BUILD_ALL  Rebuild all three models from scratch (reproducible MBD build).
root = fileparts(fileparts(mfilename('fullpath')));
evalin('base', 'cc_params');
build_plant(root);
build_controller(root);
build_system(root);
% compile check (catches unconnected ports, algebraic loops, type errors)
evalin('base', 'T_END = 1; SCN = [0 zeros(1,10)];');
set_param('cc_system', 'SimulationCommand', 'update');
fprintf('All models built and compiled OK.\n');
end
