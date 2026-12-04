function runSaveScripts(outputdir, states, simsetup)

    sc = SaveScripts(states, simsetup);
    sc.savedir = outputdir;
    sc.saveAll();
    
end
