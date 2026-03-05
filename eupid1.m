classdef eupid1
    %first EUPID Server, which possesses the S parts of the hashes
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

    properties 
        clearUnusedVariables %...set to 1 to minimize memory usage, set to 0 for debugging if needed
        nPatients   %...number of patients previously registered
        nDigits     %...number of digits per hash/secret
        SecretsList %...Secret S bit-strings of already registered patients
        newSecret   %...Secret S bit-string of new patient
        plainTable  %...Matrix in which the table of each GATE is saved as three consecutive columns and inputs and outputs are 0 or 1 
        LabeledTable %...Matrix in which the table of each GATE is saved as three consecutive columns and the inputs are encoded with labels
        OutputTable %...the encrypted and shuffled table, curEupid1 sends to eupid2; eupid2 uses this table to decrypt the table and receive the Final Output
        InputLabels %...Labels of the Input of curEupid1; curEupid1 sends this to eupid2, so eupid2 can decrypt the table
        FinalOutput %...binary vector, showing which patients on the list are the new patient and which aren't
        x0          %...random value x0 representing label for 0
        x1          %...random value x1 representing label for 1
        N           %...public RSA-key modulus part
        e           %...public RSA-key exponent part
        d           %...private RSA-key exponent
        n0          %...encrypted value of m0 (label for input 0)
        n1          %...encrypted value of m1 (label for input 1)
        v           %...received from eupid 2
    end

    methods
        %% set flag - set to 1 to minimize memory usage, set to 0 for debugging if needed
        function curEupid1 = setClearUnusedVariables(curEupid1, clearUnusedVariables)
            curEupid1.clearUnusedVariables = clearUnusedVariables;
        end
        
        %% compute the plain logical table (filled with 0s and 1s) of the whole circuit of XOR, XNOR and AND gates
        function curEupid1 = setPlainTable(curEupid1, curPlainTable)
            curEupid1.plainTable = curPlainTable;
        end

        %% set pre-existing secrets (for testing)
        function curEupid1 = setSecretsList(curEupid1,A)
            curEupid1.SecretsList = A;
            curEupid1.nPatients = height(A);
            curEupid1.nDigits = width(A);
        end

        %% Server1 receives Secret of newly registered patients from EupidClient (e.g. from a hospital) 
        function curEupid1 = setnewSecret(curEupid1,curNewSecret)
            curEupid1.newSecret = curNewSecret;
        end

        %% create labels for comparison between new patient and ith registered table
        function curEupid1 = labelSecrets(curEupid1) 
            for iPat=1:curEupid1.nPatients
                [curEupid1.LabeledTable{iPat},curEupid1.InputLabels{iPat}]=...
                    garbleSecret(curEupid1.SecretsList(iPat,:),curEupid1.newSecret,curEupid1.plainTable);
            end
            if curEupid1.clearUnusedVariables, curEupid1.newSecret = []; curEupid1.plainTable = []; curEupid1.SecretsList = []; end
        end

        %% create encrypted table for comparison
        function curEupid1 = makeOutputTable(curEupid1)
            for iPat=1:curEupid1.nPatients
                curEupid1.OutputTable{iPat}=encryptTable(curEupid1.LabeledTable{iPat});
                curEupid1.OutputTable{iPat}=shuffleTable(curEupid1.OutputTable{iPat});
            end
        end

        %% first step of Oblivious Transfer, creating the keys and random values x0 and x1 for each patient for each bit of the string a) for new data and b) for Pat i
        function curEupid1 = OTa1(curEupid1)
            curEupid1.x0=nan(2*curEupid1.nDigits,curEupid1.nPatients);         % random message for input = 0
            curEupid1.x1=nan(2*curEupid1.nDigits,curEupid1.nPatients);         % random message for input = 1

            curEupid1.e=nan(2*curEupid1.nDigits,curEupid1.nPatients);          % public key
            curEupid1.N=nan(2*curEupid1.nDigits,curEupid1.nPatients);          % modulo
            curEupid1.d=nan(2*curEupid1.nDigits,curEupid1.nPatients);          % private key

            % this is done for each single patient
            for iPat=1:curEupid1.nPatients
                % Step 1: prepare key pairs
                [curEupid1.e(:,iPat),curEupid1.d(:,iPat),curEupid1.N(:,iPat)]=generateKeyPairs(2*curEupid1.nDigits);

                % Step 2: derive random values for input 0 and 1 (1 random value per bit per patient)

                curEupid1.x0(:,iPat)=round(rand(2*curEupid1.nDigits,1)*10);              %...random value x0 between 0 and 10 representing label for 0
                curEupid1.x1(:,iPat)=curEupid1.x0(:,iPat);
                i2do = curEupid1.x0(:,iPat) == curEupid1.x1(:,iPat);
                while any(i2do)
                    curEupid1.x1(i2do,iPat) = round(rand(size(find(i2do)))*10);%...random value x1 representing label for 1
                    i2do = curEupid1.x0(:,iPat) == curEupid1.x1(:,iPat);
                end
            end
        end

        %% receive v from EUPID 2 and store it in EUPID 1
        function curEupid1 = setDataForOTa2(curEupid1,eupid2V)
            curEupid1.v=eupid2V;
        end

        %% take m0... Labels for R-Input=0, m1...Lable for R-Input=1, decrypt v-{x0,x1} to get {k0,k1} and calculate {n0,n1} = m+k 
        function curEupid1 = OTa2(curEupid1) 
            for iPat = 1:curEupid1.nPatients
                iLablesInTableBase=(1:curEupid1.nDigits)-1;
                iLablesInTableData1=6*iLablesInTableBase+1;                             % data 1 (new value)
                iLablesInTableData2=6*iLablesInTableBase+4;                             % data 2 (old value (for iPat))
                iLablesInTable=[iLablesInTableData1,iLablesInTableData2];

                curLabledTable = curEupid1.LabeledTable{iPat};
    
                m0 = curLabledTable(1,iLablesInTable)';
                m1 = curLabledTable(2,iLablesInTable)';

                k0 = modpow_DHa(curEupid1.v(:,iPat)-curEupid1.x0(:,iPat),curEupid1.d(:,iPat),curEupid1.N(:,iPat)); % one of those is correct, one is nonesense
                k1 = modpow_DHa(curEupid1.v(:,iPat)-curEupid1.x1(:,iPat),curEupid1.d(:,iPat),curEupid1.N(:,iPat)); % one of those is correct, one is nonesense

                curEupid1.n0(:,iPat) = m0 + k0;  %...create encrypted value of label m0 - one of those is correct, one is nonesense
                curEupid1.n1(:,iPat) = m1 + k1;  %...create encrypted value of label m1 - one of those is correct, one is nonesense
            end
            if curEupid1.clearUnusedVariables, curEupid1.v = []; curEupid1.d = []; curEupid1.N = []; curEupid1.x0 = []; curEupid1.x1 = []; end
        end
    end

    %% receive the label which determines, if new patient and ith patient are equivalent
    function curEupid1 = receiveFinalOutput(curEupid1,eupid2Equivalence)    
        curEupid1.FinalOutput = zeros(1,curEupid1.nPatients);
        for iPat=1:curEupid1.nPatients
            curLabledTable=curEupid1.LabeledTable{iPat};
            if eupid2Equivalence(iPat)==curLabledTable(end,end)  %...if eupid2 sends the label which corresponds to equality, place 1 at the ith position of FinalOutput
                curEupid1.FinalOutput(iPat)=1;
            elseif eupid2Equivalence(iPat)==curLabledTable(1,end)%...if eupid2 sends the label which corresponds to inequality, place 0 at the ith position of FinalOutput
                curEupid1.FinalOutput(iPat)=0;
            else
                curEupid1.FinalOutput(iPat)=2; %... if eupid2 sends neither previous label, something went wrong and the ith position of FinalOutput becomes a 2, which triggers a repeat of the comparison
            end
        end
        if curEupid1.clearUnusedVariables, curEupid1.LabeledTable=[]; end
    end
end







