function [newCTAR] = AddUTCColumn(consolTablesAllRats)
%ADDUTCCOLUMN Takes a consolTablesAllRats and appends a column for UTC
%time... 
%   This is for the FVSLJ code. It loads in POSIX time and divides it
%by 1,000,000, because FVSLJ does something like nanosecond precision or
%something absolutely crazy
    for i = 1:length(consolTablesAllRats)
        if ~ismember("UTC",consolTablesAllRats{i}.Properties.VariableNames)
            timevec = consolTablesAllRats{i}.POSIX / 1e6;
            UTC = datetime(timevec,"ConvertFrom","posixtime", ...
                    'Format','dd-MMM-uuuu HH:mm:ss','TimeZone','UTC');
            consolTablesAllRats{i} = [array2table(UTC) consolTablesAllRats{i}];
        end
    end

    newCTAR = consolTablesAllRats;

end