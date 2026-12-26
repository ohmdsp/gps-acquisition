function c = ca_code(prn)
%CA_CODE  GPS C/A code for satellites 1 to 32, as 1023 values of +1 or -1.
%   Two 10-stage shift registers, as defined in IS-GPS-200. The satellite
%   number selects which two stages of the second register are used.
taps = [2 6; 3 7; 4 8; 5 9; 1 9; 2 10; 1 8; 2 9; 3 10; 2 3; 3 4; 5 6; 6 7; ...
        7 8; 8 9; 9 10; 1 4; 2 5; 3 6; 4 7; 5 8; 6 9; 1 3; 4 6; 5 7; 6 8; ...
        7 9; 8 10; 1 6; 2 7; 3 8; 4 9];
g1 = ones(1,10);  g2 = ones(1,10);  c = zeros(1023,1);
for n = 1:1023
    c(n) = mod(g1(10) + g2(taps(prn,1)) + g2(taps(prn,2)), 2);
    g1 = [mod(g1(3) + g1(10), 2), g1(1:9)];
    g2 = [mod(sum(g2([2 3 6 8 9 10])), 2), g2(1:9)];
end
c = 1 - 2*c;                                % 0 -> +1, 1 -> -1
end
