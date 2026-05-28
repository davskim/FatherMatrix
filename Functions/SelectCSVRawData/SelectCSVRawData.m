function [fullpath] = SelectCSVRawData
%SelectCSVRawData Asks user for CSV input
%   This is essentially just a wrapper asking the user to select CSV Files
%   
    [filename, pathname] = uigetfile('*.csv', 'Select CSVs of the Raw Data',"MultiSelect","on");
    if isequal(filename,0)
        disp('User canceled');
        error('Select CSVs')
    else
        fullpath = fullfile(pathname, filename);
    end
end