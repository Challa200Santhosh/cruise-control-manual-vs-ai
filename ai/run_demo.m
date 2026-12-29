warning('off','Simulink:Engine:WarnArtAlgLoopMdlPortDF');  % physical direct feedthrough brake/grade -> acceleration
%RUN_DEMO  One-click: build models -> design check -> MIL tests -> open models.
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root,'data'), fullfile(root,'build'), fullfile(root,'design'), ...
        fullfile(root,'scenarios'), fullfile(root,'tests'), fullfile(root,'models'));
cd(root);
if ~exist(fullfile(root,'results','figures'),'dir'), mkdir(fullfile(root,'results','figures')); end
cc_params;
build_all;              % creates models/plant_vehicle.slx, cc_controller.slx, cc_system.slx
tune_pi(true);          % linearise plant, margins, Bode plot
run_all_tests;          % TC-01..TC-08 -> results/test_report.md + figures
open_system('cc_system');
open_system('cc_controller/CC_ModeLogic');
if ispc, winopen(fullfile(root,'results','figures')); end
