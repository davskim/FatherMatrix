function [consolidatedTable] = ConsolidateActigraphyFromCSV(allCSVfiles)
%CONSOLIDATEACTIGRAPHYFROMCSV Creates a single array from CSVs that
%contains ALL actigraphy and corrected timestamps for a SINGLE BOX
%   It expects that allCSVfiles is a cell array of the full filepaths for
%   all the csv files

    consolidatedTable = table();
    substageBar = waitbar(0,'Loading File'); % Subwaitbar
    txt = findall(substageBar,"Type","text");          % find the message text object(s)
    set(txt,"Interpreter","none") 
    for i = 1:length(allCSVfiles)
        file2read = allCSVfiles{i};
        waitbar(i/length(allCSVfiles),substageBar,['Loading File' file2read]);

        singleFileTab = readtable(file2read); % reads in a single csv
        singleFileStart= DatetimeFromTitle(file2read);
        singleFileTab.realTime = singleFileStart + seconds(singleFileTab.TimeElapsedMicros/1e3); % creates a real time vector that isn't jacked
        consolidatedTable = [consolidatedTable; singleFileTab];
    end
    close(substageBar) 
end
