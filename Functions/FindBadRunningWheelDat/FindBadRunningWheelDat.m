function [badDatlog,badDat] = FindBadRunningWheelDat(analogDat)
%FINDBADRUNNINWHEELDAT Summary of this function goes here
%   Detailed explanation goes here


    % I really really want to make it so that it can automatically detect the
    % max and mins... Like... Locally... And then I NEED to have it be a user
    % defined thing to select the threshold since all wheels have different
    % amounts of jitter...
        
        
    % Converting it to integers to see easily if something is bad data
    conv = floor(analogDat);
    
    vRange = unique(conv);

    % Anything that is 6 or higher is bad data... This will be the same for
    % all boxes (for the forseeable future anyway...)
    badDatlog = (conv >= 6 & conv <= max(vRange));
    badDat = analogDat(badDatlog);
        
        
end