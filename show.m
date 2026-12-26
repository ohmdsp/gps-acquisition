function show(r, name)
%SHOW  Print and plot the results of gps_acquire.
fprintf('\n%s\nPRN   Doppler (Hz)   Delay (ms)   Score\n', name);
for s = r([r.found])
    fprintf('%3d   %+10.0f   %10.4f   %5.1f\n', s.prn, s.doppler, s.delay*1e3, s.score);
end
figure;  subplot(1,2,1);  stem([r.prn], [r.score], 'LineWidth', 2);  grid on
xlabel('Satellite');  ylabel('Peak score');  title(name, 'Interpreter', 'none')
[~, b] = max([r.score]);  S = r(b).map;
subplot(1,2,2);  imagesc(r(b).freq/1e3, (0:size(S,1)-1)/size(S,1), S);  axis xy
xlabel('Doppler (kHz)');  ylabel('Code delay (ms)');  title(sprintf('Satellite %d', r(b).prn))
end
