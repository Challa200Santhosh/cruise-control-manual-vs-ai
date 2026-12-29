function root = setup_paths()
% Adds the folders of this project to the MATLAB path for this session.
root = fileparts(mfilename('fullpath'));
addpath(root);
for f = {'manual', 'learn/model', 'compare', 'labs', 'ai/data', 'ai/models', 'ai/scenarios', 'ai/design'}
    addpath(fullfile(root, f{1}));
end
end
