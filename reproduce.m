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

%% Point the paper scripts at this repo
%
% PAPER_DIR is where the simulation states, generated parameter tables, and
% comparison figures land; PAPER_BATTMO_RESULTS_DIR is where the BattMo CSV
% exports land; PAPER_COMSOL_RESULTS_DIR is the COMSOL reference data shipped
% with this repo.

outputdir = fullfile(repoRoot, 'output');
if ~exist(outputdir, 'dir')
    mkdir(outputdir);
end

setenv('PAPER_DIR', outputdir);
setenv('PAPER_BATTMO_RESULTS_DIR', fullfile(outputdir, 'BattMo_results'));
setenv('PAPER_COMSOL_RESULTS_DIR', fullfile(repoRoot, 'data', 'comsol_reference'));

if ~exist(getenv('PAPER_BATTMO_RESULTS_DIR'), 'dir')
    mkdir(getenv('PAPER_BATTMO_RESULTS_DIR'));
end

%% Run the simulation
%
% Produces the polarization curve and pH-distribution figures, saves the
% states to PAPER_DIR/states, and writes the parameter tables to PAPER_DIR.

run(fullfile(repoRoot, 'src', 'runSimulation.m'));

%% Export the comparison CSVs and regenerate the comparison figures
%
% Loads the most recently saved simulation output, writes the BattMo CSVs to
% PAPER_BATTMO_RESULTS_DIR, and plots each field against the COMSOL reference
% data, saving the figures to PAPER_DIR/figs_comparison.

run(fullfile(repoRoot, 'src', 'plotting', 'runSaveScripts.m'));

%% Plot the volume fractions of the model components

run(fullfile(repoRoot, 'src', 'plotting', 'plotElectrolyserVolumeFractions.m'));

fprintf('\nDone. Figures written to %s\n', fullfile(outputdir, 'figs_comparison'));
