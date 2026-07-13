% PlotBadCleanWheelAnalog.m
% Plot raw running wheel analog data against a cleaned trace.
%
% Cleaning rule: any analog value above badThreshold is treated as bad and
% replaced with NaN in the cleaned trace.

clearvars;

%% Settings
scriptFolder = fileparts(mfilename("fullpath"));
dataSource = "testWheel";       % "testWheel" or "consolidatedMat"
ratIndex = 1;                   % Used only when dataSource is "consolidatedMat"
badThreshold = 5;
maxPointsToPlot = 200000;       % Keeps very large files responsive
sampleRange = [];               % Example: 30000000:40000000. Leave [] for automatic range.
saveFigure = true;
outputFolder = "Figures";

%% Load analog data
switch dataSource
    case "testWheel"
        loaded = load(fullfile(scriptFolder, "Functions", "FindBadRunningWheelDat", "testWheel2.mat"));
        analogDat = loaded.testWheel;
        plotTitle = "Test wheel analog data";
        xLabelText = "Sample";
        xVals = (1:numel(analogDat)).';

    case "consolidatedMat"
        loaded = load(fullfile(scriptFolder, "consolAllTablesAllRats.mat"), "consolTablesAllRats");
        thisTable = loaded.consolTablesAllRats{ratIndex};

        if ~ismember("WheelAnalog", thisTable.Properties.VariableNames)
            error("Rat table %d does not contain a WheelAnalog column.", ratIndex);
        end

        analogDat = thisTable.WheelAnalog;
        plotTitle = sprintf("Rat %d wheel analog data", ratIndex);

        if ismember("UTC", thisTable.Properties.VariableNames)
            xVals = thisTable.UTC;
            xLabelText = "Time";
        else
            xVals = (1:numel(analogDat)).';
            xLabelText = "Sample";
        end

    otherwise
        error('Unknown dataSource "%s". Use "testWheel" or "consolidatedMat".', dataSource);
end

analogDat = analogDat(:);
xVals = xVals(:);

%% Find bad values in the full trace and restrict plotted range
fullBadDatLog = analogDat > badThreshold;

if isempty(sampleRange)
    if any(fullBadDatLog)
        firstBadSample = find(fullBadDatLog, 1, "first");
        firstSample = max(1, firstBadSample - floor(maxPointsToPlot / 3));
        lastSample = min(numel(analogDat), firstSample + maxPointsToPlot - 1);
        sampleRange = firstSample:lastSample;
    else
        nToPlot = min(numel(analogDat), maxPointsToPlot);
        sampleRange = 1:nToPlot;
    end
end

sampleRange = sampleRange(sampleRange >= 1 & sampleRange <= numel(analogDat));
if isempty(sampleRange)
    error("sampleRange does not overlap the analog data.");
end

plotX = xVals(sampleRange);
rawPlot = analogDat(sampleRange);

%% Clean bad values
badDatLog = rawPlot > badThreshold;
badDat = rawPlot(badDatLog);
cleanedDat = rawPlot;
cleanedDat(badDatLog) = NaN;

%% Plot raw, bad, and cleaned data
figure("Color", "w", "Name", "Bad vs cleaned wheel analog data");

subplot(2, 1, 1);
hRaw = plot(plotX, rawPlot, "Color", [0.15 0.15 0.15]);
hold on;
hBad = plot(plotX(badDatLog), badDat, "ro", "MarkerSize", 3);
hThreshold = yline(badThreshold, "--r", sprintf("Threshold = %.2f", badThreshold));
grid on;
title(plotTitle + " - raw with bad samples marked");
ylabel("Analog value");
if any(badDatLog)
    legend([hRaw, hBad, hThreshold], "Raw analog", "Bad samples", "Threshold", "Location", "best");
else
    legend([hRaw, hThreshold], "Raw analog", "Threshold", "Location", "best");
end

subplot(2, 1, 2);
hClean = plot(plotX, cleanedDat, "b");
hold on;
hThresholdClean = yline(badThreshold, "--r", sprintf("Threshold = %.2f", badThreshold));
grid on;
title("Cleaned data: values above threshold replaced with NaN");
xlabel(xLabelText);
ylabel("Analog value");
legend([hClean, hThresholdClean], "Cleaned analog", "Threshold", "Location", "best");

badPercent = 100 * nnz(badDatLog) / numel(rawPlot);
fprintf("Plotted %d samples.\n", numel(rawPlot));
fprintf("Bad samples above %.2f: %d (%.3f%%).\n", badThreshold, nnz(badDatLog), badPercent);
fprintf("Bad samples above %.2f in full trace: %d.\n", badThreshold, nnz(fullBadDatLog));

%% Save figure
if saveFigure
    outputFolderPath = fullfile(scriptFolder, outputFolder);
    if ~exist(outputFolderPath, "dir")
        mkdir(outputFolderPath);
    end

    outputPath = fullfile(outputFolderPath, "bad_vs_cleaned_wheel_analog.png");
    set(findall(gcf, "Type", "AxesToolbar"), "Visible", "off");
    exportgraphics(gcf, outputPath, "Resolution", 200);
    fprintf("Saved figure: %s\n", outputPath);
end
