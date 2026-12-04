%% Alkaline Membrane Electrolyser With Micro-Kinetics
%
% This script is essentially the same as |runElectrolyser| except that we use the kinetic model

%% Setup input
% Setup the physical properties for the electrolyser using json input file :battmofile:`alkalineElectrolyser.json<Electrolyser/Parameters/alkalineElectrolyser.json>`

jsonstruct_material = parseBattmoJson('Electrolyser/Parameters/alkalineElectrolyser.json');
jsonstruct_geometry = parseBattmoJson('Electrolyser/Parameters/electrolysergeometry1d.json');
jsonstruct_geometry.Geometry.case = '1D-linear';

jsonstruct = mergeStructs({jsonstruct_material, ...
                           jsonstruct_geometry});


%%
% We define shortcuts for the different submodels.
inm = 'IonomerMembrane';
her = 'HydrogenEvolutionElectrode';
oer = 'OxygenEvolutionElectrode';
ptl = 'PorousTransportLayer';
exr = 'ExchangeReaction';
ctl = 'CatalystLayer';

jsonstruct = removeStructFields(jsonstruct, ...
                                {oer, ctl, 'referenceExchangeCurrentDensity'}, ...
                                {her, ctl, 'referenceExchangeCurrentDensity'}, ...
                                {oer, ctl, 'numberOfElectronsTransferred'}, ...
                                {her, ctl, 'numberOfElectronsTransferred'}, ...
                                {oer, ctl, 'chargeTransferCoefficient'}, ...
                                {her, ctl, 'chargeTransferCoefficient'});

%%
% We add the kinetic functions to the json structure. The kinetic functions are defined in a separate json file
% :battmofile:`kineticfunctions.json<Electrolyser/Parameters/kineticfunctions.json>`

jsonstruct_her_kinetics = parseBattmoJson('Electrolyser/Parameters/platiniumkineticfunctions.json');
jsonstruct.(her).(ctl).genericRateFunctions = jsonstruct_her_kinetics;

jsonstruct_oer_kinetics = parseBattmoJson('Electrolyser/Parameters/iridiumkineticfunctions.json');
jsonstruct.(oer).(ctl).genericRateFunctions = jsonstruct_oer_kinetics;

simsetup = setupElectrolyserSimulation(jsonstruct);

model = simsetup.model;

%%
% We use the function :battmo:`rampupControl` to increase the current linearly in time

total = 10*hour;

n   = 10;
dt  = total/n;
dts = rampupTimesteps(total, dt, 15);

controlI = -3*ampere/(centi*meter)^2; % if negative, O2 and H2 are produced
tup      = total;
srcfunc  = @(time) rampupControl(time, tup, controlI, 'rampupcase', 'linear');
control  = struct('src', srcfunc);

step = struct('val', dts, 'control', ones(numel(dts), 1));
schedule = struct('control', control, 'step', step);

simsetup.schedule = schedule;

simsetup.model.verbose = true;

%% Run the simulation

states = simsetup.run();

fprintf('Final potential value %g:\n', states{end}.(oer).(ptl).E)

%% Complete the results
%
% The results contain only the primary variables of the system (the unknwons that descrive the state of the system). We
% use the method :code:`addVariables` to add all the intermediate quantities that are computed to solve the equations
% but not stored automatically in the result.

model = simsetup.model;

for istate = 1 : numel(states)
    states{istate} = model.addVariables(states{istate});
end

%%
% We save the result. The model carries the processed jsonstruct, so the saved file is a complete record of the
% parameters that produced it. The output location is taken from the PAPER_DIR environment variable, set up by
% reproduce.m, rather than hard-coded, so that this script carries no path specific to one checkout.

paperdir = getenv('PAPER_DIR');

outputdir = fullfile(paperdir, 'states');
if ~exist(outputdir, 'dir')
    mkdir(outputdir);
end
filename = fullfile(outputdir, ['output_' datestr(now, 'yyyymmdd_HHMMSS') '.mat']);
save(filename, 'states', 'simsetup');

%%
% We regenerate the parameter tables of the paper from the model that just ran. The inlet pressure and electrolyte
% concentration are passed explicitly because they are hard-coded in Electrolyser.setupBcAndInitialState rather than
% held as model parameters.

% The catalyst-layer ionomer endpoints are geometry, consumed by the grid rather than held as model parameters, so
% they are passed through from the json that configured this run.

inmwf = jsonstruct.(inm);

extraparams = struct('OperatingConditions', struct('inletPressure'     , 1*atm            , ...
                                                   'inletConcentration', 1000*mol/meter^3), ...
                     'Geometry'           , struct('ionomerFractionAtPtlBoundary'     , inmwf.externalBoundaryWidthFractions.oxygenCatalystSide, ...
                                                   'ionomerFractionAtMembraneBoundary', inmwf.internalBoundaryWidthFractions.oxygenCatalystSide));

exportParameters(simsetup, paperdir, 'extraParams', extraparams);

%% Visualize the results
%
% We plot the voltage and the profiles of the main quantities of the simulation. The plots correspond to the
% comparison figures of the paper, see :code:`CsvPlotScripts`.

plotResults(model, states);

%{
Copyright 2021-2024 SINTEF Industry, Sustainable Energy Technology
and SINTEF Digital, Mathematics & Cybernetics.

This file is part of The Battery Modeling Toolbox BattMo

BattMo is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

BattMo is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with BattMo.  If not, see <http://www.gnu.org/licenses/>.
%}
