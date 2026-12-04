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

setupEnvironment();

%% Run the simulation
%
% Produces the polarization curve and the plots of the internal state variable in the paper

runSimulation()

%% Export to CSVs 
%

outputdir = fullfile(repoRoot, 'output');
if ~exist(outputdir, 'dir')
    mkdir(outputdir);
end

% The variables `states` and `simsetup` haven been generated in `runSimulation` above.
runSaveScripts(outputdir, states, simsetup)

