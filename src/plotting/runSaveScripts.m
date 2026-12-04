function runSaveScripts(outputdir)

    sc = SaveScripts(states, simsetup);
    sc.savedir = outputdir;
    sc.saveAll();
    
end
