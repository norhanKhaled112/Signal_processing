function [xq, err, step, snrDb] = quantize_signal(x, nBits)
x = x(:);
nBits = max(1, round(nBits));
xMin = min(x);
xMax = max(x);
rngVal = xMax - xMin;
if rngVal == 0
    xq = x;
    err = zeros(size(x));
    step = 0;
    snrDb = Inf;
    return;
end
levels = 2^nBits;
step = rngVal / levels;
qIdx = floor((x - xMin) / step);
qIdx = min(max(qIdx, 0), levels - 1);
xq = xMin + (qIdx + 0.5) * step;
err = x - xq;
snrDb = measure_snr(x, err);
end