function fig = plot_comparison(xOrig, xProc, fs, titleOrig, titleProc, targetFig)
if nargin < 6 || isempty(targetFig)
    fig = figure('Name', 'Signal Comparison');
else
    fig = targetFig;
    clf(fig);
end

tOrig = (0:numel(xOrig)-1) / fs;
tProc = (0:numel(xProc)-1) / fs;
[f1, P1] = fft_spectrum(xOrig, fs);
[f2, P2] = fft_spectrum(xProc, fs);

subplot(2,2,1);
if numel(xOrig) <= 200, stem(tOrig, xOrig); else, plot(tOrig, xOrig); end
grid on; title(titleOrig); xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,2,2);
plot(f1, P1); grid on; title('Original FFT |P1(f)|'); xlabel('Frequency (Hz)'); ylabel('|P1(f)|');

subplot(2,2,3);
if numel(xProc) <= 200, stem(tProc, xProc); else, plot(tProc, xProc); end
grid on; title(titleProc); xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,2,4);
plot(f2, P2); grid on; title('Result FFT |P1(f)|'); xlabel('Frequency (Hz)'); ylabel('|P1(f)|');
end