function [nErrors, timeComputation, timeTransmission, timeTotal, dataVolume] = runSmpcPprlTest(nPatients, nDigits, clearUnusedVariables)
    % tests the registration of one new patient, starting from a situation
    % with nPatients pre-existing patients. Each hash has the length nDigits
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
    if nargin < 1
        nPatients = 1000;
    end
    if nargin < 2 
        nDigits = 64;                           % nDigits is a power of 2 
    end
    if nargin < 3
        clearUnusedVariables = 1;
    end
    performanceData = struct(...
        'totalDelay',0,...                      simulated total transmission time
        'totalVolume',0,...                     simulated total transmission svolume
        'latencyClient',200/1000,...            200ms simulated latency from Client to Servers
        'bitsPerSecondClient',1000000,...       1 MBit/s simulated bitrate between Client and Servers
        'latencyServers',1/1000,...             1ms simulated latency between Servers
        'bitsPerSecondServers',1000000000,...   1 GBit/s simulated bitrate between Servers
        'bitsOverheadPerTransmission',2000 ...  2 kByte transmission overhead per request
    );
    
    %% create Data for test
    % generate pre-existing data
    H = round(rand(nPatients, nDigits));        %...original Hashes for patients
    R = round(rand(nPatients, nDigits));        %...create random bit-strings R for comparison
    S = xor(H,R);                               %...create secret bit-strings S from H xor R
    
    % generate new data, which should be compared to the pre-existing data
    Hnew = H(1,:);                              %...get new patient to compare to already registered patients; here we take one of the already registered patients to test, if it can actually identify comparison correctly
    Rnew = round(rand(1,nDigits));              %...create new random bit-string for new patient
    if clearUnusedVariables, clear H; end
    
    % Create Servers for Test
    myEupid1 = eupid1;                          %...create EUPID1 Server
    myEupid1 = setClearUnusedVariables(myEupid1,clearUnusedVariables);
    myEupid2 = eupid2;                          %...create EUPID2 Server
    myEupid2 = setClearUnusedVariables(myEupid2,clearUnusedVariables);
    myClient = eupidClient;                     %...create a EUPID Client
    
    myEupid1 = setPlainTable(myEupid1,generateCircuitTable(nDigits));
    
    myEupid1 = setSecretsList(myEupid1,S);      %...Server1 already holds S-part of pre-registered patients
    myEupid2 = setRandomsList(myEupid2,R);      %...Server2 already holds R-part of pre-registered patients
    if clearUnusedVariables, clear R; clear S; end
    
    myClient = setHash(myClient,Hnew);
    myClient = setRandomData(myClient,Rnew);
    myClient = computeSecret(myClient);
    if clearUnusedVariables, clear Hnew; clear Rnew; end
    
    tic
    
    %% Step 1: Client sends random string to EUPID 2 and secret = hash XOR random to EUPID 1
    myEupid2 = setnewRandom(myEupid2,myClient.randomData);                     %...Client sends random string to EUPID 2
    performanceData = simulateTransmission(performanceData,'C',myClient.randomData);
    myEupid1 = setnewSecret(myEupid1,myClient.secret);                         %...Client sends secret to EUPID 1
    performanceData = simulateTransmission(performanceData,'C',myClient.secret);
    if clearUnusedVariables, clear myCient; end
    
    %% Step 2: EUPID 1 and EUPID 2 apply the Yao-Protocol to derive - for each single pre-existing patient - if hash_new = hash_pat_i
    % Step 2a - EUPID 1 garbles the circuit
    myEupid1 = labelSecrets(myEupid1);                                         %...create circuit table and generate labels for comparing new patient with mth patient in list
    myEupid1 = makeOutputTable(myEupid1);                                      %...encrypt and shuffle the labeled table
    
    % Step 2b - EUPID 1 sends garbled table and garbled input data for secret_new and secret_pat_i to EUPID 2
    myEupid2 = setLabels(myEupid2,myEupid1.OutputTable, myEupid1.InputLabels); 
    performanceData = simulateTransmission(performanceData,'S',myEupid1.OutputTable, myEupid1.InputLabels);
    if clearUnusedVariables, myEupid1.InputLabels = []; myEupid1.OutputTable = []; end
    
    % Oblivious transfer according to https://en.wikipedia.org/wiki/Oblivious_transfer
    % Step 2c - EUPID 1 creates a key-pair (N, e) / (N,d) and 2 random values X0 and x1 (this is done once for each single bit and for each patient)
    myEupid1 = OTa1(myEupid1);
    
    % Step 2d - EUPID 1 sends public key (N, e), x0 and x1 to EUPID 2 - in fact, it sends one such dataset for each bit for each patient
    myEupid2 = setDataForOTb1(myEupid2,myEupid1.N,myEupid1.e,myEupid1.x0,myEupid1.x1);
    performanceData = simulateTransmission(performanceData,'S',myEupid1.x0,myEupid1.x1);
    if clearUnusedVariables, myEupid1.e = []; end
    
    % Step 2e - EUPID 2 generates value v (in fact, one v per bit per patient)
    myEupid2 = OTb1(myEupid2);
    
    % Step 2f - EUPID 2 sends v to EUPID 1
    myEupid1 = setDataForOTa2(myEupid1,myEupid2.v);
    performanceData = simulateTransmission(performanceData,'S',myEupid2.v);
    if clearUnusedVariables, myEupid2.v = []; end
    
    % Step 2g - EUPID 1 encrypts x0, x1 with the received values v and caluclated n0 and n1 (called m0' and m1' on WikiPedia)
    myEupid1 = OTa2(myEupid1);     
    
    % Step 2h - EUPID 1 sends n0 and n1 to EUPID 2
    myEupid2=setDataForOTb2(myEupid2,myEupid1.n0,myEupid1.n1);              % Server2 receives two values n0, n1, one of which he knows is his desired label 
    performanceData = simulateTransmission(performanceData,'S',myEupid1.n0,myEupid1.n1);
    if clearUnusedVariables, myEupid1.n0 = []; myEupid1.n1 = []; end
    
    % Step 2i - EUPID 2 decrypts n0, n1
    myEupid2=OTb2(myEupid2);
    
    % Step 2j - EUPID 2 decrypts the labels until he receives the label for equality
    myEupid2=decryptTable(myEupid2);                                       
    
    % Step 2k - EUPID 2 sends the encrypted equivalence label to EUPID 1 and EUPID 1 checks if the patients match or not
    myEupid1=receiveFinalOutput(myEupid1,myEupid2.Equivalence);        % Server1 receives label for equality from Server2 and compares with own labels
    performanceData = simulateTransmission(performanceData,'S',myEupid2.Equivalence);
    if clearUnusedVariables, clear myEupid2; end
    
    timeComputation=toc;
    timeTransmission = performanceData.totalDelay;
    
    %% get outcome
    ref = zeros(size(myEupid1.FinalOutput));
    ref(1) = 1;  % if all is correct, the outcome should be [1,0,0,0,0...]
    
    nErrors = sum(abs(myEupid1.FinalOutput-ref));
    timeTotal= timeComputation + timeTransmission;
    dataVolume = performanceData.totalVolume/8/1000;
    
    disp(['n Errors = ', int2str(nErrors)]);
    disp(['computation time = ',num2str(timeComputation),' seconds']);
    disp(['transmission time = ',num2str(timeTransmission), ' seconds']);
    disp(['total time = ',num2str(timeTotal), ' seconds']);
    disp(['total data volume = ',num2str(dataVolume), ' kbyte']);
end

%% simple function to count bits transferred and estimate time for data transmission between Client, EUPID 1 and EUPID 2
function performanceData = simulateTransmission(performanceData, clientOrServers, varargin)
    nBits = performanceData.bitsOverheadPerTransmission;
    for i=1:length(varargin)
        curVar=varargin{i};
        curVarProps = whos('curVar');
        nBits = nBits + curVarProps.bytes*8;
    end
    if clientOrServers == 'C'
        delay = performanceData.latencyClient + nBits/performanceData.bitsPerSecondClient;
    else
        delay = performanceData.latencyServers + nBits/performanceData.bitsPerSecondServers;
    end
    disp(['dataSize = ',num2str(nBits/8/1000),' kbytes - wait ',num2str(delay),' s']);
    performanceData.totalDelay = performanceData.totalDelay + delay;
    performanceData.totalVolume = performanceData.totalVolume + nBits;
end