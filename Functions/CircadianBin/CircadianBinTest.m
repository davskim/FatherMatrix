%%
load("CircadianBinTest.mat")

%% 
[cirbinned,thetas,times] = CircadianBin(binnedHr.t,binnedHr.sum,'hour',@mean);
CircPlot(thetas,cirbinned)