# AEM electrolyser paper — reproduction code

Code to reproduce the simulation results and figures of:

> **Open Source Implementation of Continuum Models for Hydrogen Production from
> Anion-Exchange Membrane Water Electrolysis**
>
> Pål Emil Kartensen, Phil Jacques Alphonse, Xavier Raynaud, Simon Clark,
> Michael R. Gerhardt, Luis Cesar Rausseo, Svein Sunde
>
> SINTEF Industry, Batteries and Hydrogen Technologies; Department of
> Materials Science and Engineering, NTNU; SINTEF Digital, Applied
> Computational Sciences

The paper presents a transient continuum modeling framework for
anion-exchange-membrane (AEM) electrolyzers, applied to study cell
polarization performance and the evolution of the internal cell state over
time. The model simulates liquid and gas transport within the porous
electrode layers, ion transport within the liquid electrolyte, and the
coupled transport of hydroxide and water within the membrane, capturing
features such as water production at the anode and the parallel conduction
pathways of the solid ionomer and liquid electrolyte in the catalyst layer.
The hydrogen and oxygen evolution kinetics are described with microkinetic
models derived from elementary reaction steps rather than empirical exchange
current densities.

The model is implemented on two platforms, BattMo and COMSOL, enabling
cross-validation between an open-source and a commercial multi-physics code.
This repository reproduces the BattMo side and its comparison against the
COMSOL reference data. BattMo is included here as a git submodule pinned to
the commit used to produce the paper's results, so results stay reproducible
regardless of later changes to BattMo.

## Requirements

Standard [MATLAB](https://www.mathworks.com/products/matlab.html), without any extra packages

## Getting the code


The code for the paper is directly available [here](https://github.com/BattMoTeam/battmo-aem-paper/releases/latest) as a
**zip file**.

**Download** `aem-paper-repro.zip`, which already includes [BattMo](https://github.com/BattMoTeam/BattMo) and all of its dependencies (MRST, agmg,
UPR). Download it and unzip it in the directory of your choice. All the necessary code  will be
available from there. You can just proceed 

If you prefer [git](https://git-scm.com/), cloning the repository works too (`git clone --recursive https://github.com/BattMoTeam/battmo-aem-paper.git`).

## Reproducing the paper figures 

From MATLAB, with the directory where you unzip your files as the current folder:

```matlab
reproduce
```

This sets up the BattMo path, runs the electrolyser simulation (a
polarization-curve ramp from 0 to 3 A/cm^2 over 10 hours), and regenerates:

- the polarization curve and pH-distribution figure (plotted directly by the
  simulation script),
- the paper figures (OH concentration, pH, gas
  pressure, water activity/concentration, voltage) in `output/figs_comparison/`,
- the volume-fraction figures for the model components.

## Layout

- `BattMo/` — git submodule, the simulation framework.
- `src/` — the paper-specific simulation, parameter-export, and plotting code
  (`runSimulation.m`, `exportParameters.m`, `plotting/`).
- `reproduce.m` — top-level driver; run this.
- `output/` — generated simulation output and figures (gitignored).
