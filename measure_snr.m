function snrDb = measure_snr(signalClean, noiseOrResidual)
signalClean = signalClean(:);
noiseOrResidual = noiseOrResidual(:);
n = min(numel(signalClean), numel(noiseOrResidual));
s = signalClean(1:n);
e = noiseOrResidual(1:n);
pSignal = sum(s.^2) / n;
pNoise = max(sum(e.^2) / n, eps);
snrDb = 10 * log10(pSignal / pNoise);
end