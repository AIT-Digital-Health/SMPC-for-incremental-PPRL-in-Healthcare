function [e,d,n] = generateKeyPairs(nPairs)
% generates n RSA private-public-key-pairs
% e...public key
% d...private key
% n...modulo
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

e = nan(nPairs,1);
n = nan(nPairs,1);
phi = nan(nPairs,1);

iE2compute=find(isnan(e));
while ~isempty(iE2compute)
    nNew2Do = length(iE2compute);

    % 1. Generate n pairs of large, random primes p and q
    newP=zeros(nNew2Do,1);       % vector of nNew2Do p values
    newQ=zeros(nNew2Do,1);       % vector of nNew2Do q values                
    curDiff=abs(log2(newP)-log2(newQ));
    iPQ2compute=find(~isfinite(curDiff) | curDiff<0.1 | curDiff>30);        % p and q must not be too similar ==> 0.1<|log2⁡(p)−log2(q)|<30
    
    while ~isempty(iPQ2compute)                             
        newP(iPQ2compute) = nthprime(100+randi(1000,size(iPQ2compute)));    % note: p and q should be large primes. Currently they are rather small!
        newQ(iPQ2compute) = nthprime(100+randi(1000,size(iPQ2compute)));    % In order to avoid this attack, and since N is 1024 bits, d must be at least 256 bits long.
        curDiff=abs(log2(newP)-log2(newQ));
        iPQ2compute=find(~isfinite(curDiff) | curDiff<0.1 | curDiff>30);
    end

    % 2. Compute the modulus n = pq
    newN = newP .* newQ;                % vector of nNew2Do n values
    n(iE2compute) = newN;
    
    % 3. Calculate Phi using Euler's totient function ???? shouldn't this be lcm instead of Euler's Phi?  https://en.wikipedia.org/wiki/RSA_(cryptosystem)
    newPhi         = (newP - 1) .* (newQ - 1); % vector of nNew2Do phi values
    phi(iE2compute) = newPhi;
    
    % 4. Find e that is relatively prime to Phi 
    % candidates are 3:2:Phi-1
    nNewCandidates = ((newPhi-1)-3)/2;     % vector of nNew2Do numbers of candidates for e

    % start at a random number between 3 and Phi-1 and take the first valid candidate
    iNewCandidates2compute = find(nNewCandidates > 0);                      % indices into nNewCandidates which still need to be done (initially all)
    nNewCandidates2compute = length(iNewCandidates2compute);                % number of e-candidates which still need to be done
    if nNewCandidates2compute > 0
        % for each remaining candidate: chose a random index to start at => equivalent to iRand = randi(nCandidates) (single value) for a vector
        iRand = round(rand(nNewCandidates2compute,1).*nNewCandidates(iNewCandidates2compute));   % vector of nNewCandidates2compute candidate indizes to start with

        start = 3 + (iRand-1)*2;        % vector of nNewCandidates2compute start values for e
        curI = start;                   % vector of indices of length nNew2Do

        fromStart = zeros(nNewCandidates2compute,1);    % vector of nNewCandidates2compute flags, indicating, if that candidate already restarted at 3 or not
        while nNewCandidates2compute > 0
            iNewlyDone = gcd(...
                curI(iNewCandidates2compute), ...
                newPhi(iNewCandidates2compute)) == 1; % indices into iNewCandidates2compute which now have valid candiates
            
            e(iE2compute(iNewCandidates2compute(iNewlyDone))) = curI(iNewCandidates2compute(iNewlyDone));

            curI(iNewCandidates2compute(~iNewlyDone))=curI(iNewCandidates2compute(~iNewlyDone))+2;

            iNewCandidates2compute(iNewlyDone)=[];

            i2restart = curI(iNewCandidates2compute) > newPhi(iNewCandidates2compute) - 1; % vector of nNew2Do flags indicating which candidates to restart
            curI(i2restart) = 3;
            fromStart(i2restart) = 1;

            % not successful => restart from the beginning
            iNewCandidates2compute(fromStart & curI > start)=[];
            nNewCandidates2compute=length(iNewCandidates2compute);
        end
    end
    iE2compute=find(isnan(e));
end

% 5. Compute the private exponent d from e, p and q.
[d,~,~]    = extendedEuclideanAlgorithm_DHa(e, phi);

d(d<0) = phi(d<0) + d(d<0);
