function [bindata] = BinByDatetime(t,data,bintype,func)
    % Needs 
    % t, which is the datetime vector
    % data, which is the data that you want to bin. SAME size as datetime
    % bintype, which is a duration variable like minutes(15) or hours(1) for hourly
    % Example data
    % Make timetable
    
    % if strcmp(class(data),'table')
    %     classnames = data.Properties.VariableNames;
    %     data = table2array(data);
    % end

    if ~exist("func","var")
        func = @sum;
    end

    TT = timetable(t, data);
    
    bindata  = retime(TT, 'regular', func,'TimeStep',bintype); % 15-minute bins
    bindata = splitvars(bindata);
end