function [f, P1, df, fMax, peakFreqs, peakVals] = fft_spectrum(x, fs)
x = x(:);
L = numel(x);
Y = fft(x);
P2 = abs(Y / L);
halfIdx = floor(L / 2) + 1;
P1 = P2(1:halfIdx);
if L > 2
    P1(2:end-1) = 2 * P1(2:end-1);
end
df = fs / L;
fMax = fs / 2;
f = (0:halfIdx-1) * df;


peakMask = false(size(P1));
for k = 2:numel(P1)-1
    if P1(k) > P1(k-1) && P1(k) >= P1(k+1)
        peakMask(k) = true;
    end
end
idx = find(peakMask);
[vals, ord] = sort(P1(idx), 'descend');
kTop = min(5, numel(vals));
peakVals = vals(1:kTop);
peakFreqs = f(idx(ord(1:kTop)));
end