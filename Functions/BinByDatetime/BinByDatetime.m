function [bindata] = BinByDatetime(t,data,bintype)
    % Needs 
    % t, which is the datetime vector
    % data, which is the data that you want to bin. SAME size as datetime
    % bintype, which is a duration variable like minutes(15) or hours(1) for hourly
    % Example data
    % Make timetable

    TT = timetable(t, data);
    
    bindata  = retime(TT, 'regular', @sum,'TimeStep',bintype); % 15-minute bins
end