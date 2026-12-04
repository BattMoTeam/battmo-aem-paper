%% Reproduce the AEM electrolyser figures of the paper
%
% This script runs the BattMo simulation of the alkaline-membrane electrolyser,
% exports the comparison data, and regenerates the polarization-curve, species
% profile, and volume-fraction figures shown in the paper. See README.md for
% what each figure corresponds to.
%
% Run with the repo root as the current folder, e.g.:
%
%   >> reproduce

repoRoot = fileparts(mfilename('fullpath'));

%% Set up the BattMo path
%
% BattMo (and its own MRST/agmg/upr dependencies) is vendored as a git
% submodule, pinned to the commit used for the paper's results.

run(fullfile(repoRoot, 'BattMo', 'startupBattMo.m'));

%%
% The paper-specific simulation, export, and plotting code lives in this repo
% (src/), not in BattMo.

addpath(genpath(fullfile(repoRoot, 'src')));

%% Run the simulation
%
% Produces the polarization curve and the plots of the internal state variable in the paper
%

run(fullfile(repoRoot, 'src', 'runSimulation.m'));

%% Export to CSVs 

outputdir = fullfile(repoRoot, 'output');
if ~exist(outputdir, 'dir')
    mkdir(outputdir);
end

run(fullfile(repoRoot, 'src', 'plotting', 'runSaveScripts.m'));

%% Plot the volume fractions of the model components

run(fullfile(repoRoot, 'src', 'plotting', 'plotElectrolyserVolumeFractions.m'));

fprintf('\nDone. Figures written to %s\n', fullfile(outputdir, 'figs_comparison'));
