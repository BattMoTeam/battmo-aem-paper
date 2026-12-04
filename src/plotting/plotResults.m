function plotResults(model, states)
%% Plot the results of the electrolyser simulation
%
% The plots correspond to the comparison figures produced by :code:`CsvPlotScripts`, which plots the exported BattMo
% csv files against the COMSOL reference data. Here the same quantities are plotted directly from the simulation
% output, so that the results can be inspected without going through the csv export (and without the COMSOL curves).
%
% The states are expected to have been completed with :code:`model.addVariables`, as the quantities plotted here are
% not all primary variables.

    inm = 'IonomerMembrane';
    her = 'HydrogenEvolutionElectrode';
    oer = 'OxygenEvolutionElectrode';
    ptl = 'PorousTransportLayer';

    %%
    % For each profile plot, we give the title, the variable name, the y-label and the function that is applied to the
    % variable before plotting it.

    fields = {'H2 Pressure in Hydrogen Electrode'     , {her, ptl, 'compGasPressures', 2}, 'H2 pressure / Pa'           , @(x) x;
              'O2 Pressure in Oxygen Electrode'       , {oer, ptl, 'compGasPressures', 2}, 'O2 Pressure / Pa'           , @(x) x;
              'OH concentration in Oxygen Electrode'  , {oer, ptl, 'concentrations', 2}  , 'OH concentration / mol/m^3' , @(x) x;
              'OH concentration in Hydrogen Electrode', {her, ptl, 'concentrations', 2}  , 'OH concentration / mol/m^3' , @(x) x;
              'pH distribution in Oxygen Electrode'   , {oer, ptl, 'concentrations', 2}  , 'pH / -'                     , @(x) 14 + log10(x/(mol/litre));
              'pH distribution in Hydrogen Electrode' , {her, ptl, 'concentrations', 2}  , 'pH / -'                     , @(x) 14 + log10(x/(mol/litre));
              'Water Activity in Membrane'            , {inm, 'H2Oa'}                    , 'H2O activity'               , @(x) x;
              'Water Concentration in Membrane'       , {inm, 'H2Oc'}                    , 'H2O concentration / mol/m^3', @(x) x};

    %%
    % The profiles are taken at the same times as the ones that are exported to csv, see :code:`SaveScripts`

    time       = cellfun(@(state) state.time, states);
    timestamps = (2 : 2 : 10)'*hour;
    inds       = arrayfun(@(timestamp) findIndex(time, timestamp), timestamps);

    setupDefaultPlotOptions();

    for ifield = 1 : size(fields, 1)
        plotField(model, states, inds, fields(ifield, :));
    end

    plotVoltage(states);

    plotElectrolyserVolumeFractions()

end

function setupDefaultPlotOptions()

    set(0, 'defaultlinelinewidth', 3)
    set(0, 'defaultaxesfontsize', 15)

end

function ind = findIndex(time, giventime)

    ind = find(time - giventime >= 0, 1);

    if isempty(ind)
        ind = numel(time);
    end

end

function names = getSubmodelName(varname)

    % The variable name is the last entry of the variable path, preceded by an index in the case of a component
    % variable (such as :code:`concentrations`). The remaining entries give the submodel.

    names = varname(1 : end - 1);

    if isnumeric(varname{end})
        names = names(1 : end - 1);
    end

end

function plotField(model, states, inds, field)

    [plottitle, varname, ylabeltext, func] = deal(field{:});

    submodel = model.getSubmodel(getSubmodelName(varname));
    x        = submodel.grid.cells.centroids;

    h = figure();
    set(h, 'position', [10, 10, 800, 450]);
    hold on

    cmap = parula(numel(inds));

    for iind = 1 : numel(inds)

        % The method :code:`getProp` is used to recover the value from the state structure
        val = func(model.getProp(states{inds(iind)}, varname));
        plot(x/(milli*meter), val, 'color', cmap(iind, :));

    end

    colormap(cmap)
    hColorbar = colorbar;
    caxis([0 3]);
    hTitle = get(hColorbar, 'Title');
    set(hTitle, 'string', 'J (A/cm^2)');

    title(plottitle);
    xlabel('x  /  mm');
    ylabel(ylabeltext);

end

function plotVoltage(states)

    oer = 'OxygenEvolutionElectrode';
    ptl = 'PorousTransportLayer';

    time = cellfun(@(state) state.time/hour, states);
    E    = cellfun(@(state) state.(oer).(ptl).E, states);

    h = figure();
    set(h, 'position', [10, 10, 800, 450]);

    plot(time, E);

    title('Voltage');
    xlabel('time  / hour');
    ylabel('Voltage / V');

end
