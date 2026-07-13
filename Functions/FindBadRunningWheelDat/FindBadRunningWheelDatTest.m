%%
load('testWheel.mat');
%%

[badDatlog,badDat]= FindBadRunningWheelDat(testWheel);

figure;
plot(testWheel);
hold on;
plot(find(badDatlog),badDat,'o');

%%
cleanedDat = testWheel;
cleanedDat(badDatlog) = NaN; % Replace bad data with NaN for further analysis

figure;
plot(cleanedDat);
hold on;
plot(find(badDatlog),badDat,'o');

%% Plots badDatlog as bars


