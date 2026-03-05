function circuitTable = generateCircuitTable(n)
% circuitTable consists of 4 lines (the logical table of 4 combinations of two inputs of a gate [00, 01, 10, 11]
% each line contains one triple of data per gate in the circuit
% Condition: n is the length of the binary secret and must be an even number of the form n=2^m for m a natural number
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

circuitTable=zeros(4,3*(n*4-1));
%% XOR-Gate Table
for k = 1:3:3*2*n-2     %... per table we need 3 columns and 2*n XOR-Tables
    circuitTable(:,k)=[0;1;0;1];   %...R
    circuitTable(:,k+1)=[0;0;1;1]; %...S
    circuitTable(:,k+2)=[0;1;1;0]; %...R+S
end

%% XNOR-Gate Table
for k = 3*2*n+1:3:3*2*n+1 + 3*n-3   %... per table we need 3 colums and n XNOR-Tables
    circuitTable(:,k)=[0;1;0;1];               %...
    circuitTable(:,k+1)=[0;0;1;1];             %...
    circuitTable(:,k+2)=[1;0;0;1];             %...
end

%% AND-Gate Table

for k = 3*2*n+1+3*n:3:3*(n*4-1)-2     %... per table we need 3 colums, the remaining gates are AND-Gates
    circuitTable(:,k)= [0;1;0;1];                  %...
    circuitTable(:,k+1)=[0;0;1;1];                 %...
    circuitTable(:,k+2)=[0;0;0;1];                 %...
end