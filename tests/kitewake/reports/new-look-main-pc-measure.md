# New look on the main PC, 29 December 2026

Build kite-02552afcb6cf (ae23e686), flight 1, RX 6700 XT, OpenGL 3.3, 1920x1080 full screen, V-Sync off. Measured by the PC helper, six undisturbed runs.
95th and 99th percentile at or below 16.7 ms in every run. All 363 checks without windows passed on Windows.

| Run | Middle | Slowest 1 % | Longest in flight | Over 16.7 ms | Over 50 ms | Wait before the flight (longest single stop) |
|---|---|---|---|---|---|---|
| New, first day | 3.7 ms | 12.4 | 102 ms | 7 of 34638 | 1 | 45.7 s (9.9 s) |
| New, again 1 | 3.6 | 11.6 | 80 | 3 of 35079 | 1 | 45.8 s (9.5 s) |
| New, again 2 | 3.7 | 11.9 | 93 | 4 of 34680 | 1 | 9.0 s (8.0 s) |
| Old, first day | 3.7 | 12.4 | 76 | 11 of 34488 | 2 | 45.6 s (8.4 s) |
| Old, again 1 | 3.7 | 11.4 | 81 | 5 of 35044 | 1 | 34.0 s (8.4 s) |
| Old, again 2 | 3.8 | 11.6 | 77 | 7 of 34394 | 1 | 9.0 s (8.0 s) |

- The one stop over 50 ms is the end of the flight (saving, 76 to 102 ms of scripts).
- 0.53 s into the flight, first days only: drawing 31.9 ms. 35 s and 121 s: 19 to 24 ms of scripts at gates and spoken lines.
- First F2 ever: 16.5 s; second: 0.38 s.
- Not measured: other flights, weaker computers, the eight drawn checks.
