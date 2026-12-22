classdef project < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure         matlab.ui.Figure
        TitleLabel       matlab.ui.control.Label
        InputPanel       matlab.ui.container.Panel
        UploadButton     matlab.ui.control.Button
        FileInfoLabel    matlab.ui.control.Label
        PlayInputButton  matlab.ui.control.Button
        GoalPanel        matlab.ui.container.Panel
        GoalButtonGroup  matlab.ui.container.ButtonGroup
        CutoffLabel      matlab.ui.control.Label
        CutoffEditField  matlab.ui.control.NumericEditField
        BitsLabel        matlab.ui.control.Label
        BitsEditField    matlab.ui.control.NumericEditField
        RunButton        matlab.ui.control.Button
        CompPanel        matlab.ui.container.Panel
        BeforeAxes       matlab.ui.control.UIAxes
        AfterAxes        matlab.ui.control.UIAxes
        CtrlPanel        matlab.ui.container.Panel
        PlayOrigButton   matlab.ui.control.Button
        PlayProcButton   matlab.ui.control.Button
        StopButton       matlab.ui.control.Button
        SaveButton       matlab.ui.control.Button
      
    end
 
    % Internal app state
    properties (Access = private)
        audioFile  char = ''
        y          double = []
        fs         double = []
        yOut       double = []
        playerOrig = []
        playerProc = []
    end

    % Component initialization and callbacks
    methods (Access = private)

        function createComponents(app)
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 50 1160 720];
            app.UIFigure.Name = 'Audio Signal Processing Studio';
            app.UIFigure.Color = [0.96 0.96 0.97];
            app.UIFigure.Theme = 'light';

            app.TitleLabel = uilabel(app.UIFigure, ...
                'Text', 'Audio Signal Processing Studio', ...
                'FontSize', 20, ...
                'FontWeight', 'bold', ...
                'Position', [25 672 520 34]);

            % 1. Audio Input & File
            app.InputPanel = uipanel(app.UIFigure, ...
                'Title', 'Audio Input & File', ...
                'FontWeight', 'bold', ...
                'BackgroundColor', [1 1 1], ...
                'Position', [25 488 350 172]);

            app.UploadButton = uibutton(app.InputPanel, 'push', ...
                'Text', 'Upload Audio', ...
                'BackgroundColor', [0.16 0.68 0.95], ...
                'FontColor', [1 1 1], ...
                'FontWeight', 'bold', ...
                'Position', [75 96 200 42], ...
                'ButtonPushedFcn', createCallbackFcn(app, @UploadButtonPushed, true));

            app.FileInfoLabel = uilabel(app.InputPanel, ...
                'Text', 'No file selected yet', ...
                'HorizontalAlignment', 'center', ...
                'FontColor', [0.4 0.4 0.4], ...
                'Position', [15 55 320 32]);

            app.PlayInputButton = uibutton(app.InputPanel, 'push', ...
                'Text', 'Play Input', ...
                'Enable', 'off', ...
                'Position', [100 14 150 32], ...
                'ButtonPushedFcn', createCallbackFcn(app, @PlayOrigButtonPushed, true));

            % 2. Select a goal (all 11 items)
            app.GoalPanel = uipanel(app.UIFigure, ...
                'Title', 'Select a goal', ...
                'FontWeight', 'bold', ...
                'BackgroundColor', [1 1 1], ...
                'Position', [25 20 350 456]);

            app.GoalButtonGroup = uibuttongroup(app.GoalPanel, ...
                'BorderType', 'none', ...
                'BackgroundColor', [1 1 1], ...
                'Position', [10 92 330 338]);

            goals = { ...
                'Show the signal', ...
                'Find the frequencies inside', ...
                'Remove noise / hiss', ...
                'Separate two mixed sounds', ...
                'Keep only low / high sounds', ...
                'Measure signal quality', ...
                'Reduce bit depth', ...
                'Add an echo', ...
                'Read a heart signal (ECG)', ...
                'Read a brain signal (EEG)', ...
                'Read a blood pressure signal' ...
            };

            for i = 1:numel(goals)
                yPos = 310 - (i - 1) * 29;
                uiradiobutton(app.GoalButtonGroup, ...
                    'Text', goals{i}, ...
                    'Position', [8 yPos 314 23]);
            end

            app.CutoffLabel = uilabel(app.GoalPanel, 'Text', 'Cutoff (Hz):', 'Position', [15 54 85 22]);
            app.CutoffEditField = uieditfield(app.GoalPanel, 'numeric', 'Value', 1500, 'Position', [102 52 80 24]);

            app.BitsLabel = uilabel(app.GoalPanel, 'Text', 'Bits:', 'Position', [198 54 35 22]);
            app.BitsEditField = uieditfield(app.GoalPanel, 'numeric', 'Value', 4, 'Position', [236 52 96 24]);

            app.RunButton = uibutton(app.GoalPanel, 'push', ...
                'Text', 'Run Processing & Plot', ...
                'Enable', 'off', ...
                'BackgroundColor', [0.10 0.55 0.35], ...
                'FontColor', [1 1 1], ...
                'FontWeight', 'bold', ...
                'Position', [15 12 320 34], ...
                'ButtonPushedFcn', createCallbackFcn(app, @RunButtonPushed, true));

            % 3. Signal Comparison
            app.CompPanel = uipanel(app.UIFigure, ...
                'Title', 'Signal Comparison', ...
                'FontWeight', 'bold', ...
                'BackgroundColor', [1 1 1], ...
                'Position', [395 86 740 574]);

            app.BeforeAxes = uiaxes(app.CompPanel, 'Position', [45 314 670 212]);
            initAxes(app.BeforeAxes, 'Before: Original Input Signal');

            app.AfterAxes = uiaxes(app.CompPanel, 'Position', [45 38 670 212]);
            initAxes(app.AfterAxes, 'After: Processed Signal');

            % 4. Controls & Export
            app.CtrlPanel = uipanel(app.UIFigure, ...
                'Title', 'Controls & Export', ...
                'FontWeight', 'bold', ...
                'BackgroundColor', [1 1 1], ...
                'Position', [395 20 740 58]);

            app.PlayOrigButton = uibutton(app.CtrlPanel, 'push', ...
                'Text', 'Play Original', 'Enable', 'off', 'Position', [16 6 140 28], ...
                'ButtonPushedFcn', createCallbackFcn(app, @PlayOrigButtonPushed, true));

            app.PlayProcButton = uibutton(app.CtrlPanel, 'push', ...
                'Text', 'Play Processed', 'Enable', 'off', 'Position', [168 6 150 28], ...
                'ButtonPushedFcn', createCallbackFcn(app, @PlayProcButtonPushed, true));

            app.StopButton = uibutton(app.CtrlPanel, 'push', ...
                'Text', 'Stop Audio', 'Enable', 'off', 'Position', [330 6 120 28], ...
                'ButtonPushedFcn', createCallbackFcn(app, @StopButtonPushed, true));

            app.SaveButton = uibutton(app.CtrlPanel, 'push', ...
                'Text', 'Save Output (.wav)', 'Enable', 'off', 'Position', [462 6 170 28], ...
                'ButtonPushedFcn', createCallbackFcn(app, @SaveButtonPushed, true));

            app.UIFigure.Visible = 'on';
        end

        function UploadButtonPushed(app, ~)
            [file, path] = uigetfile({'*.wav;*.mp3;*.m4a;*.ogg;*.csv;*.txt', 'Audio/Signal Files'}, 'Select Signal File');
            if isequal(file, 0), return; end

            fullPath = fullfile(path, file);
            [~, ~, ext] = fileparts(file);

            if any(strcmpi(ext, {'.csv', '.txt'}))
                y = readmatrix(fullPath);
                y = y(:);
                % قيمة افتراضية ذكية حسب نوع الملف أو الاختيار بدون إزعاج المستخدم
                goal = app.GoalButtonGroup.SelectedObject.Text;
                if contains(goal, 'heart', 'IgnoreCase', true) || contains(file, 'ecg', 'IgnoreCase', true)
                    fs = 360;
                elseif contains(goal, 'brain', 'IgnoreCase', true) || contains(file, 'eeg', 'IgnoreCase', true)
                    fs = 250;
                elseif contains(goal, 'blood', 'IgnoreCase', true) || contains(file, 'bp', 'IgnoreCase', true)
                    fs = 125;
                else
                    fs = 125;
                end
                app.isTabular = true;
            else
                [y, fs] = audioread(fullPath);
                if size(y, 2) > 1
                    y = mean(y, 2);
                end
                app.isTabular = false;
            end

            app.audioFile = file;
            app.y = y;
            app.fs = fs;
            app.yOut = [];

            dur = numel(y) / fs;
            app.FileInfoLabel.Text = sprintf('%s | Duration: %.2f s', file, dur);
            app.FileInfoLabel.FontColor = [0.10 0.10 0.12];

            app.PlayInputButton.Enable = 'on';
            app.PlayOrigButton.Enable = 'on';
            app.StopButton.Enable = 'on';
            app.RunButton.Enable = 'on';
            app.PlayProcButton.Enable = 'off';
            app.SaveButton.Enable = 'off';
            app.FullPlotButton.Enable = 'off';

            t = (0:numel(y)-1) / fs;
            plot(app.BeforeAxes, t, y, 'Color', [0.32 0.10 0.66]);
            styleAxes(app.BeforeAxes, ['Before: Original Signal (' file ')'], 'Time (s)', 'Amplitude');
            initAxes(app.AfterAxes, 'After: Processed Signal');
            app.ResultMsgLabel.Text = 'File loaded. Select a goal and click "Run Processing & Plot".';
        end

        function RunButtonPushed(app, ~)
            if isempty(app.y)
                uialert(app.UIFigure, 'Please upload an audio file first.', 'Missing Input');
                return;
            end

            goal = app.GoalButtonGroup.SelectedObject.Text;
            cutoff = max(20, min(app.CutoffEditField.Value, app.fs/2 - 10));
            bits = max(1, min(16, round(app.BitsEditField.Value)));

            [yOut, mode] = processGoal(app.y, app.fs, goal, cutoff, bits);
            app.yOut = yOut;
            app.PlayProcButton.Enable = 'on';
            app.SaveButton.Enable = 'on';

            if strcmp(mode, 'spectrum')
                N = numel(app.y);
                f = (0:floor(N/2)) * (app.fs / N);
                magOrig = abs(fft(app.y)) / N;
                magProc = abs(fft(yOut)) / N;

                plot(app.BeforeAxes, f, magOrig(1:numel(f)), 'Color', [0.32 0.10 0.66]);
                grid(app.BeforeAxes, 'on');
                title(app.BeforeAxes, 'Original Magnitude Spectrum');
                xlabel(app.BeforeAxes, 'Frequency (Hz)');
                ylabel(app.BeforeAxes, '|X(f)|');

                plot(app.AfterAxes, f, magProc(1:numel(f)), 'Color', [0.09 0.64 0.29]);
                grid(app.AfterAxes, 'on');
                title(app.AfterAxes, ['Processed Spectrum - ' goal]);
                xlabel(app.AfterAxes, 'Frequency (Hz)');
                ylabel(app.AfterAxes, '|Y(f)|');
            else
                t = (0:numel(app.y)-1) / app.fs;
                tOut = (0:numel(yOut)-1) / app.fs;

                plot(app.BeforeAxes, t, app.y, 'Color', [0.32 0.10 0.66]);
                grid(app.BeforeAxes, 'on');
                title(app.BeforeAxes, ['Before: ' app.audioFile]);
                xlabel(app.BeforeAxes, 'Time (s)');
                ylabel(app.BeforeAxes, 'Amplitude');

                plot(app.AfterAxes, tOut, yOut, 'Color', [0.09 0.64 0.29]);
                grid(app.AfterAxes, 'on');
                title(app.AfterAxes, ['After: ' goal]);
                xlabel(app.AfterAxes, 'Time (s)');
                ylabel(app.AfterAxes, 'Amplitude');
            end
        end

        function PlayOrigButtonPushed(app, ~)
            if isempty(app.y), return; end
            StopButtonPushed(app, []);
            app.playerOrig = audioplayer(app.y, app.fs);
            play(app.playerOrig);
        end

        function PlayProcButtonPushed(app, ~)
            if isempty(app.yOut), return; end
            StopButtonPushed(app, []);
            app.playerProc = audioplayer(app.yOut, app.fs);
            play(app.playerProc);
        end

        function StopButtonPushed(app, ~)
            if ~isempty(app.playerOrig) && isvalid(app.playerOrig)
                stop(app.playerOrig);
            end
            if ~isempty(app.playerProc) && isvalid(app.playerProc)
                stop(app.playerProc);
            end
        end

        function SaveButtonPushed(app, ~)
            if isempty(app.yOut), return; end
            [file, path] = uiputfile('processed_signal.wav', 'Save Output');
            if isequal(file, 0), return; end
            yNorm = app.yOut / max([1; abs(app.yOut(:))]);
            audiowrite(fullfile(path, file), yNorm, app.fs);
            uialert(app.UIFigure, 'Saved successfully.', 'Export Complete');
        end
    end

    % App creation and deletion
    methods (Access = public)

        function app = app2
            createComponents(app)
            registerApp(app, app.UIFigure)
            if nargout == 0
                clear app
            end
        end

        function delete(app)
            StopButtonPushed(app, []);
            delete(app.UIFigure)
        end
    end
end

function initAxes(ax, ttl)
    cla(ax);
    xlim(ax, [0 3.5]);
    ylim(ax, [-1 1]);
    grid(ax, 'on');
    title(ax, ttl);
    xlabel(ax, 'Time (s)');
    ylabel(ax, 'Amplitude');
end

function [yOut, mode] = processGoal(y, fs, goal, cutoff, bits)
    mode = 'time';
    switch goal
        case 'Show the signal'
            yOut = y;

        case 'Find the frequencies inside'
            yOut = y;
            mode = 'spectrum';

        case {'Remove noise / hiss', 'Keep only low / high sounds'}
            rc = 1 / (2 * pi * cutoff);
            dt = 1 / fs;
            alpha = dt / (rc + dt);
            yOut = filter(alpha, [1 -(1-alpha)], y);

        case 'Separate two mixed sounds'
            rc = 1 / (2 * pi * min(cutoff, fs/4));
            dt = 1 / fs;
            alpha = dt / (rc + dt);
            lowBand = filter(alpha, [1 -(1-alpha)], y);
            yOut = y - lowBand;

        case 'Measure signal quality'
            noiseEst = y - smoothdata(y, 'movmean', 5);
            snrDb = 10 * log10(sum(y.^2) / max(sum(noiseEst.^2), eps));
            assignin('base', 'estimated_SNR_dB', snrDb);
            yOut = y;

        case 'Reduce bit depth'
            levels = 2^bits;
            peak = max(abs(y));
            if peak == 0
                yOut = y;
            else
                yn = y / peak;
                yq = round((yn + 1) * (levels - 1) / 2) * (2 / (levels - 1)) - 1;
                yOut = yq * peak;
            end

        case 'Add an echo'
            delaySamples = max(1, round(0.25 * fs));
            decay = 0.45;
            yOut = [y; zeros(delaySamples, 1)];
            yOut(delaySamples+1:end) = yOut(delaySamples+1:end) + decay * y;

        case 'Read a heart signal (ECG)'
            % Baseline wander removal + QRS smoothing
            yOut = y - movmean(y, max(1, round(0.5 * fs)));
            yOut = movmean(yOut, max(1, round(0.02 * fs)));

        case 'Read a brain signal (EEG)'
            % Low-pass / alpha-band smoothing for EEG inspection
            rc = 1 / (2 * pi * min(cutoff, 40));
            dt = 1 / fs;
            alpha = dt / (rc + dt);
            yOut = filter(alpha, [1 -(1-alpha)], y);

        case 'Read a blood pressure signal'
            % Gentle pulse-contour smoothing without losing waveform peaks
            yOut = movmean(y, max(1, round(0.05 * fs)));

        otherwise
            yOut = y;
    end
end