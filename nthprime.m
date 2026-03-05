function res=nthprime(n)
% nthprime-function which stores those primes already calculated as a
% global to improve performance if called often 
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

global allprimes

if isempty(allprimes)
    allprimes = primes(100000);
end
while max(n(:)) > length(allprimes)
    allprimes=primes(max(allprimes)^2);
end
res = allprimes(n);