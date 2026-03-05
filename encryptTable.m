function encryptedTable = encryptTable(plainTable)
% plainTable consists of 4 lines (the logical table of 4 combinations of two inputs of a gate [00, 01, 10, 11]
% each line of plainTable contains one triple of data (a,b,c) per gate in the circuit
% each triple is encrpyted by e = a*b*c to receive the encrypted Table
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

encryptedTable=zeros(4,length(plainTable)/3);
inds=1:3:length(plainTable);
for i=1:4
    encryptedTable(i,:)=encryption(...
        plainTable(i,inds),...
        plainTable(i,inds+1),...
        plainTable(i,inds+2)...
    );
end