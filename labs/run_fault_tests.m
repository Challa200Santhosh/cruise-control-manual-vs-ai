% Puts nine faults, one at a time, into the labelled model and checks that
% the right test notices. The model file on disk is never changed.
root = setup_paths();
cd(fullfile(root, 'manual'));
use_model = 'cruise_control_learn';
L = use_model;

% name, block, setting, wrong value, test that must fail
faults = {
  'Brake missing in the mode logic',  'CHART',                                    '',           '',        'test_REQ04'
  'Edge block of the + button gone',  [L '/edge_plus'],                           'Commented',  'through', 'test_REQ03'
  'No memory (Ki = 0)',               [L '/controller/pi_controller/Ki_gain'],     'Gain',       '0',       'test_REQ08'
  'No anti-windup (Kb = 0)',          [L '/controller/pi_controller/Kb_gain'],     'Gain',       '0',       'test_REQ06'
  'Comfort limit 3 instead of 2',     [L '/controller/pi_controller/comfort_limit'], 'UpperLimit', '3', 'test_REQ07'
  'Hill divided by 1000, not 100',    [L '/vehicle/percent_to_ratio'],             'Gain',       '1/1000',  'test_REQ08'
  'Engine delay 0.8 s, not 0.3 s',    [L '/engine/divide_by_tau'],                 'Gain',       '1/0.8',   'test_REQ06'
  'Mode logic gets m/s, not km/h',    [L '/mps_to_kph'],                          'Gain',       '1',       'test_REQ02'
  'cos replaced by acos',             [L '/vehicle/cos_theta'],                    'Operator',   'acos',    'test_REQ08'
};

fault_rows = {};
for fault_no = 1:size(faults, 1)
    fault = faults(fault_no, :);
    if bdIsLoaded(L), close_system(L, 0); end
    load_system(L);
    if strcmp(fault{2}, 'CHART')
        rt = sfroot;
        arrows = rt.find('-isa', 'Stateflow.Transition');
        for a = arrows'
            if strcmp(a.Path, [L '/mode_logic']) && startsWith(a.LabelString, '[brake ||') ...
                    && ~isempty(a.Source) && strcmp(a.Source.Name, 'Engaged')
                a.LabelString = strrep(a.LabelString, 'brake || ', '');
            end
        end
    else
        set_param(fault{2}, fault{3}, fault{4});
    end
    test_text = evalc(fault{5});
    noticed = contains(test_text, 'FAIL');
    lines = strtrim(splitlines(regexprep(test_text, '<[^>]*>', ''))); lines = lines(~cellfun(@isempty, lines));
    fault_rows(end+1, :) = {fault{1}, fault{5}, noticed, strjoin(lines(1:end-1)', ' ')}; %#ok<SAGROW>
    fprintf('%-34s %s  %s\n', fault{1}, fault{5}, ternary(noticed, 'noticed', 'NOT NOTICED'));
end
close_system(L, 0);

fid = fopen(fullfile(root, 'labs', 'fault_results.md'), 'w');
fprintf(fid, '# Faults put in on purpose\n\n%s, MATLAB %s. Made by `run_fault_tests`.\n\n| Fault | Test | Noticed | Measured |\n|---|---|---|---|\n', char(datetime('now')), version);
for k = 1:size(fault_rows, 1)
    fprintf(fid, '| %s | %s | %s | %s |\n', fault_rows{k,1}, strrep(fault_rows{k,2}, 'test_', ''), ternary(fault_rows{k,3}, 'yes', '**no**'), fault_rows{k,4});
end
fclose(fid);
cd(root); clear use_model

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
