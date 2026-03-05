classdef eupidClient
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
    
    %% EUPID Client who holds the identy data / the original hash H, splits it in two parts by calculating secret S = H XOR random value R, and sends S to EUPID1 and R to EUPID2
    properties 
        hash
        randomData
        secret
    end

    methods
        function curEupidClient = setHash(curEupidClient, curHash)
            curEupidClient.hash = curHash;
        end

        function curEupidClient = setRandomData(curEupidClient, curRandomData)
            curEupidClient.randomData= curRandomData;
        end

        function curEupidClient = computeSecret(curEupidClient)
            curEupidClient.secret = xor(curEupidClient.hash,curEupidClient.randomData);
        end
    end
end