% Runs every test in this repo and the comparison.
root = setup_paths();
clear use_model

disp('--- 1. Hand-built model, nine tests')
cd(fullfile(root, 'manual')); run_all_tests

disp('--- 2. Labelled learning copy, the same nine tests')
use_model = 'cruise_control_learn'; run_all_tests
clear use_model

disp('--- 3. Both models, the same drives')
cd(fullfile(root, 'compare')); run_comparison
cd(root)
