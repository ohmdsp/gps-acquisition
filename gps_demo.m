%GPS_DEMO  Find the satellites in each recording, then read the time.

% ---- A small patch antenna sees the whole sky ----------------------------
x = read_iq('gps_l1_sample.dat', 'int16');
r = gps_acquire(x, 4e6, 12e3);
show(r, 'gps_l1_sample.dat');

% ---- A dish sees one small part of it ------------------------------------
files = {'dish_recording_1.dat', 'dish_recording_2.dat'};
for k = 1:2
    x = read_iq(files{k}, 'int8');
    r = gps_acquire(x, 2e6, 12e3);
    show(r, files{k});
    [~, b] = max([r.score]);
    t = gps_read_time(x, 2e6, r(b));
    if isempty(t.utc), fprintf('No time found\n');  continue; end
    fprintf('Satellite %d says it is %s UTC\n', r(b).prn, datestr(t.utc, 'yyyy-mm-dd HH:MM:SS'));

    figure;  n = t.index + (-60:539);
    plot(n - t.index, real(t.out(n))/mean(abs(real(t.out(n)))), '.-');  grid on
    xlabel('Time (ms)');  title(sprintf('Data bits from satellite %d', r(b).prn))
end
