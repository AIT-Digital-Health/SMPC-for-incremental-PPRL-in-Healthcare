function [garbledTable,garbledSecrets]=garbleSecret(plainOldSecret,plainNewSecret,plainTable)
% Copyright © 2026 AIT Austrian Institute of Technology GmbH 
% This software and associated documentation files (the "Software") are
% proprietary. The methodology has been patented (patent application 
% A50457/2024, PCT/AT2025/060214). The Software may be used to test or 
% evaluate the methodology. Any other commercial or non-commercial use 
% of the Software, unauthorized copying, modification, distribution via 
% any medium, is strictly prohibited without explicit written permission 
% from the copyright holder.
% All rights reserved. No license is granted.

garbledTable=garbleTable(plainTable);

garbledNewSecret=zeros(1,length(plainNewSecret));
garbledOldSecret=zeros(1,length(plainOldSecret));

%% label newSecret
%the labels for S are stored in the second column of every
%XOR-Table and every second XOR-Table represents the labels for the
%input of the registered patient. Thus in order to receive all
%labels of either old or new S or R, we have to check six columns
%further per label

for i=1:length(plainNewSecret)
    if plainNewSecret(i)==1
        garbledNewSecret(i)=garbledTable(3,6*(i-1)+2);   %...the label of input 1 is the third entry in the column
    elseif plainNewSecret(i)==0
        garbledNewSecret(i)=garbledTable(1,6*(i-1)+2);   %...the label of input 0 is the first entry in the column
    end
end

%% label oldSecret
for i=1:length(plainOldSecret)
    if plainOldSecret(i)==1
        garbledOldSecret(i)=garbledTable(3,6*(i-1)+5);
    elseif plainOldSecret(i)==0
        garbledOldSecret(i)=garbledTable(1,6*(i-1)+5);
    end
end

%% solution
garbledSecrets=[garbledNewSecret;garbledOldSecret];
