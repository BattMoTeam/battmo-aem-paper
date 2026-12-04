
%% Set up the BattMo path
%
% BattMo (and its own MRST/agmg/upr dependencies) is vendored as a git
% submodule, pinned to the commit used for the paper's results.

run(fullfile(repoRoot, 'BattMo', 'startupBattMo.m'));

%%
% The paper-specific simulation, export, and plotting code lives in this repo
% (src/), not in BattMo.

addpath(genpath(fullfile(repoRoot, 'src')));


setenv('PAPER_DIR', outputdir);
setenv('PAPER_BATTMO_RESULTS_DIR', fullfile(outputdir, 'BattMo_results'));
setenv('PAPER_COMSOL_RESULTS_DIR', fullfile(repoRoot, 'data', 'comsol_reference'));

if ~exist(getenv('PAPER_BATTMO_RESULTS_DIR'), 'dir')
    mkdir(getenv('PAPER_BATTMO_RESULTS_DIR'));
end
