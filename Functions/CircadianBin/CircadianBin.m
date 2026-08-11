function [circbin,thetas,times,circ2stds] = CircadianBin(bintime,bindata,bintype,consolidationMethod)
    % Bins circadian data.
        % Expects bintype to be a char either 'hour' or 'minute' or 'second'
    if ~exist('consolidationMethod','var')
        consolidationMethod = @mean;
    end
    
    %bintime means that it happened WITHIN the time bin that starts with
    %that index's datetime, so 12:00:00 in bintime means within
    % 12:xx:xx for the corresponding index of bintime
    if strcmp(bintype,'hour')
        numbins = 24;
        interestPointTime = hour(bintime);
        type = @hours;
    elseif strcmp(bintype,'minute')
        numbins = 1440;
        interestPointTime = hour(bintime)*60 + minute(bintime);
        type = @minutes;
    elseif strcmp(bintype,'second')
        numbins = 86400;
        interestPointTime = second(bintime);
    else
        error('The timebin you selected isnt supported')
    end
    
    thetas = (2*(1:numbins) - 1) * (pi / numbins);
    thetas = thetas(:);
    binIndex = 0:(numbins - 1);
    binIndex = binIndex(:);
    circ2stds = zeros(length(binIndex),2);
    for i = 1:length(binIndex)
        data2bin = bindata(interestPointTime == binIndex(i));
        circbin(i,1) = consolidationMethod(data2bin);
        circ2stds(i,1) = nanmean(data2bin) + 2*std(data2bin);
        circ2stds(i,2) = nanmean(data2bin) - 2*std(data2bin);
    end

    times = duration(type(binIndex));


end
