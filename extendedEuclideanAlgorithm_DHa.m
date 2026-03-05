function [x, y, greatestCommonDivisor] = extendedEuclideanAlgorithm_DHa(a,b)
    % calculates the greatest common divisor of a and b, as well as x and y, according to
    %    ax+by = gcd(a,b)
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

    old_r=a;
    r=b;
    old_s=ones(size(a));
    s=zeros(size(a));
    old_t=zeros(size(a));
    t=ones(size(a));
    
    i2do = r~=0;
    
    while any(i2do)
        q = floor(old_r(i2do)./ r(i2do)); 
        
        prov_r=r(i2do);   
        r(i2do) = old_r(i2do) - q .* prov_r;
        old_r(i2do) = prov_r;
    
        prov_s=s(i2do);   
        s(i2do) = old_s(i2do) - q .* prov_s;
        old_s(i2do) = prov_s;
    
        prov_t=t(i2do);   
        t(i2do) = old_t(i2do) - q .* prov_t;
        old_t(i2do) = prov_t;
    
        i2do = r~=0;
    end
    
    x=old_s;
    y=old_t;
    greatestCommonDivisor = old_r;
end
