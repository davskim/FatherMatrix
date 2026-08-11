function [timetab] = MBB_CountLabjackEvents(specRBB,threshold)
%MBB_BINLABJACK Binning the phoCode beambreak data is annoying as shit
%   I developed this method that basically uses a threshold to detect when
% there are time gaps. Since each beambreak tends to output a line of what
% changed, a line of eight 1s and then another line of what changed
% (colloquially referred to as the 0-1-0 behavior) in quick succession, I
% leveraged that to get a pretty close idea of when a beambreak really
% happens
    if ~exist('threshold','var')
        %IMPORTANT
        %This detects a gap in time by estimating around 10 missed
        %samples... I found this value by finding the median time between 
        % two datapoints (intersample time)
        threshold = 200; 
    end

    tm = specRBB.UTC;
    timediff = milliseconds(diff(tm));
 
    timeSkips = timediff > threshold; % Identify time skips greater than 1 second
    breaks = find(timeSkips); % Find indices of breaks
        
        
    
    % looking through each slice, and consolidating it into a single row
    sltime = NaT;
    sltime.TimeZone = "UTC";
    breakdat = zeros(length(breaks)+1,8);
    for i = 1:length(breaks)+1
        if i == 1 % at the beginning
            slice = specRBB(1:breaks(i),:);
        elseif i == length(breaks) + 1 % at the end
            slice = specRBB(breaks(i-1)+1:end,:);
        else
            slice = specRBB(breaks(i-1)+1:breaks(i),:);
        end
        sltime(i,1) = slice{1,"UTC"};
        slice = slice{:,["EIO0","EIO1","EIO2","EIO3","EIO4","EIO5","EIO6","EIO7"]};
        breakdat(i,:) = any(slice == 0, 1);
    end
    
    timetab = timetable(sltime,breakdat);
    timetab = splitvars(timetab);
    timetab.Properties.VariableNames = cellstr(["EIO0","EIO1","EIO2","EIO3","EIO4","EIO5","EIO6","EIO7"]);

    % Binning the damn thing now
    % binTab = table();
    % beamBreakNames = {"EIO0","EIO1","EIO2","EIO3","EIO4","EIO5","EIO6","EIO7"};
    % for i = 1:length(beamBreakNames)
    %     binnedTemp = binByDatetime(sltime,breakdat(:,i),hours(1));
    %     binTab = [binTab table(binnedTemp.data,'VariableNames',beamBreakNames{i})];
    % end
    % 
    % binTab = [table(binnedTemp.t,'VariableNames',"Time") binTab];
end