function [B] = garbleTable(A)
% Copyright © 2026 AIT Austrian Institute of Technology GmbH 
% This software and associated documentation files (the "Software") are
% proprietary. The methodology has been patented (patent application 
% A50457/2024, PCT/AT2025/060214). The Software may be used to test or 
% evaluate the methodology. Any other commercial or non-commercial use 
% of the Software, unauthorized copying, modification, distribution via 
% any medium, is strictly prohibited without explicit written permission 
% from the copyright holder.
% All rights reserved. No license is granted.

nXorGates=(width(A)+3)/2;   % calculate the amount of columns needed to construct all XOR GATES (width(A)=3*(length(bits)*4-1) and #XOR-GATE-columns=3*2*length(bits) => #XOR-GATE-columns=(width(A)+3)/2

randVals=rand(size(A));
[~,order]=sort(randVals(:));
B=nan(size(A));
B(:)=order; % initially fill B with indizes 1:nGates, which are randomly assigned to the fields in B

% check labels for XOR-GATES; with random primes already fully
% created, it is now necessary to set labels equal, if the original
% input is equal
for i=1:3
    for j=i+1:4
        iEqual = A(i,1:nXorGates)==A(j,1:nXorGates);
        B(j,iEqual) = B(i,iEqual);
    end
end

% gate-level per gate-leve: 
% create Labels for remaining GATES, which are dependent of the
% results of the gates in the previous level
allKs=(nXorGates+1:3:width(A)-2)';
nAll=length(allKs);
allYs=(nXorGates:-3:nXorGates-3*nAll-1)';
ready=0;
start=1;
nCurRun=(nAll+1)/2;
while ~ready
    curInds=start:start+nCurRun-1;
    ks=allKs(curInds);
    Ys=allYs(curInds);
    for l=1:4
        for j=1:4
            iEqual= A(l,ks)==A(j,ks-Ys+2);                %...compare Output of old GATE with Input of new GATE, as the Output of the old GATE is the first Input of the new GATE (distance is X, +2 in order to receive Outputlabel)
            B(l,ks(iEqual))=B(j,ks(iEqual)-Ys(iEqual)+2); %...receive the label of the Output of the old GATE and label the Input of the new GATE corresponding with the old Output with it
    
            iEqual= A(l,ks+1)==A(j,ks-Ys+5);       
            B(l,ks(iEqual)+1)=B(j,ks(iEqual)-Ys(iEqual)+5);      
        end
        if l>=2
            for j=1:l-1
                iEqual = A(l,ks+2)==A(j,ks+2);
                B(l,ks(iEqual)+2)=B(j,ks(iEqual)+2);
            end
        end
    end
    start=max(curInds)+1;
    nCurRun=nCurRun/2;
    if start>nAll
        ready=1;
    end
end

% B does now not have all values 1:N any more, but only M different values
% in the range of [1,N] => replace the values 1:N by values in the range of 1:M
[~,~,order]=unique(B);      

% replace each value m in the range [1:M] by a label
% * current approach: replace by the m-th prime
B(:)=nthprime(order);