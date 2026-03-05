classdef eupid2
    % EUPID 2 Server, which holds the random R values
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
        nPatients       %...number of patients previously registered
        nDigits         %...number of digits per hash/random value
        RandomsList     %...registered patients
        newRandom       %...new patient
        eupid1Table     %...encrypted table received from eupid1
        eupid1Labels    %...labels of the input of eupid1 (Snew, Sold)
        OutputLabel     %...labels of own input (Rnew, Rold) received through Oblivious Transfer
        k               %...vector of random k private keys generated to encrypt v (1 value per digit of each of the two strings to be compared)
        N               %...vector of public RSA-Key Modulus part (1 value per digit of each of the two strings to be compared)
        e               %...vector of public RSA-Key Exponentialpart (1 value per digit of each of the two strings to be compared)
        x0              %...vector of random value generated in OT for input 0 (1 value per digit of each of the two strings to be compared)
        x1              %...vector of random value generated in OT for input 1 (1 value per digit of each of the two strings to be compared)
        v               %...vector of value used to encrypt, what input curEupid2 has (1 value per digit of each of the two strings to be compared)
        n0              %...vector of encrypted value of m0 (label for input 0) (1 value per digit of each of the two strings to be compared)
        n1              %...vector of encrypted value of m1 (label for input 1) (1 value per digit of each of the two strings to be compared)
        randomValueBits
        Equivalence     %...label which determines, if new patient and ith patient are equivalent

        clearUnusedVariables %...set to 1 to minimize memory usage, set to 0 for debugging if needed
    end

    methods
        %% set flag - set to 1 to minimize memory usage, set to 0 for debugging if needed
        function curEupid2 = setClearUnusedVariables(curEupid2, clearUnusedVariables)
            curEupid2.clearUnusedVariables = clearUnusedVariables;
        end

        %% receive Random Hashes of the registered patients from the hospital and make empty spaces for decryption
        function curEupid2 = setRandomsList(curEupid2,A)  
            curEupid2.RandomsList = A;
            curEupid2.nPatients = height(A);
            curEupid2.nDigits = width(A);
        end

        %% receive Random Hash of new patient
        function curEupid2 = setnewRandom(curEupid2,a) 
            curEupid2.newRandom=a;
        end

        %% receive encrypted table from Server1 and labels of input of Server1
        function curEupid2 = setLabels(curEupid2,eupid1OutputTable,eupid1InputLabels)
            curEupid2.eupid1Table=eupid1OutputTable;
            curEupid2.eupid1Labels=eupid1InputLabels;
        end

        %% get data necessary for first oblivious transfer from EUPID 1
        function curEupid2 = setDataForOTb1(curEupid2, eupid1N, eupid1E, eupid1X0,eupid1X1)
            curEupid2.N = eupid1N;    %...receive public modulus key
            curEupid2.e = eupid1E;    %...receive public exponent key
            curEupid2.x0= eupid1X0;   %...receive random value for input 0
            curEupid2.x1= eupid1X1;   %...receive random value for input 1
        end

        %% first oblivious transfer - calculate v = (x_b + k^e) mod N
        function curEupid2 = OTb1(curEupid2) 
            nDigitsToTransfer=height(curEupid2.x0);
            
            curEupid2.v=nan(nDigitsToTransfer,curEupid2.nPatients);
            for iPat=1:curEupid2.nPatients
                % EUPID 2 knows the random values received from the client
                % combine both input-strings (new + Pat i) in one long string for the oblivious transfer
                curEupid2.randomValueBits{iPat} = [curEupid2.newRandom,curEupid2.RandomsList(iPat,:)];    

                % generate one random number in the range of 0-100 per digit
                curEupid2.k(:,iPat)=round(rand(nDigitsToTransfer,1)*100);
    
                % choose b based on the randomValues received from the client
                iB0 = curEupid2.randomValueBits{iPat}==0;
                iB1 = ~iB0;

                % calculate v = (x_b + k^e) mod N as indicated on WikiPedia, but as v = (x_b + k^e mod N) mod N to avoid huge numbers
                curEupid2.v(iB0,iPat)=mod(mod(curEupid2.x0(iB0,iPat),curEupid2.N(iB0,iPat)) + modpow_DHa(curEupid2.k(iB0,iPat),curEupid2.e(iB0,iPat),curEupid2.N(iB0,iPat)), curEupid2.N(iB0,iPat));  %...if input is 0, calculate v with x0
                curEupid2.v(iB1,iPat)=mod(mod(curEupid2.x1(iB1,iPat),curEupid2.N(iB1,iPat)) + modpow_DHa(curEupid2.k(iB1,iPat),curEupid2.e(iB1,iPat),curEupid2.N(iB1,iPat)), curEupid2.N(iB1,iPat));  %...if input is 1, calculate v with x1
            end
            if curEupid2.clearUnusedVariables, curEupid2.RandomsList = []; curEupid2.newRandom = []; curEupid2.x0 = []; curEupid2.x1 = []; curEupid2.N = []; curEupid2.e = []; end
        end

        %% get data necessary for second oblivious transfer from EUPID 1
        function curEupid2 = setDataForOTb2(curEupid2,eupid1N0,eupid1N1)
            curEupid2.n0 = eupid1N0;
            curEupid2.n1 = eupid1N1;
        end
        
        %% second oblivious transfer - decrypt label for own input and set OutputLabel for each pre-existing patient
        function curEupid2 = OTb2(curEupid2) 
            %the OutputLabel Matrix first row has the labels of the new
            %patient's random Hash and the second row has the labels of the
            %registered patient's Random Hash;
            %i and j must be chosen during the computation protocol to save the labels accordingly
            for iPat = curEupid2.nPatients
                b = curEupid2.randomValueBits{iPat};
                %receive input label and nonsense as only one is correct
                outputLabeslBothValues=zeros(size(b));
                outputLabeslBothValues(b==0)=curEupid2.n0(b==0,iPat)-curEupid2.k(b==0,iPat); %...if Server2 has input 0, then n0 is encrypted input label and decryptable with private key k
                outputLabeslBothValues(b==1)=curEupid2.n1(b==1,iPat)-curEupid2.k(b==1,iPat); %...if Server2 has input 1, then n1 is encrypted input label and decryptable with private key k
    
                for j=1:2
                    curOutput(j,1:eupid2.nDigits)=outputLabeslBothValues((j-1)*eupid2.nDigits+1:j*eupid2.nDigits);
                end
                curEupid2.OutputLabel{iPat}=curOutput;
            end
            if curEupid2.clearUnusedVariables, curEupid2.n0 = []; curEupid2.n1 = []; curEupid2.k = []; curEupid2.randomValueBits = []; end
        end

        %% decryption process of the encrypted table received from Server1
        function curEupid2 = decryptTable(curEupid2)
            for iPat = 1:curEupid2.nPatients
                curOutputLabels=curEupid2.OutputLabel{iPat};
                curEupid1Tables=curEupid2.eupid1Table{iPat};
                curEupid1Lables=curEupid2.eupid1Labels{iPat};

                for iInput=1:2   %...Decryption of first set of labels i1=1....newSecret & newRandom i1=2...oldSecret & oldRandom
    
                    gates=1:size(curOutputLabels,2);
                    cols=2*gates-2+iInput;
                    for i4Labels=1:4
                        mods=mod(curEupid1Tables(i4Labels,cols),curOutputLabels(iInput,gates).*curEupid1Lables(iInput,gates));
                        curInds=mods==0;
                        curXORLabels(iInput,gates(curInds))=decryption(curOutputLabels(iInput,gates(curInds)),curEupid1Lables(iInput,gates(curInds)),curEupid1Tables(i4Labels,cols(curInds)));
                        gates(curInds)=[];
                        cols(curInds)=[];
                    end
                    if ~isempty(gates)
                        disp('XOR gates: no mod = 0 found for index');
    %                   keyboard
                    end
                end         %...XOR(1,:)=Labels for Rnew XOR Snew Output; XOR(2,:)=Labels for Rold XOR Sold Output
    
                Y=2*size(curOutputLabels,2); %...create new running index for going through the encrypted labels
                for iInput=1:2
                    gates=1:size(curXORLabels,2)/2;
                    cols=2*gates-2+iInput;
                    for i4Labels=1:4
                        mods=mod(curEupid1Tables(i4Labels,Y+cols),curXORLabels(1,cols).*curXORLabels(2,cols));    %test all four encrypted values, only correct one has mod=0 and is saved
                        curInds=mods==0;
                        curXNORLabels(iInput,gates(curInds))=Decryption(curXORLabels(1,cols(curInds)),curXORLabels(2,cols(curInds)),curEupid1Tables(i4Labels,Y+cols(curInds)));   %...decrypt correct label and save it
                        gates(curInds)=[];
                        cols(curInds)=[];
                    end
                    if ~isempty(gates)
                        disp('XNOR gates: no mod = 0 found for index');
                    end
                end
                % each column in the XNOR Matrix holds two Output labels for
                % two XNOR GATES, which go into the same AND-Gate and are thus
                % used to decrypt said AND-GATE's Output. The AND-GATES Outputs
                % labels are saved in a similar manner for decryption of the
                % next set of AND-GATES, until only one AND-GATE is left to
                % decrypt
                Y=Y+2*size(curXNORLabels,2);
                curANDLabels=nan(2,size(curXNORLabels,2)/2);
                for iInput=1:2
                    gates=1:size(curXNORLabels,2)/2;
                    cols=2*gates-2+iInput;
                    for i4Labels=1:4
                        mods=mod(curEupid1Tables(i4Labels,Y+cols),curXNORLabels(1,cols).*curXNORLabels(2,cols));  %test all four encrypted values, only correct one has mod=0 and is saved
                        curInds=mods==0;
                        curANDLabels(iInput,gates(curInds))=Decryption(curXNORLabels(1,cols(curInds)),curXNORLabels(2,cols(curInds)),curEupid1Tables(i4Labels,Y+cols(curInds)));
                        gates(curInds)=[];
                        cols(curInds)=[];
                    end
                    if ~isempty(gates)
                        disp('AND gates 1: no mod = 0 found for index');
                    end
                    
                end
                Y=Y+size(curXNORLabels,2);
                X=size(curXNORLabels,2)/2;  %...running index for decreasing amount of GATES needed to decrypt new labels
                Z=size(curXNORLabels,2)/2;  %...running index for decrypting AND-GATES
                W=0;                            %...running index used to access the recently decrypted AND GATES
                while X>=2
                    for iInput=1:2
                        gates=1:X/2;
                        cols=2*gates-2+iInput;
                        for i4Labels=1:4
                            mods=mod(curEupid1Tables(i4Labels,Y+cols),curANDLabels(1,W+cols).*curANDLabels(2,W+cols));                                     %...check which encrypted label is the correct one
                            curInds=mods==0;
                            curANDLabels(iInput,Z+gates(curInds)) = Decryption(curANDLabels(1,W+cols(curInds)),curANDLabels(2,W+cols(curInds)),curEupid1Tables(i4Labels,Y+cols(curInds)));    %...decrypt correct label and save it
                            gates(curInds)=[];
                            cols(curInds)=[];
                        end
                        if ~isempty(gates)
                            disp('AND gates 2: no mod = 0 found for index');
    %                       keyboard
                        end
                    end
                    Y=Y+X;  %...adding to running index to go further in the encrypted table
                    X=X/2;  %...number of AND GATES in next step is only half as many to go through, therefore half X
                    W=Z;    %...placing W where Z is, so the most recent batch of decrypted AND-Labels is used to decrypt the next batch
                    Z=Z+X;%...only half as many encrypted labels will be decrypted in the next step as in the last, thus moving forward only by half as much
                end
                %...all the halfing operations cause no problem, because we are
                %working with strings, whose length is a power of two
                for i4Labels=1:4  %...create the equivalence label
                    if mod(curEupid1Tables(i4Labels,end),curANDLabels(1,end)*curANDLabels(2,end))==0 %...check which encrypted form is the correct one
                        curEupid2.Equivalence(iPat) = Decryption(curANDLabels(1,end),curANDLabels(2,end),curEupid1Tables(i4Labels,end)); %...receive equivalence label
                        break
                    end
                    if i4Labels==4
                        disp('Equivalence: no mod = 0 found');
                    end
                end
            end
            if curEupid2.clearUnusedVariables, curEupid2.OutputLabel  = []; curEupid2.eupid1Table  = []; curEupid2.eupid1Labels = []; end
        end
    end
end