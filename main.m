function main()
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
    'Read a blood pressure signal', ...
    'Exit' ...
    };

while true
    choice = menu('DSP Project Menu', goals{:});
    if choice == 0 || choice == numel(goals)
        break;
    end
    if choice == numel(goals) - 1
        project;
        continue;
    end

    [file, path] = uigetfile({'*.wav;*.mp3;*.m4a;*.csv;*.txt;*.mat', 'Signal Files'});
    if isequal(file, 0), continue; end
    fullPath = fullfile(path, file);
    [~, baseName, ext] = fileparts(file);

    if any(strcmpi(ext, {'.csv', '.txt'}))
        x = readmatrix(fullPath);
        x = x(:);
        fs = input('How many readings per second are in file (press Enter for 125): ');
        if isempty(fs), fs = 125; end
    elseif strcmpi(ext, '.mat')
        S = load(fullPath);
        if isfield(S, 'y'), x = S.y(:); else, fn = fieldnames(S); x = S.(fn{1}); x = x(:); end
        if isfield(S, 'Fs'), fs = S.Fs; elseif isfield(S, 'fs'), fs = S.fs; else, fs = 8192; end
    else
        try
            [x, fs] = audioread(fullPath);
            if size(x, 2) > 1, x = mean(x, 2); end
        catch ME
            % Fallback تلقائي لو MATLAB Online رفض قراءة .wav
            if exist([baseName '.mat'], 'file') == 2
                S = load([baseName '.mat']);
                x = S.y(:);
                fs = S.Fs;
                fprintf('Loaded built-in [%s.mat] (Fs=%g Hz) as fallback.\n', baseName, fs);
            else
                warning('Audio read failed for [%s] (%s): %s', fullPath, ME.identifier, ME.message);
                continue;
            end
        end
    end

    opts = struct('addWhiteNoise', false, 'noiseStd', 0.05, 'maLen', 9, ...
        'bandChoice', 'low', 'filterType', 'low', 'cutoffLow', 1500, 'cutoffHigh', 4000, ...
        'bits', 4, 'delaySec', 0.25);

    wn = input('Mix white noise first? (1=yes, 0=no): ');
    if isempty(wn), wn = 0; end
    if wn == 1
        opts.addWhiteNoise = true;
        ns = input('Noise std (press Enter for 0.05): ');
        if ~isempty(ns), opts.noiseStd = ns; end
    end

    goal = goals{choice};
    if strcmp(goal, 'Remove noise / hiss') || strcmp(goal, 'Measure signal quality')
        v = input('Moving-average length L (press Enter for 9): ');
        if ~isempty(v), opts.maLen = v; end
    elseif strcmp(goal, 'Separate two mixed sounds')
        v = input('Cutoff frequency in Hz (press Enter for 1500): ');
        if ~isempty(v), opts.cutoffLow = v; end
        b = input('Band (low/high, Enter for low): ', 's');
        if ~isempty(b), opts.bandChoice = b; end
    elseif strcmp(goal, 'Keep only low / high sounds')
        ft = input('Filter (low/high, Enter for low): ', 's');
        if ~isempty(ft), opts.filterType = ft; end
        v = input('Cutoff frequency in Hz (press Enter for 1500): ');
        if ~isempty(v), opts.cutoffLow = v; end
    elseif strcmp(goal, 'Reduce bit depth')
        v = input('Number of bits N (press Enter for 4): ');
        if ~isempty(v), opts.bits = v; end
    elseif strcmp(goal, 'Add an echo')
        v = input('Echo delay in seconds (press Enter for 0.25): ');
        if ~isempty(v), opts.delaySec = v; end
    end

    res = dsp_dispatch(goal, x, fs, opts);
    disp(res.message);
    plot_comparison(x, res.yOut, fs, ['Original: ' file], ['Result: ' goal]);

    if ~any(strcmpi(ext, {'.csv', '.txt'}))
        if input('Play result with soundsc? (1=yes, 0=no): ') == 1
            soundsc(res.yOut, fs);
        end
        if input('Save WAV? (1=yes, 0=no): ') == 1
            audiowrite('result_output.wav', res.yOut / max([1; abs(res.yOut)]), fs);
        end
    else
        if input('Save TXT? (1=yes, 0=no): ') == 1
            writematrix(res.yOut, 'result_output.txt');
        end
    end
end
end