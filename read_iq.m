function x = read_iq(file, type)
%READ_IQ  Read interleaved I and Q samples of the given type.
fid = fopen(file, 'r', 'ieee-le');  d = fread(fid, [2 inf], type);  fclose(fid);
x = complex(d(1,:), d(2,:)).';
end
