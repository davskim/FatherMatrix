function [logics] = RestrictBasedOnTime(beginTime,endTime,dataTime)
%RESTRICTBASEDONTIME returns logical vector based on a time frame
%   beginTime: a datetime that determines where you want the data to start
%   endTime: a datetime that determines where you want the data to end
%   dataTime: a datetime vector that has all the time data 

logics = dataTime > beginTime & dataTime < endTime;


end