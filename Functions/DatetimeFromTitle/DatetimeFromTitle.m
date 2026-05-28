function dt = DatetimeFromTitle(s)
% DatetimeFromTitle  Extract a datetime from a string using heuristics.
%   This is quite frankly a crazy important yet stupidly brute forced way
%   to do a seemingly simple task... 
%   dt = DatetimeFromTitle(s) returns a scalar datetime (or [] if none).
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