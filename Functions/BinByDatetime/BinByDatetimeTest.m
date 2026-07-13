load('testActig.mat');
load('testBeambreak.mat');

%% Bin Single Vector
%Hourly Binned test
binned = BinByDatetime(testActig.realTime,testActig.RawDifference,hours(1))

%Minutely Binned test
binned = BinByDatetime(testActig.realTime,testActig.RawDifference,minutes(1));

% the output is called data if the bin is a single vector, I believe


%% Bin Multiple Vectors at once
binnedMultiple = BinByDatetime(testBeambreak.UTC, testBeambreak(:,8:15), hours(1))
binnedMultiple = BinByDatetime(testBeambreak.UTC, testBeambreak(:,8:15), minutes(1));