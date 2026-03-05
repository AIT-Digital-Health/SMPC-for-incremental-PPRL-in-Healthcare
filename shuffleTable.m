function shuffledTable = shuffleTable(originalTable)
% shuffles the order of the 4 corresponding lines per gate in tableIn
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

[m,n] = size(originalTable);
[~,order] = sort(rand(m,n));
newInds = 4*(0:n-1)'*ones(1,4)+order';
shuffledTable = (originalTable(newInds))';
