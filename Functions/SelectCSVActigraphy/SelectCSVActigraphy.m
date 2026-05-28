function [RBBdirs,pathname] = SelectCSVActigraphy(boxnums,rootname,workingdir)
%SELECTCSVACTIGRAPHY Gathers the actigraphy paths of the csv files
%   First, you gotta add in the workingdir variable, which should be a
%   directory... This is simply where all the actigraphy CSV files are...
%   It expects that there is all the BB files in here, so something like:
%
%   RBB01_actigraphy.csv
%   RBB02_actigraphy.csv
%   RBB03_actigraphy.csv
%   ...
%   that kinda stuff...
%
%   boxnums is also required... This should be a VECTOR containing all the
%   boxnumbers that you want to analyze... So if you want to analyze
%   RBB01,RBB02,RBB03, and RBB04, then you would have boxnums be set to [1,2,3,4]
%
%   Then you need rootname... In this case it should be "RBB"


% sets a default path
if ~exist("workingdir",'var')
    [alldirs, pathname] = uigetfile('*.csv', 'Select CSVs of the Raw Data',"MultiSelect","on");
else    
    %let's go inside the directory 
    alldirs = dir(fullfile(workingdir,'*.csv'));
    alldirs = {alldirs.name};
    pathname = workingdir;
end



% finds all the csv files for each box
for i = 1:length(boxnums)
    logics = cellfun(@(name) contains(name, [rootname + num2str(i)]),alldirs);
    RBBdirs{i} = alldirs(logics);
end


end