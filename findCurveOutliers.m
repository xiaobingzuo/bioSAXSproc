function [outIndex, damg] = findCurveOutliers(mt, algorithm, outParam, firstCheck, isLog )
%UNTITLED9 Summary of this function goes here
%   Detailed explanation goes here

if(~exist('isLog', 'var'))
	isLog = 1;
end
if(~exist('firstCheck', 'var'))
	firstCheck = 0;
end
if(~exist('algorithm', 'var'))
	algorithm = [1 1 1];
end
damg = 0;

outMAD = outParam(1); % 1, MAD; 2: standard
nMAD   = outParam(2); % 1.48 *sigma
alpha  = outParam(3); % 0.05
critP  = outParam(4); % 0.2



%[rows, cols] = size(mt);

tot = sum(algorithm(1:3));
outliers = [];
%outIndx=zeros(1,cols);
if algorithm(1)  % y2distance
    y2 = y2distances( mt, 0 );  % linear scale more sensitive
    % figure(2001); plot(y2, '-or');
    % figure(2000); semilogy(mt);
    
    %y3 = y2distances( mt, ~isLog );
    [outliers1, ~] = outlierIndex(y2, outMAD, nMAD, critP, alpha);
    if firstCheck
        index1 = true(length(y2),1);
        index1(outliers1) =false;
        damg = detectDamage( y2, index1 );
    end
    %[outliers2, ~] = outlierIndex(y3);
    %outliers3 = union(outliers1, outliers2);
    %outliers=[outliers, {outliers3}];    
    outliers=[outliers, {outliers1}]; 
end

if algorithm(2)  % y2distance
    dCheby = chebyDistances( mt, isLog );
    [outliers1, ~] = outlierIndex(dCheby, outMAD, nMAD, critP, alpha);
    outliers=[outliers, {outliers1}];
end

if algorithm(3)  % y2distance
    mtt = mtCrossCorrelation( mt, isLog );
    [outliers1, ~] = outlierIndex(mtt, outMAD, nMAD, critP, alpha);
    outliers=[outliers, {outliers1}];
end

if tot ==1
    outIndex = outliers{1};
elseif tot ==2
    %outIndex = intersect(outliers{1},outliers{2});
    outIndex = union(outliers{1},outliers{2});
elseif tot==3
    %outIndex = intersect(intersect(outliers{1},outliers{2}), outliers{3});
    outIndex = union(union(outliers{1},outliers{2}), outliers{3});
else
    disp 'tot > 3!!!!'
end


end

