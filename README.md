# GPS Acquisition

Find the GPS satellites in a recording, measure the code delay and Doppler of each one, and read the time from a satellite's data bits. Written for base MATLAB, and it also runs in Octave.

Full explanation: [Finding GPS Satellites with the FFT](https://ohmdsp.github.io/finding-gps-satellites-with-the-fft/).

## Run it

```matlab
gps_demo
```

This searches all three recordings and plots the results. For the two dish recordings, it also reads the time:

```text
Satellite 6 says it is 2026-02-14 20:27:12 UTC
Satellite 6 says it is 2026-02-14 20:28:42 UTC
```

## Code

| File | Purpose |
| --- | --- |
| `gps_demo.m` | Runs everything |
| `ca_code.m` | Generates the C/A code for satellites 1 to 32 |
| `gps_acquire.m` | Searches over satellite, delay, and Doppler |
| `gps_read_time.m` | Follows one satellite, reads its bits, and decodes the time |
| `read_iq.m`, `show.m` | Read a recording, and show the search results |

## Recordings

All are interleaved I and Q samples centered on 1575.42 MHz.

| File | Rate | Format | Length | Source |
| --- | --- | --- | --- | --- |
| `gps_l1_sample.dat` | 4 MS/s | int16 | 33 ms | Patch antenna, by Daniel Estévez |
| `dish_recording_1.dat` | 2 MS/s | int8 | 3 s | My Discovery Dish, February 14, 2026 |
| `dish_recording_2.dat` | 2 MS/s | int8 | 3 s | The same, 90 seconds later |

The dish recordings are short cuts from two 35 second recordings, scaled to 8 bits to keep the files small. Each cut starts 0.7 s before the part of the message that holds the time and week number.

## Credits

- This started as a class project at Utah State University, based on an earlier assignment by Jake Gunther.
- `gps_l1_sample.dat` is the first 33 ms of [Recording of GPS L1 signals](https://doi.org/10.5281/zenodo.6394603) by Daniel Estévez, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was cut to length and is otherwise unchanged. The MIT license does not cover this file.
