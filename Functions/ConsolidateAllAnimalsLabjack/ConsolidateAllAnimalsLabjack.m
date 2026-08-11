function [consolTablesAllRats] = ConsolidateAllAnimalsLabjack(RBBdirs)
%CONSOLIDATEALLANIMALSLABJACK creates consoltablesallrats
%   You need an RBBdir, which is a 1:n cell where n is the number of
%   animals in the cohort. This typically can be generated with the
%   help of the MBBGetLabjack function

    consolTablesAllRats = {};
    rbbStageBar = waitbar(0,'Loading RBB');
    for i = 1:length(RBBdirs)
        waitbar(i/length(RBBdirs),rbbStageBar,['Loading RBB',num2str(i)]);
        specRBB = RBBdirs{i};
        consolidatedTable = ConsolidateLabjackData(specRBB);
        consolTablesAllRats{i} = consolidatedTable;
    end
    close(rbbStageBar)


end