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
% submodule, pinned to the commit that produced the paper's results.

run(fullfile(repoRoot, 'BattMo', 'startupBattMo.m'));

%%
% The override directory is added last so that its no-op
% setPaperEnvironmentVariables.m shadows BattMo's own copy, which hardcodes a
% path specific to one developer's checkout. The environment variables below
% are what the simulation and plotting scripts actually use.

addpath(fullfile(repoRoot, 'overrides'));

%% Point the paper scripts at this repo
%
% PAPER_DIR is where the generated parameter tables and comparison figures
% land; PAPER_BATTMO_RESULTS_DIR is where the BattMo CSV exports land;
% PAPER_COMSOL_RESULTS_DIR is the COMSOL reference data shipped with this
% repo.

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
% states to BattMo/Electrolyser/Paper/output, and writes the parameter tables
% to PAPER_DIR.

run(fullfile(repoRoot, 'BattMo', 'Electrolyser', 'Paper', 'runSimulation.m'));

%% Export the comparison CSVs and regenerate the comparison figures
%
% Loads the most recently saved simulation output, writes the BattMo CSVs to
% PAPER_BATTMO_RESULTS_DIR, and plots each field against the COMSOL reference
% data, saving the figures to PAPER_DIR/figs_comparison.

run(fullfile(repoRoot, 'BattMo', 'Electrolyser', 'Paper', 'plotting', 'runSaveScripts.m'));

%% Plot the volume fractions of the model components

run(fullfile(repoRoot, 'BattMo', 'Electrolyser', 'Paper', 'plotting', 'plotElectrolyserVolumeFractions.m'));

fprintf('\nDone. Figures written to %s\n', fullfile(outputdir, 'figs_comparison'));
