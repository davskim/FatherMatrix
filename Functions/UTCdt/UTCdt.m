function [dtUTC] = UTCdt(str)
%UTCDT This is a function that makes a datetime in UTC
%   Just insert the datetime as 'MMddyyyy_HHmmssSSS'
%   I made this because it's so annoying to make a new datetime...

 dtUTC = datetime(str,"InputFormat","MMddyyyy_HHmmssSSS","TimeZone","UTC");
end