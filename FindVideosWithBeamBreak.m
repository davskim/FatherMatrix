curpath = cd;

if exist('consolTablesAllRats','var')
    loadTabs = questdlg("You already have raw dat loaded in. Use these?");
else
    loadTabs = 'No';
end

if ~strcmp(loadTabs,'Yes')
    [filename, pathname] = uigetfile('*.csv', 'Select CSVs of the RAW Data',"MultiSelect","on");
    if isequal(filename,0)
        disp('User canceled');
        error('Select CSVs')
    else
        fullpath = fullfile(pathname, filename);
    end
    
    maxboxes = 1;
    
    % Ask if it's all the videos
    res = 'Yes';
    while strcmp(res, 'Yes')
        res = questdlg("Do you have more data to add from other cohorts or boxes?");
        
        if strcmp(res, 'Yes')
            [tempfilename, temppathname] = uigetfile('*.csv', 'Select Video files',"MultiSelect","on");
            maxboxes = maxboxes + 1;
            if isequal(tempfilename,0)
            else
                fullpath = [fullpath fullfile(temppathname, tempfilename)];
            end  
        else
            
        end
    
    end
    
    
    % Finding name root
    % Extract the base names of the selected files for further processing
    guess = longestCommonPrefix(fullpath);
    rtnam = inputdlg("Box Root Name","What is the system prefix?",1,guess);
    
    
    % TODO: CHANGE RBB0 THING!!! WILL NOT WORK FOR MBBs OR DOUBLE DIGITS
    maxboxes = inputdlg("Max box number","How many BBs are to be analyzed?",1,string(num2str(maxboxes)));
    maxboxes = str2num(maxboxes{1});
    j = 1;
    k = 1;
    RBBdirs = {};
    while k <= maxboxes
        logics = cellfun(@(name) contains(name, [rtnam{1},'0',num2str(j)]) | contains(name,[rtnam{1},num2str(j)]),fullpath);
        if any(logics)
            RBBdirs{1,k} = fullpath(logics);
            RBBdirs{2,k} = j;
            k = k+1;
        end
        j = j+1;
    end



    % Asking user to find the file
    res = questdlg("Do you have a consolAllTablesRats.mat? If not, one will be made and saved in current directory.");
    
    if strcmp(res, 'Yes')
        [filename, pathname] = uigetfile('*.mat', 'Select consolAllTablesAllRats.mat',"MultiSelect","off");
        if isequal(filename,0)
            disp('User canceled');
        else
            fullpath = fullfile(pathname, filename);
            load(fullpath);  
        end  
    else
        % if user didn't choose a consol file, then you try to find one
        consolTablesAllRats = {};
        if ~exist('consolAllTablesAllRats.mat','file')
            rbbStageBar = waitbar(0,'Loading RBB');
            for i = 1:size(RBBdirs,2)
                specRBB = RBBdirs{1,i};
                specRBBnum = RBBdirs{2,i};

                consolidatedTable = table();
                waitbar(i/size(RBBdirs,2),rbbStageBar,['Loading RBB',specRBBnum]);
        
                singRBBbar = waitbar(0,'');
                for j = 1:length(specRBB)
                    [~,name,ext] = fileparts(specRBB{j});
                    waitbar((j-.5)/length(specRBB),singRBBbar,['Loading ',name,ext]);
                    pause(.2)
                    consolidatedTable = [consolidatedTable; readtable(specRBB{j})];
                end
                close(singRBBbar);
                consolTablesAllRats{i} = consolidatedTable;
            end
            close(rbbStageBar)
            save('consolAllTablesAllRats.mat',"consolTablesAllRats",'-v7.3');
        else
            res = questdlg("Oh! Preprocessed data found. Load this for analysis?");
            if strcmp(res,'Yes')
            load("consolAllTablesAllRats.mat")
            else
                error('Stopping analysis')
            end
        end
    
    end
end

% Adding helpful metadata like UTC
added = false;
for i = 1:length(consolTablesAllRats)
    if ~ismember("UTC",consolTablesAllRats{i}.Properties.VariableNames)
        if ismember('POSIX',consolTablesAllRats{i}.Properties.VariableNames)
            timevec = consolTablesAllRats{i}.POSIX / 1e6;
        elseif ismember("computerTime",consolTablesAllRats{i}.Properties.VariableNames)
            timevec = consolTablesAllRats{i}.computerTime / 1e3;
        end

        UTC = datetime(timevec,"ConvertFrom","posixtime", ...
                'Format','dd-MMM-uuuu HH:mm:ss','TimeZone','UTC');
        consolTablesAllRats{i} = [array2table(UTC) consolTablesAllRats{i}];
        added = true;
    end
end

if added
    save('consolAllTablesAllRats.mat',"consolTablesAllRats",'-v7.3');
end

%% Finding videos
curpath = cd;
loadVids = '';
if exist('vRBBdirs','var')
    loadVids = questdlg("You already have videos loaded in. Use these?");
end

if ~strcmp(loadVids,'Yes')
    [vfilename, vpathname] = uigetfile('*.mp4', 'Select Video files',"MultiSelect","on");
    if isequal(vfilename,0)
        disp('User canceled');
        error('Select Videos')
    else
        vfullpath = fullfile(vpathname, vfilename);
    end
    
    % Ask if it's all the videos
    res = 'Yes';
    while strcmp(res, 'Yes')
        res = questdlg("Do you have more videos to add from other cohorts?");
        
        if strcmp(res, 'Yes')
            [tempfilename, temppathname] = uigetfile('*.mp4', 'Select Video files',"MultiSelect","on");
            if isequal(tempfilename,0)
            else
                vfullpath = [vfullpath fullfile(temppathname, tempfilename)];
            end  
        else
    
        end
    
    end
    
    
    % Sorting Videos Chronologically
    [~,tempNames,~] = fileparts(vfullpath(1,:));
    filetimes = cellfun(@DatetimeFromTitle,tempNames,"UniformOutput",false)';
    filetimes = [filetimes{:}];
    [~,permutatrix] = sort(filetimes);
    vfullpath = vfullpath(:,permutatrix);
    
    
    
    % Okay, now I have to go through and assume that each file has a Timers.txt
    % file of the same name
    for i = 1:length(vfullpath)
        [cpathname,basename,~] = fileparts(vfullpath{1,i});
        
        % Load the corresponding Timers.txt file
        timerFile = fullfile(cpathname, [basename, '_Timers.txt']);
        if exist(timerFile, 'file')
            % timerData = readtable(timerFile); % Process timerData as needed
            % framet = datetime(timerData.Timestamp, 'InputFormat', 'yyyy-MM-dd_HH-mm-ss.SSS');
            vfullpath{2,i} = timerFile;
        else
            warning('Timer file not found for %s', basename);
            vfullpath{2,i} = [];
        end
    end
    
    for i = 1:maxboxes
        logics = cellfun(@(name) contains(name, [rtnam{1},'0',num2str(i)]) | contains(name,[rtnam{1},num2str(i)]),vfullpath(1,:));
        vRBBdirs{i} = vfullpath(:,logics);
    end
end

%%
% MBB Beambreak probing with a simultaneous view of beambreak
c = comp1;
uiwait(c.Parent);
disp('Lets go!')
timofint = datetime(probeTime,'InputFormat','MMM-dd-yyyy HH:mm:ss.SSS','TimeZone',"UTC");
index = find(RBBdirs{2,:} == whichBB);
beamofint = consolTablesAllRats{index};
findVideoCrossRefBeamBreak(vRBBdirs{index},timofint,frames2get,beamofint);






function [starttime] = TimePick(start,endd)
fig = uifigure('Position',[340 400 415 300],'Name',"Choose the time to display!");
    uilabel(fig,'Text',"Analysis Window Start Time",'Position',[45,220,150,22]);
    uilabel(fig,'Text',"Analysis Window End Time",'Position',[250,220,150,22]);

    d = uidatepicker(fig,'DisplayFormat','MM-dd-yyyy',...
    'Position',[45 190 150 22],...
    'Value',start);
    f = uidatepicker(fig,'DisplayFormat','MM-dd-yyyy',...
    'Position',[250 190 150 22],...
    'Value',endd);

    uibutton(fig,'Text','OK','Position',[100 20 100 30],...
       'ButtonPushedFcn',@(btn,event) onOK() );
    %Basically, when the uibutton is pushed, it shoves the arguments
    % btn,event into whatever the hell the function is... since onOK has no
    %arguments, it just gets tossed... You always need to pass in two
    %arguments though, so I just defaulted to btn and event... Otherwise,
    %the uibutton function doesn't know where to toss the arguments, and
    %you get errors...
    
    
    dt = {};
    uiwait(fig);
    starttime = dt{1};  % Capture the start time from the date picker
    endtime = dt{2};    % Capture the end time from the date picker

    function onOK()
            dt{1} = d.Value;     % capture selected datetime
            dt{2} = f.Value;
            uiresume(fig);    % resume execution of pickDate
            delete(fig);      % close dialog
    end
end




function findVideoCrossRefBeamBreak(vRBBs,frame2find,frames2get,beamofint)
    [frames, framet] = findVideofromDatetime(vRBBs,frame2find,frames2get,0);
    logs = beamofint.UTC >= framet(1) & beamofint.UTC <= framet(end); 
    timeresbeams = beamofint(logs,:);
    
    hasBeBr = any(table2array(timeresbeams(:,3:end)) == 0,2);
    bbTimes = timeresbeams.UTC(hasBeBr);
    
    framewBB = logical(zeros(length(framet),1));
    for i = 1:length(bbTimes)
        low = 1;
        high = length(framet);
        while low < high
            mid = round((high+low) / 2);
            if framet(mid) > bbTimes(i) 
                high = mid-1;
            else
                low = mid;
            end
        end
        
        % Before this, it always assumes the closest point BEFORE the query
        % point is the closest, but that's not always true!
        % final comparison to find closest point! 
        if bbTimes(i) - framet(low) > framet(low+1) - bbTimes(i) 
            low = low + 1;
        end

        framewBB(low) = true;
    end
    
    % figure;
    % plot(timeresbeams.UTC,hasBeBr,'o');
    % hold on;
    % plot(framet,ones(length(framet),1),'o');
    % plot(framet(framewBB),1.2* ones(1,length(framet(framewBB))),'o')
    % ylim([-.2 2])

    f = figure;
    while ishandle(f)
        for i = 1:size(frames,4) % gets framenum
            subplot(1,20,1:19);
            imagesc(frames(:,:,1,i));
            colormap("gray");
            drawnow;
            
            subplot(1,20,20);
            imagesc(framewBB(i));
            drawnow;
        end
    end


    disp("lol")


end


% Using FFMPEG 
function frames = ffmpeg_frames_from_index(videoPath, idx0, numFrames)
    % idx0: 0-based starting frame index
    % numFrames: number of consecutive frames to extract
    
    if nargin < 3
        numFrames = 30;
    end
    
    tmpDir = tempname;
    mkdir(tmpDir);
    
    idxEnd = idx0 + numFrames - 1;
    
    cmd = sprintf([ ...
        'ffmpeg -hide_banner -loglevel error -i "%s" ' ...
        '-vf "select=between(n\\,%d\\,%d)" -vsync vfr ' ...
        '"%s/frame_%%04d.png"' ], ...
        videoPath, idx0, idxEnd, tmpDir);
    
    st = system(cmd);
    if st ~= 0
        rmdir(tmpDir,'s');
        error("FFmpeg failed extracting frames.");
    end
    
    files = dir(fullfile(tmpDir, 'frame_*.png'));
    if numel(files) ~= numFrames
        warning("Expected %d frames, got %d.", numFrames, numel(files));
    end
    
    for i = 1:numel(files)
        img = imread(fullfile(files(i).folder, files(i).name));
        if i == 1
            [H,W,C] = size(img);
            frames = zeros(H,W,C,numel(files), 'uint8');
        end
        frames(:,:,:,i) = img;
    end
    
    rmdir(tmpDir,'s');
end





% Get video frames from timestamp
% Basically exactly what it sounds like... 
% I think you'll have to start with something like vRBBs, which is luckily
% fairly straightforward to have...
% Find where this belongs
function [frames, frametimes] = findVideofromDatetime(vRBBs,frame2find,frames2get,playvid)    
    % Which vRBB?
    % testvRBB = vRBBdirs{1};

    if ~exist('playvid','var')
        playvid = true;
    end
    
    % Setting up the search tree
    low = 1;
    high = length(vRBBs);
    
    % Check if it's within bounds first
    [~,lownam,~] = fileparts(vRBBs{1,low});
    lowdt = DatetimeFromTitle(lownam);
    
    [~,highnam,~] = fileparts(vRBBs{1,high});
    highdt = DatetimeFromTitle(highnam);
    
    if frame2find < lowdt
        error("Time outside of bounds")
    elseif frame2find > highdt
        warning("Time might be outside of bounds")
    end
    
    while low < high
        % Get the names of the guesses
        mid = ceil((low + high + 1)/2);
        [~,nam,~] = fileparts(vRBBs{1,mid});
    
        % Calculate the datetimes of guess
        dt = DatetimeFromTitle(nam);
        
        % Find the midpoint and date
        if frame2find > dt
            low = mid;
        else
            high = mid - 1;
        end
     
    end
    
    specVideoPath = vRBBs{1,low};
    if ~isempty(vRBBs{2,low})
        specVideoFrames = readtable(vRBBs{2,low});
    
        % Now read the timer file that is associated with the videofile and find
        % the closest frame that this happens!
        framet = [];
        if ismember({'Timestamp'},specVideoFrames.Properties.VariableNames)
            framet = datetime(specVideoFrames.Timestamp, 'InputFormat', 'yyyy-MM-dd_HH-mm-ss.SSS','TimeZone',"UTC");
        else
            mon = specVideoFrames.(3);
            dy = specVideoFrames.(4);
            tm = specVideoFrames.(5);
            yr = yearFromTitle(name);
            
            dateText = strcat(mon, {' '}, string(dy), {' '}, string(yr), {' '}, string(tm));
            framet = datetime(dateText, 'InputFormat', 'MMM dd yyyy HH:mm:ss.SSS','TimeZone',"UTC");
        end

    else % What to do when you don't have a timer file

        v = VideoReader(specVideoPath);
        dr = v.Duration;
        numFrames = estimateFrames(specVideoPath);
        steps = seconds(linspace(0,dr,numFrames)');
        
        [~,specnam,~] = fileparts(specVideoPath);
        dt = DatetimeFromTitle(specnam);

        framet = dt+steps;
    end




    % Another binary search tree
    low = 1;
    high = length(framet);
    
    % Check if it's within bounds first
    lowdt = framet(low);
    highdt = framet(high);
    if frame2find < lowdt
        error("Time outside of bounds")
    elseif frame2find > highdt
        error("Time outside of bounds")
    end
    
    while low < high
        % Get the names of the guesses
        mid = ceil((low + high + 1)/2);
       
        % Find the midpoint and date
        if frame2find > framet(mid)
            low = mid;
        else
            high = mid - 1;
        end
     
    end
    

    startIdx = low - 1;                  % first frame you want
    frames = ffmpeg_frames_from_index(specVideoPath, startIdx, frames2get);
    frametimes = framet(startIdx+1:startIdx + frames2get);

    % Old method. Slow as shit
    % % % % Finally, load in the video frames
    % % % v = VideoReader(specVideoPath);
    % % % startIdx = low;                  % first frame you want
    % % % endIdx   = startIdx + frames2get - 1;    % 30 frames total
    % % % 
    % % % % If you don't know total frames, allow Inf to clamp to end
    % % % total = floor(v.Duration * v.FrameRate);
    % % % 
    % % % endIdx = min(endIdx, total);
    % % % 
    % % % frames = read(v, [startIdx endIdx]);   % m x n x p x N array of uint8
    




    % Play the video!

    if playvid
        f = figure;
        while ishandle(f)
            for i = 1:size(frames,4)
                imagesc(frames(:,:,1,i));
                colormap("gray");
                drawnow;
            end
        end
    end

end






% UI to select the dates
function [starttime,endtime] = mydateapp(start,endd)
fig = uifigure('Position',[340 400 415 300],'Name',"Choose the timeframe to analyze");
    uilabel(fig,'Text',"Analysis Window Start Time",'Position',[45,220,150,22]);
    uilabel(fig,'Text',"Analysis Window End Time",'Position',[250,220,150,22]);

    d = uidatepicker(fig,'DisplayFormat','MM-dd-yyyy',...
    'Position',[45 190 150 22],...
    'Value',start);
    f = uidatepicker(fig,'DisplayFormat','MM-dd-yyyy',...
    'Position',[250 190 150 22],...
    'Value',endd);

    uibutton(fig,'Text','OK','Position',[100 20 100 30],...
       'ButtonPushedFcn',@(btn,event) onOK() );
    %Basically, when the uibutton is pushed, it shoves the arguments
    % btn,event into whatever the hell the function is... since onOK has no
    %arguments, it just gets tossed... You always need to pass in two
    %arguments though, so I just defaulted to btn and event... Otherwise,
    %the uibutton function doesn't know where to toss the arguments, and
    %you get errors...
    
    
    dt = {};
    uiwait(fig);
    starttime = dt{1};  % Capture the start time from the date picker
    endtime = dt{2};    % Capture the end time from the date picker

    function onOK()
            dt{1} = d.Value;     % capture selected datetime
            dt{2} = f.Value;
            uiresume(fig);    % resume execution of pickDate
            delete(fig);      % close dialog
    end
end





function movement_values = calculate_wheel_movement_wrap(wheel_voltages, voltage_max, voltage_threshold)

    if ~isnumeric(wheel_voltages)
        error("Input 'wheel_voltages' must be a numeric vector.");
    end

    n = length(wheel_voltages);
    if n < 2
        movement_values = zeros(size(wheel_voltages));
        return
    end

    movement_values = zeros(size(wheel_voltages));
    movement_values(1) = 0;  % No movement at first sample

    for i = 2:n
        movement_values(i) = calculate_single_step_movement( ...
            wheel_voltages(i-1), ...
            wheel_voltages(i), ...
            voltage_max, ...
            voltage_threshold);
    end
end


function movement = calculate_single_step_movement( ...
    v1, v2, v_max, v_threshold)

    if isnan(v1) || isnan(v2)
        movement = 0;
        return
    end

    dist_simple = abs(v1 - v2);
    dist_wrap = v_max - max(v1, v2) + min(v1, v2);
    dist_actual = min(dist_simple, dist_wrap);

    if dist_actual <= v_threshold
        movement = 0;
    else
        movement = dist_actual;
    end
end




% Using a binary search tree to find the box root (whether it be RBB or MBB
% or whaterver the hell). Copilot came up with this, and it's... admittedly
% quite good...
function prefix = longestCommonPrefix(strs)
    % longestCommonPrefix  Return longest left-to-right common substring
    %   prefix = longestCommonPrefix(strs) accepts a string array or cellstr
    %   and returns the longest common prefix as a string scalar. Returns ""
    %   when there is no common prefix or input is empty.
    
    if isempty(strs)
        prefix = string("");
        return
    end
    
    % Normalize to string array
    S = string(strs(:));        % column vector of strings
    % If any element is missing ("" or <missing>), treat as empty
    S(ismissing(S)) = string("");
    
    % start with the first string
    s0 = S(1);
    if s0 == ""
        prefix = string("");
        return
    end
    
    n = strlength(s0);
    low = 0;
    high = n;
    
    % Use binary search on prefix length for efficiency
    while low < high
        mid = ceil((low + high + 1)/2);
        candidate = extractBetween(s0,1,mid);
        if all(startsWith(S, candidate))
            low = mid;
        else
            high = mid - 1;
        end
    end
    
    prefix = extractBetween(s0,1,low);
end


% Needs 
% time, which is the datetime vector
% data, which is the data that you want to bin. SAME size as datetime
% bintype, which is a duration variable like minutes(15) or hours(1) for hourly
function [bindata] = binByDatetime(t,data,bintype)
    % Example data
    % Make timetable
    TT = timetable(t, data);
    
    bindata  = retime(TT, 'regular', @sum,'TimeStep',bintype); % 15-minute bins
end


% Hopefully this still fucking works...
function [yr] = yearFromTitle(name)
    Tmark = regexp(name, '(?<=_T)\d{4}', 'match');     
    yr = str2num(Tmark{1});
end

% Revamped this... Datetime loading functions are actually quite nice...
function [dt] = DatetimeFromTitleOLD(name)

    Tmark1 = regexp(name, '(?<=_T)\d{8}', 'match'); % Find date
    Tmark2 = regexp(name, '(?<=-)\d{9}','match'); % Find time
    
    dateText = strcat(Tmark1{1}, {' '}, Tmark2{1});
    dt = datetime(dateText, 'InputFormat', 'yyyyMMdd HHmmssSSS','TimeZone',"UTC");
end


% Visualizing the timegaps
function visTimeGaps(allRats)
    figure;
    hold on;
    for i = 1:length(allRats)
        % Making a patch cell that can quickly visualize some empty data...
        timePatch = {};
        
        specRBB = allRats{i};
        tm = specRBB;
        timediff = diff(tm);
    
        %IMPORTANT
        %This detects a gap in time by estimating 10 missed samples... It does
        %this by finding the median time between two datapoints (intersample time)
        threshold = median(timediff) * 10; 
    
        timeSkips = timediff > threshold; % Identify time skips greater than 1 second
        breaks = find(timeSkips); % Find indices of breaks
        
        if ~isempty(breaks)
            for j = 1:length(breaks)+1
                if j == 1
                    timePatch{j} = [tm(1) ; tm(breaks(j))];
                elseif j == length(breaks)+1
                    timePatch{j} = [tm(breaks(j-1)+1) ; tm(end)];
                else
                    timePatch{j} = [tm(breaks(j-1)+1) ; tm(breaks(j))];
                end
            end
        else
            % There are no timegaps. timePatch should be from beginning to end
            timePatch{1} = [tm(1),tm(end)];
        end
    
    
        % Visualize the time gaps detected
        for j = 1:length(timePatch)
            dtTP = timePatch{j};
            plot(dtTP, [1; 1]*i, 'LineWidth', 5, 'Color',"g"); % Plot each time patch
        end
        xlabel('Time');
        ylabel('Data Presence');
        title('Time Gaps in Data');
        ylim([0 length(allRats)]);
        %xlim(datetime([experimentStart,experimentEnd]));
    end
    hold off;
end

function dt = DatetimeFromTitle(s)
% extractDatetime  Extract a datetime from a string using heuristics.
%   dt = extractDatetime(s) returns a scalar datetime (or [] if none).
%   Accepts char or string scalar. Tries multiple regex patterns and
%   InputFormat strings to robustly parse common filename timestamps.

if isempty(s)
    dt = [];
    return
end
s = char(s);

% Candidate regex patterns with corresponding matlab datetime input formats.
% Order matters: more specific (with ms) first.
candidates = { ...
    '(\d{4}-\d{2}-\d{2}\s+\d{2}[-:]\d{2}[-:]\d{2}[-:]\d{1,3})', ...
      {'yyyy-MM-dd HH-mm-ss-SSS', 'yyyy-MM-dd HH:mm:ss.SSS', 'yyyy-MM-dd HH:mm:ss'}; ...
    '(\d{8}[-]\d{6}\d{1,3})', ...
      {'yyyyMMdd-HHmmssSSS','yyyyMMdd-HHmmss'}; ...
    '(\d{8}[_-]?\d{6})', ...
      {'yyyyMMdd_HHmmss','yyyyMMdd-HHmmss','yyyyMMddHHmmss'}; ...
    '(\d{4}-\d{2}-\d{2})', ...
      {'yyyy-MM-dd'}; ...
    '(\d{2}[-]\d{2}[-]\d{4})', ...
      {'dd-MM-yyyy','MM-dd-yyyy'}; ...
    '(\d{8})', ...
      {'yyyyMMdd'}; ...
    '(\d{4}\d{2}\d{2}\d{2}\d{2}\d{2})', ...
      {'yyyyMMddHHmmss'}; ...
    };

% Try each candidate: extract substrings, then try parse formats.
dt = [];
for i = 1:size(candidates,1)
    pat = candidates{i,1};
    formats = candidates{i,2};
    tokens = regexp(s, pat, 'tokens', 'once');
    if isempty(tokens)
        continue
    end
    token = tokens{1};
    for f = formats
        fmt = f{1};
        try
            % some formats use '.' vs '-' separators; try both tolerant forms
            % Use 'InputFormat' to avoid locale guessing
            t = datetime(token, 'InputFormat', fmt, 'Locale', 'en_US','TimeZone','UTC');
            % If successful and not NaT, return it (assume local timezone)
            if ~isnat(t)
                dt = t;
                return
            end
        catch
            % try small normalization: replace '-' between time parts with ':' or '.' as appropriate
            norm = token;
            norm = regexprep(norm, '(\d{2})-(\d{2})-(\d{2})$', '$1:$2:$3'); % last 3 groups -> colons
            try
                t = datetime(norm, 'InputFormat', fmt, 'Locale', 'en_US','TimeZone','UTC');
                if ~isnat(t)
                    dt = t;
                    return
                end
            catch
                % ignore
            end
        end
    end
end

% Final fallback: try to let datetime guess common formats directly
try
    t = datetime(regexprep(s, '[^0-9\-\:\s]', ' '),'InputFormat', '','TimeZone','UTC');
    if ~isnat(t)
        dt = t;
    end
catch
    dt = [];
end
end



function frameCount = estimateFrames(videoPath)
    % v = VideoReader(videoPath);
    % fr = v.FrameRate; % FrameRate
    % dur = v.Duration; % Duration in Seconds
    % 
    % estimFrameCount = fr*dur;
    
    cmd = ['ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of default=nk=1:nw=1 "', videoPath, '"']; 
    [~,out] = system(cmd);
    frameCount = str2num(out);
end