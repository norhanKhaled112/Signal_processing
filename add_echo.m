function yOut = add_echo(x, delaySamples)
x = x(:);
D = max(1, round(delaySamples));
h = zeros(D + 1, 1);
h(1) = 1;
h(end) = 0.5;
yOut = conv(x, h);
end