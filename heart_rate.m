function [bpm, statusText, rIdx, filtered] = heart_rate(ecg, fs)
ecg = ecg(:);
win = max(1, round(0.08 * fs));
filtered = moving_average(ecg, win);
centered = filtered - mean(filtered);

thr = max(centered) * 0.55;
minDist = max(1, round(0.35 * fs));
rIdx = [];
lastIdx = -minDist;

for i = 2:numel(centered)-1
    if centered(i) > thr && centered(i) >= centered(i-1) && centered(i) > centered(i+1)
        if (i - lastIdx) >= minDist
            rIdx(end+1) = i; %#ok<AGROW>
            lastIdx = i;
        end
    end
end

if numel(rIdx) >= 2
    rrSec = diff(rIdx) / fs;
    bpm = 60 / mean(rrSec);
else
    bpm = NaN;
end

if isnan(bpm)
    interp = 'Could not detect enough R peaks.';
elseif bpm < 60
    interp = 'Slow heart rate (bradycardia) in resting adult range.';
elseif bpm <= 100
    interp = 'Normal resting adult heart rate.';
else
    interp = 'Fast heart rate (tachycardia) in resting adult range.';
end

statusText = sprintf('Heart rate: %.1f bpm — %s For learning only. This is not a medical diagnosis.', bpm, interp);
end