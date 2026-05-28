

function [nPulses, starts, ends] = countSquarePulses(x, varargin)
% countSquarePulses  Count square pulses in a 1-D signal
%
%   [nPulses, starts, ends] = countSquarePulses(x)
%   [nPulses, starts, ends] = countSquarePulses(x, 'HighThresh',H, 'LowThresh',L, ...
%                                               'MinPulseSamples',M)
%
% Inputs:
%   x              - vector signal (row or column)
% Optional name-value:
%   'HighThresh'   - threshold to declare signal HIGH (default: mid = (max+min)/2)
%   'LowThresh'    - threshold to declare signal LOW  (default: mid)
%   'MinPulseSamples' - ignore pulses shorter than this (default: 1)
%
% Outputs:
%   nPulses - number of detected pulses
%   starts  - indices where pulses start (rising edge)
%   ends    - indices where pulses end (falling edge)

    x = x(:);                               % ensure column
    p = inputParser;
    addParameter(p,'HighThresh',[],@isnumeric);
    addParameter(p,'LowThresh',[],@isnumeric);
    addParameter(p,'MinPulseSamples',1,@(v) isnumeric(v) && v>=0);
    parse(p,varargin{:});
    H = p.Results.HighThresh;
    L = p.Results.LowThresh;
    minLen = round(p.Results.MinPulseSamples);
    
    if isempty(H) || isempty(L)
        xmin = min(x);
        xmax = max(x);
        mid = (xmin + xmax)/2;
        if isempty(H), H = mid; end
        if isempty(L), L = mid; end
    end
    
    % Ensure hysteresis: H > L. If equal, small gap
    if H <= L
        d = max(abs(xmax - xmin), eps);
        H = mid + 0.01*d;
        L = mid - 0.01*d;
    end
    
    state = 0;   % 0 = LOW, 1 = HIGH
    starts = [];
    ends = [];
    startIdx = 0;
    
    for k = 1:numel(x)
        if state == 0 
            if x(k) >= H
                state = 1;
                startIdx = k;
            end
        else % state == 1
            if x(k) <= L
                state = 0;
                % record pulse from startIdx to k-1
                if k-1 - startIdx + 1 >= minLen
                    starts(end+1,1) = startIdx; %#ok<AGROW>
                    ends(end+1,1)   = k-1; %#ok<AGROW>
                end
                startIdx = 0;
            end
        end
    end
    
    % If signal ends while HIGH, close pulse at final sample
    if state == 1 && startIdx > 0
        if numel(x) - startIdx + 1 >= minLen
            starts(end+1,1) = startIdx; %#ok<AGROW>
            ends(end+1,1)   = numel(x); %#ok<AGROW>
        end
    end
    
    nPulses = numel(starts);

end
