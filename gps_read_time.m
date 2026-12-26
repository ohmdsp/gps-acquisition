function t = gps_read_time(x, Fs, sat)
%GPS_READ_TIME  Follow one satellite and read the time from its data bits.
%   t = gps_read_time(x, Fs, sat) uses one result from gps_acquire. It needs
%   the start of a subframe 1 and the 1.8 s after it. Returns t.utc (datenum),
%   t.index (code period where the subframe starts), t.out (one complex value
%   per ms), and t.doppler (Hz). t.utc is empty if no time was found.
[t.out, t.doppler] = track(x(:), Fs, sat);
t.utc = [];  t.index = [];

% ---- Data bits last 20 code periods. Find where they change. -------------
s  = sign(real(t.out));  flips = find(diff(s) ~= 0) + 1;
h  = accumarray(mod(flips(flips > 300) - 1, 20) + 1, 1, [20 1]);
[~, o] = max(h);
nb = floor((numel(s) - o + 1)/20);
b  = sum(reshape(real(t.out(o:o+20*nb-1)), 20, nb)) > 0;

% ---- Look for the preamble, and confirm it with parity -------------------
for i = 3:nb - 89
    for inv = 0:1
        w = double(xor(b(i-2:i+89), inv));       % two earlier bits, then 3 words
        if ~isequal(w(3:10), [1 0 0 0 1 0 1 1]), continue; end
        [~, ok1] = check_word(w(1:32));
        [d2, ok2] = check_word(w(31:62));
        [d3, ok3] = check_word(w(61:92));
        if ~(ok1 && ok2 && ok3) || bits2num(d2(20:22)) ~= 1, continue; end
        tow  = bits2num(d2(1:17))*6 - 6;         % start of this subframe (s)
        week = bits2num(d3(1:10)) + 2048;        % count restarted in April 2019
        t.utc = datenum(1980,1,6) + 7*week + (tow - 18)/86400;  % 18 leap seconds
        t.index = o + 20*(i-1);
        t.out = t.out*(1 - 2*inv);               % make a 1 bit positive
        return
    end
end
end

function [out, f] = track(x, Fs, sat)
% Phase loop for the carrier and delay loop for the code, updated every 1 ms
Nh = round(Fs*1e-3);  T = 1e-3;  c = ca_code(sat.prn);
k  = round(sat.delay*Fs);  n = floor((numel(x) - k)/Nh);
tm = (0:Nh-1).'/Fs;  chip = @(q) c(mod(floor(q), 1023) + 1);

% Refine the Doppler: squaring removes the data bits and leaves one line
u = zeros(200,1);
for i = 1:200
    j = k + (i-1)*Nh + (1:Nh).';
    u(i) = sum(x(j).*exp(-2i*pi*sat.doppler*j/Fs).*chip(tm*1.023e6));
end
[~, m] = max(abs(fft(u.^2, 8192)));  m = m - 1;  if m >= 4096, m = m - 8192; end
fd = sat.doppler + m/8192*1000/2;

w = 15/0.53;  ph = 0;  code = 0;  out = zeros(n,1);  f = zeros(n,1);
for i = 1:n
    rate = 1.023e6*(1 + fd/1575.42e6);           % Doppler also scales the code
    s = x(k + (i-1)*Nh + (1:Nh)).*exp(-1i*(ph + 2*pi*fd*tm));
    q = code + rate*tm;
    P = sum(s.*chip(q));  E = abs(sum(s.*chip(q + 0.5)));  L = abs(sum(s.*chip(q - 0.5)));
    e = atan(imag(P)/real(P))/(2*pi);            % ignores the sign of the bit
    ph = mod(ph + 2*pi*(fd*T + sqrt(2)*w*T*e), 2*pi);
    fd = fd + w^2*T*e;
    code = code + rate*T + 0.01*(E - L)/(E + L);
    out(i) = P;  f(i) = fd;
end
end

function [d, ok] = check_word(w)
% w holds the last 2 bits of the previous word, then the 30 bits of this one
d = xor(w(3:26), w(2));
H = {[1 2 3 5 6 10 11 12 13 14 17 18 20 23], [2 3 4 6 7 11 12 13 14 15 18 19 21 24], ...
     [1 3 4 5 7 8 12 13 14 15 16 19 20 22],  [2 4 5 6 8 9 13 14 15 16 17 20 21 23], ...
     [1 3 5 6 7 9 10 14 15 16 17 18 21 22 24], [3 5 6 8 9 10 11 13 15 19 22 23 24]};
prev = w([1 2 1 2 2 1]);  p = zeros(1,6);
for i = 1:6, p(i) = mod(prev(i) + sum(d(H{i})), 2); end
ok = isequal(p, w(27:32));
end

function v = bits2num(b)
v = double(b)*(2.^(numel(b)-1:-1:0)).';
end
