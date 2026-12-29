% Runs all nine tests, prints a summary and saves it in a results file
if exist('use_model', 'var') && strcmp(use_model, 'cruise_control_learn')
    results_file = 'test_results_learning_copy.md';
else
    results_file = 'test_results.md';
end
all_tests   = {'test_REQ01','test_REQ02','test_REQ03','test_REQ04', ...
               'test_REQ05','test_REQ06','test_REQ07','test_REQ08','test_REQ09'};
all_results = cell(1, numel(all_tests));
all_text    = '';

for test_no = 1:numel(all_tests)
    try
        test_text = evalc(all_tests{test_no});      % run it, keep what it prints
        if ~isempty(strfind(test_text, 'FAIL')) || isempty(strfind(test_text, 'PASS'))
            all_results{test_no} = 'FAIL';
        else
            all_results{test_no} = 'PASS';
        end
    catch err
        test_text = err.message;
        all_results{test_no} = 'ERROR';
    end
    all_text = [all_text sprintf('\n## %s: %s\n\n```\n%s\n```\n', ...
                all_tests{test_no}, all_results{test_no}, strtrim(test_text))];
    fprintf('%s  %s\n', all_tests{test_no}, all_results{test_no});
end

n_pass = sum(strcmp(all_results, 'PASS'));
fprintf('\n%d of %d passed\n', n_pass, numel(all_tests));

fid = fopen(results_file, 'w');
fprintf(fid, '# Test results: %s\n\n%s, MATLAB %s\n\n%d of %d passed. REQ-03 covers the short press only.\n', ...
        mdl, datestr(now), version, n_pass, numel(all_tests));
fprintf(fid, '%s', all_text);
fclose(fid);
