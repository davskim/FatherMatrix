testwave = [0 0 0 0 1 0 0 0 1 1 1 1 0 1 1 1 1 0 1 1 1 1 1 1 1 1 1 0 0 0 1 0 ];
% Should be 5 beambreaks in this test... We will count 1s...

[nPulses, starts, ends] = countSquarePulses(testwave) % Okay this works...

%%
load("LJBeamBreakTestWave.mat");
[nPulses, starts, ends] = countSquarePulses(LJBeamBreakTestWave);
nPulses


l = length(LJBeamBreakTestWave);
t = 1:l;
figure;
plot(t,LJBeamBreakTestWave);
hold on
plot(starts,ones(length(starts),1),'o')
plot(ends,ones(length(ends),1),'o')
xlim([starts(17) starts(25)])