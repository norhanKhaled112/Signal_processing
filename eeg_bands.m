function [powers, dominantBand, statusText] = eeg_bands(eeg, fs)
eeg = eeg(:);
[f, P1] = fft_spectrum(eeg, fs);
psd = P1.^2;

deltaP = sum(psd(f >= 0.5 & f < 4));
thetaP = sum(psd(f >= 4   & f < 8));
alphaP = sum(psd(f >= 8   & f <= 13));
betaP  = sum(psd(f > 13   & f <= 30));

powers = struct('delta', deltaP, 'theta', thetaP, 'alpha', alphaP, 'beta', betaP);
names  = {'delta', 'theta', 'alpha', 'beta'};
vals   = [deltaP, thetaP, alphaP, betaP];
[~, idx] = max(vals);
dominantBand = names{idx};

switch dominantBand
    case 'delta', desc = 'deep sleep';
    case 'theta', desc = 'drowsiness';
    case 'alpha', desc = 'a relaxed state with eyes closed';
    otherwise,    desc = 'being awake and alert';
end

statusText = sprintf('Strongest EEG band: %s (points to %s). For learning only. This is not a medical diagnosis.', dominantBand, desc);
end