function yOut = fft_mask_filter(x, fs, mode, cutoffLow, cutoffHigh)
x = x(:);
N = numel(x);
k = (0:N-1).';
f = k * (fs / N);
fSym = min(f, fs - f);

switch lower(mode)
    case 'low'
        mask = double(fSym <= cutoffLow);
    case 'high'
        mask = double(fSym >= cutoffLow);
    case 'separate_low'
        mask = double(fSym < cutoffLow);
    case 'separate_high'
        mask = double(fSym >= cutoffLow);
    case 'band'
        mask = double(fSym >= cutoffLow & fSym <= cutoffHigh);
    otherwise
        mask = ones(N, 1);
end

X = fft(x);
yOut = real(ifft(X .* mask));
end