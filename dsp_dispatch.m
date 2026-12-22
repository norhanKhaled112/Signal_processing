function result = dsp_dispatch(goal, x, fs, opts)
x = x(:);
result = struct('yOut', x, 'fsOut', fs, 'message', '', 'snrDb', NaN, 'peaksFreq', [], 'peaksVal', []);

if isfield(opts, 'addWhiteNoise') && opts.addWhiteNoise
    rng(0, 'twister');
    noise = opts.noiseStd * randn(size(x));
    x = x + noise;
end

switch goal
    case 'Show the signal'
        [f, P1, ~, fMax, pkF, pkV] = fft_spectrum(x, fs);
        result.peaksFreq = pkF; result.peaksVal = pkV;
        result.message = sprintf('Fs=%.1f Hz, fMax=%.1f Hz, df=%.2f Hz, numel(f)=%d, max|P1|=%.3g', fs, fMax, f(2)-f(1), numel(f), max(P1));

    case 'Find the frequencies inside'
        [~, ~, ~, ~, pkF, pkV] = fft_spectrum(x, fs);
        result.peaksFreq = pkF; result.peaksVal = pkV;
        result.message = ['Strongest frequencies (Hz): ' num2str(round(pkF, 1))];

    case 'Remove noise / hiss'
        yOut = moving_average(x, opts.maLen);
        result.yOut = yOut;
        result.snrDb = measure_snr(yOut, x - yOut);
        if result.snrDb < 10
            qText = 'Noisy';
        elseif result.snrDb <= 25
            qText = 'Good';
        else
            qText = 'Very Clean';
        end
        result.message = sprintf('Noise reduced! Quality: %s (SNR: %.1f dB — higher means cleaner)', qText, result.snrDb);

    case 'Separate two mixed sounds'
        if strcmpi(opts.bandChoice, 'high')
            yOut = fft_mask_filter(x, fs, 'separate_high', opts.cutoffLow, opts.cutoffHigh);
        else
            yOut = fft_mask_filter(x, fs, 'separate_low', opts.cutoffLow, opts.cutoffHigh);
        end
        result.yOut = yOut;
        result.message = sprintf('Separated (%s) at %.1f Hz', opts.bandChoice, opts.cutoffLow);

    case 'Keep only low / high sounds'
        yOut = fft_mask_filter(x, fs, opts.filterType, opts.cutoffLow, opts.cutoffHigh);
        result.yOut = yOut;
        result.message = sprintf('FFT %s-pass at %.1f Hz', opts.filterType, opts.cutoffLow);

    case 'Measure signal quality'
        estClean = moving_average(x, max(3, opts.maLen));
        result.snrDb = measure_snr(estClean, x - estClean);
        if result.snrDb < 10
            qText = 'Noisy (needs cleaning)';
        elseif result.snrDb <= 25
            qText = 'Fair / Good';
        else
            qText = 'Very Clean';
        end
        result.message = sprintf('Signal Quality: %s (%.1f dB — higher means cleaner)', qText, result.snrDb);

    case 'Reduce bit depth'
        [yOut, ~, step, snrDb] = quantize_signal(x, opts.bits);
        result.yOut = yOut; result.snrDb = snrDb;
        result.message = sprintf('%d-bit quantization | step=%.4g | SNR=%.2f dB', opts.bits, step, snrDb);

    case 'Add an echo'
        delaySamples = max(1, round(opts.delaySec * fs));
        yOut = add_echo(x, delaySamples);
        result.yOut = yOut;
        result.message = sprintf('Echo added (delay=%.3f s, gain=0.5)', opts.delaySec);

    case 'Read a heart signal (ECG)'
        [bpm, msg, ~, yOut] = heart_rate(x, fs);
        result.yOut = yOut; result.message = msg;
        assignin('base', 'last_heart_rate_bpm', bpm);

    case 'Read a brain signal (EEG)'
        [pw, ~, msg] = eeg_bands(x, fs);
        result.message = msg;
        assignin('base', 'last_eeg_powers', pw);

    case 'Read a blood pressure signal'
        [sys, dia, msg, yOut] = blood_pressure_stats(x, fs);
        result.yOut = yOut; result.message = msg;
        assignin('base', 'last_bp_mmhg', [sys, dia]);
end
end