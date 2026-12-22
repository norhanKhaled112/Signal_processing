function [systolic, diastolic, statusText, smoothed] = blood_pressure_stats(bp, fs)
bp = bp(:);
smoothed = moving_average(bp, max(1, round(0.15 * fs)));

peaks = [];
troughs = [];
for i = 2:numel(smoothed)-1
    if smoothed(i) >= smoothed(i-1) && smoothed(i) > smoothed(i+1)
        peaks(end+1) = smoothed(i); %#ok<AGROW>
    elseif smoothed(i) <= smoothed(i-1) && smoothed(i) < smoothed(i+1)
        troughs(end+1) = smoothed(i); %#ok<AGROW>
    end
end

systolic  = mean(peaks);
diastolic = mean(troughs);

if systolic < 120 && diastolic < 80
    cat = 'normal';
elseif systolic <= 129 && diastolic < 80
    cat = 'elevated';
else
    cat = 'high';
end

statusText = sprintf('BP: %.1f / %.1f mmHg (%s). For learning only. This is not a medical diagnosis.', systolic, diastolic, cat);
end