function runPerformanceEvaluations(dataDir, restart, nPat, nDigit, clearUnusedVariables)
    % simulates the performance of the SMPC protocol with different numbers
    % of patients (as specified in the array nPat) and different lenghts of
    % each hash (as specified in the array nDigit) and stores results to
    % disk, plots 2 figures and prints 2 tables to the workspace
    %
    % Input Variables (Booleans and Integers represented as double in Matlab):
    %   * dataDir [String].................Path to directory where data should be stored / loaded in order to support continuation of computation from previous runs (if restart = 0)
    %   * restart [Boolean]................0 - continue from previous run, starting from what was stored in dataDir, or 1-restart from the beginning
    %   * nPat [Array of Integers].........Array of values to be tested. Each entry in the array corresponds to the number of pre-existing patients to which a new patient should be compared
    %   * nDigit [Array of Integers].......Array of values to be tested. Each entry in the array corresponds to the number of digits of the hashes generated per patient
    %   * clearUnusedVariables [Boolean]...if 1, variables are deleted when not needed anymore to minimize memory requirements
    %
    % Copyright © 2026 AIT Austrian Institute of Technology GmbH 
    % This software and associated documentation files (the "Software") are
    % proprietary. The methodology has been patented (patent application 
    % A50457/2024, PCT/AT2025/060214). The Software may be used to test or 
    % evaluate the methodology. Any other commercial or non-commercial use 
    % of the Software, unauthorized copying, modification, distribution via 
    % any medium, is strictly prohibited without explicit written permission 
    % from the copyright holder.
    % All rights reserved. No license is granted.

    if nargin<1
        dataDir = pwd;
    end
    if nargin<2
        restart = 0;
    end
    if nargin<3
        nPat = [1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6];
    end
    if nargin<4
        nDigit = [64, 128, 256, 512, 1024];
    end
    if nargin<5
        clearUnusedVariables = 1;
    end
    
    %% initialize data from scratch or load intermediate results from disk
    if restart
        nErrors = zeros(length(nPat),length(nDigit));
        timeComputation = zeros(length(nPat),length(nDigit));
        timeTransmission = zeros(length(nPat),length(nDigit));
        timeTotal = zeros(length(nPat),length(nDigit));
        dataVolume = zeros(length(nPat),length(nDigit));
        fromI = 1;
        fromJ = 1;
    else 
        temp = load([dataDir,'\nErrors.mat']);          nErrors = temp.nErrors;
        temp = load([dataDir,'\dataVolume.mat']);       dataVolume = temp.dataVolume;
        temp = load([dataDir,'\timeComputation.mat']);  timeComputation = temp.timeComputation;
        temp = load([dataDir,'\timeTotal.mat']);        timeTotal = temp.timeTotal;
        temp = load([dataDir,'\timeTransmission.mat']); timeTransmission = temp.timeTransmission;
        temp = load([dataDir,'\i.mat']);                i = temp.i; 
        temp = load([dataDir,'\j.mat']);                j = temp.j;
        clear temp;
        if j>=length(nDigit)
            fromI = i+1; 
            fromJ = 1;
        else
            fromI = i;
            fromJ = j+1;
        end
    end
    
    %% Make sure that Matlab receives enough resources
    % run the first test once outside the loop before starting
    runSmpcPprlTest(1,64,1);
    
    %% Run the SMPC Protocol for different settings
    for i=fromI:length(nPat)
        if i ~= fromI
            fromJ = 1;% starting with the second run, j must restart at 1 even when not restarting but continuing with intermediate results taken from disk
        end
        for j=fromJ:length(nDigit)
            disp(['===== nPat = ',int2str(nPat(i)),' - nDigit = ',int2str(nDigit(j))])
            [nErrors(i,j), timeComputation(i,j), timeTransmission(i,j), timeTotal(i,j), dataVolume(i,j)] = runSmpcPprlTest(nPat(i),nDigit(j),clearUnusedVariables);
            saveResults(dataDir,timeTotal,dataVolume,nErrors,timeTransmission,timeComputation,i,j);
        end
        fromJ = 1;
    end
    
    %% Post processing
    plotFigures(dataDir, timeTotal, dataVolume, nPat, nDigit);
    printTables(timeComputation, timeTransmission, timeTotal, dataVolume, nPat, nDigit);
end

%% Save results to disk
function saveResults(dataDir, timeTotal,dataVolume,nErrors,timeTransmission,timeComputation,i,j)
    save([dataDir, '\timeTotal.mat'],'timeTotal');
    save([dataDir, '\dataVolume.mat'],'dataVolume');
    save([dataDir, '\nErrors.mat'],'nErrors');
    save([dataDir, '\timeTransmission.mat'],'timeTransmission');
    save([dataDir, '\timeComputation.mat'],'timeComputation');
    save([dataDir, '\i.mat'],'i');
    save([dataDir, '\j.mat'],'j');
end

%% Plot figures
function plotFigures(dataDir, timeTotal, dataVolume, nPat, nDigit)
    markers='+oxv^<>|_.';
    
    % computation time
    figure;
    ah = plot (nPat,timeTotal);
    lines = findobj(ah,'Type','line');
    for i=1:length(lines)
        set(lines(i),'Marker',markers(i),'Color',0.8^i*[1,1,1]);
    end
    xscale('log');
    xlabel('Number of patients');
    yscale('log');
    ylabel('Runtime [s]');
    legendH = legend(num2str(nDigit'),'Position',[0.7,0.22,0.1,0.1]);
    title (legendH, 'Hash length [bit]');
    print([dataDir,'\timeTotal.png'], '-dpng', '-r600');
    
    % transferred data volume
    figure
    ah = plot (nPat,dataVolume/1000);
    lines = findobj(ah,'Type','line');
    for i=1:length(lines)
        set(lines(i),'Marker',markers(i),'Color',0.8^i*[1,1,1]);
    end
    xscale('log');
    xlabel('Number of patients');
    yscale('log');
    ylabel('Transfered data volume [MB]');
    legendH = legend(num2str(nDigit'),'Position',[0.7,0.22,0.1,0.1]);
    title (legendH, 'Hash length [bit]');
    print([dataDir,'\dataVolume.png'], '-dpng', '-r600');
end

%% Print tables with numeric outcomes to workspace
function printTables(timeComputation, timeTransmission, timeTotal, dataVolume, nPat, nDigit)
    % computation time
    disp('Computation time + transmission time = total time [s]');
    disp('hash lenght');
    for j=1:length(nPat)
        disp([char(8),char(9),int2str(nPat(j))]);
    end
    for i=1:length(nDigit)
        disp([int2str(nDigit(i)), char(9)]);
        for j=1:length(nPat)
            disp([char(8), num2str(timeComputation(j,i),'%.2f'),'+',num2str(timeTransmission(j,i),'%.2f'),'=',num2str(timeTotal(j,i),'%.2f'),char(9)]);
        end
    end
    disp('Data Volume [MB]');
    % data volume
    disp('hash lenght');
    for j=1:length(nPat)
        disp([char(8),char(9),int2str(nPat(j))]);
    end
    for i=1:length(nDigit)
        disp([int2str(nDigit(i)), char(9)]);
        for j=1:length(nPat)
            disp([char(8), num2str(dataVolume(j,i)/1000,'%.2f'),char(9)]);
        end
    end
end