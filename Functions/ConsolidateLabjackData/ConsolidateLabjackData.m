function [consolidatedTable] = ConsolidateLabjackData(allCSVPath)
%CONSOLIDATELABJACKDATA creates an consoltable for a single BB
%   Requires you to run MBBGetLabjack. That's what this guy accepts
    consolidatedTable = table();
    singRBBbar = waitbar(0,'');
    txt = findall(singRBBbar,'Type','Text');                % find the text object
    set(txt,'Interpreter','none');    
    for j = 1:length(allCSVPath)
        [~,name,ext] = fileparts(allCSVPath{j});
        waitbar((j-.5)/length(allCSVPath),singRBBbar,['Loading ',name,ext]);
        pause(.03)
        consolidatedTable = [consolidatedTable; readtable(allCSVPath{j})];
    end
    close(singRBBbar);

end