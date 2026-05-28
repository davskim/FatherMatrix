curpath = cd;
fullpath = SelectCSVRawData;

%% Creating an Actigraphy consolidated table type of thing...
actigParentPath = 'C:\Users\davskim\University of Michigan Dropbox\David Kim\Lab Shit Dropbox\RBB Data\Exp2\Actigraphy Data\';

% four cohorts, four boxes
allCSVfiles = {{},{},{},{}}; % this shit sucks...
for i = 1:4
    cohortstr = ['cohort_0',num2str(i),'_agp\'];
    [files,path] = SelectCSVActigraphy(1:4,"RBB0",fullfile(actigParentPath,cohortstr));
    for j = 1:length(files)
        allCSVfiles{j} = [allCSVfiles{j} fullfile(path,files{j})];  
    end
end


%% Injesting all the actigraphy data into one happy matrix...
actigAllTables = {};
stageBar = waitbar(0,'Loading RBB');
for j = 1:4
    consolidatedTable = table();
    waitbar(j/4,stageBar,['Loading RBB',num2str(j)]); % Waitbar
    substageBar = waitbar(0,'Loading File'); % Subwaitbar
    substageBar.Children(1).Title.Interpreter = 'none';
    for i = 1:length(allCSVfiles{j})
        file2read = allCSVfiles{j}{i};
        waitbar(i/length(allCSVfiles{j}),substageBar,['Loading File' file2read]);

        singleFileTab = readtable(file2read);
        singleFileStart= DatetimeFromTitle(file2read);
        singleFileTab.realTime = singleFileStart + seconds(singleFileTab.TimeElapsedMicros/1e3);
        consolidatedTable = [consolidatedTable; singleFileTab];
    end
    close(substageBar)
    actigAllTables = [actigAllTables {consolidatedTable}];
end
close(stageBar)

%% Save the actigAllTables
save(fullfile('C:\Users\davskim\University of Michigan Dropbox\David Kim\Lab Shit Dropbox\RBB Data\Exp2', ...
    'actigAllTables.mat'), 'actigAllTables',"-v7.3");