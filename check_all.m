% Stops with an error if a result is not what it should be. Used by GitHub.
root = setup_paths();
for f = {'manual/test_results.md', 'manual/test_results_learning_copy.md'}
    assert(contains(fileread(fullfile(root, f{1})), '9 of 9 passed'), '%s: not all tests passed', f{1})
end
noticed = numel(regexp(fileread(fullfile(root, 'labs', 'fault_results.md')), '\| yes \|'));
assert(noticed == 8, '%d of 9 faults noticed, expected 8', noticed)      % the acos fault is lab 7
disp('Everything is as expected.')
