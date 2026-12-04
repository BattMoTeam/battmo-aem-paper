%% Set up the BattMo path
%
% BattMo (and its own MRST/agmg/upr dependencies) is vendored as a git
% submodule, pinned to the commit used for the paper's results.

repoRoot = fullfile(fileparts(mfilename('fullpath')));

run(fullfile(repoRoot, 'BattMo', 'startupBattMo.m'));

%%
% The paper-specific simulation, export, and plotting code lives in this repo
% (src/), not in BattMo.

addpath(genpath(fullfile(repoRoot, 'src')));

