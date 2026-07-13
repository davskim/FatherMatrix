function [phist] = CircPlot(thetas,r)
%CIRCPLOT Summary of this function goes here
%   Detailed explanation goes here
    r = r(:).';
    phist = polarhistogram(thetas,length(r));
    set(phist,"BinCounts",r)
    set(phist.Parent,'ThetaTick',[0,90,180,270])
    set(phist.Parent,'ThetaTickLabel',{'0:00','6:00','12:00','18:00'})
end