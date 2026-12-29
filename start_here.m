% START HERE: opens the labelled model and runs it once.
% Click any block and read the note under it. Double-click the coloured
% blocks to go inside. Lessons: learn/lessons/01_what_is_cruise_control.md
root = setup_paths();
use_model = 'cruise_control_learn';
manual_params
open_system(mdl)
sim(mdl);
open_system([mdl '/scope'])
clear use_model
