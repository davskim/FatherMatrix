function [fullpath,allnames] = MBBGetLabjack(pat)
%MBBGETLABJACK Takes in a path. Looks in the path for any string that has
% output_file_s in it and determines that it is a labjack digital file
%   Detailed explanation goes here
allfiles = dir(pat);
wantfiles = allfiles(contains({allfiles.name},'out_file_s'));
fullpath = fullfile(pat, {wantfiles.name});
allnames = {wantfiles.name};
end