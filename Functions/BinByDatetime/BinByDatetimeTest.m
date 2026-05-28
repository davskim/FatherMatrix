load('testActig.mat');
load('testBeambreak.mat');

%% Bin Single Vector
%Hourly Binned test
binned = BinByDatetime(testActig.realTime,testActig.RawDifference,hours(1))

%Minutely Binned test
binned = BinByDatetime(testActig.realTime,testActig.RawDifference,minutes(1));


%% Bin Multiple Vectors at once