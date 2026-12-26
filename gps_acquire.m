function r = gps_acquire(x, Fs, Fmax)
%GPS_ACQUIRE  Search for GPS satellites over code delay and Doppler.
%   r = gps_acquire(x, Fs, Fmax) searches complex baseband samples x for
%   satellites 1 to 32, with Doppler from -Fmax to Fmax (Hz). It uses the
%   first 2^17 samples. Each r(i) has: prn, doppler (Hz), delay (s), score,
%   found, and the search map with its Doppler axis freq.
N    = 2^17;  Nh = round(Fs*1e-3);          % FFT size, samples per code period
X    = fft(x(1:N));  X = X(:);              % the data is transformed only once
P    = floor((N - Nh + 1)/Nh);              % whole code periods in the output
df   = Fs/N;                                % Doppler for a shift of 1 bin
step = round(250/df);                       % coarse steps of about 250 Hz
K    = ceil(Fmax/df/step);
coarse = (-K:K)*step;

for i = 32:-1:1
    c  = ca_code(i);
    p  = c(mod(floor((0:Nh-1).'*1.023e6/Fs), 1023) + 1);  % one period, sampled
    MF = fft(p(end:-1:1), N);               % matched filter: time-reversed code
    S  = search(X, MF, coarse, Nh, P);
    [~, m] = max(S(:));  [~, k] = ind2sub(size(S), m);
    fine = coarse(k) + (-step:step);        % refine to 1 bin
    T  = search(X, MF, fine, Nh, P);
    [pk, m] = max(T(:));  [d, q] = ind2sub(size(T), m);
    r(i).prn = i;
    r(i).doppler = fine(q)*df;
    r(i).delay = (d - 1)/Fs;
    r(i).score = (pk - mean(S(:)))/std(S(:));
    r(i).found = r(i).score > 15;
    r(i).map = S;  r(i).freq = coarse*df;
end
end

function S = search(X, MF, shifts, Nh, P)
S = zeros(Nh, numel(shifts));
for k = 1:numel(shifts)
    % Shifting the FFT DOWN by k bins removes a Doppler of +k bins.
    y = ifft(circshift(X, -shifts(k)).*MF);
    y = y(Nh:Nh + P*Nh - 1);                % drop the filter startup
    S(:,k) = mean(abs(reshape(y, Nh, P)).^2, 2);  % average power over periods
end
end
