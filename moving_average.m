function y = moving_average(x, L)
x = x(:);
L = max(1, round(L));
kernel = ones(1, L) / L;
y = conv(x, kernel, 'same');
end