function result = modpow_DHa(base,exp,m)
% calculates result = base^exp mod m avoiding huge numbers for base^exp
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

result = ones(size(base));
i2do = find(exp > 0);
while ~isempty(i2do)
    i2change=i2do(bitand(exp(i2do),ones(size(find(i2do))))>0);
    result(i2change) = mod(result(i2change) .* base(i2change),m(i2change));
    exp(i2do) = bitshift(exp(i2do),-1);
    base(i2do) = mod(base(i2do).^2,m(i2do));
    i2do = find(exp > 0);
end
