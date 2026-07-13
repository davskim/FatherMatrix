%%
load("../CircPlot/CircadianBinTest.mat")

%% 
[cirbinned,thetas] = CircadianBin(binnedHr.t,binnedHr.sum,'hour',@mean);
CircPlot(thetas,cirbinned)