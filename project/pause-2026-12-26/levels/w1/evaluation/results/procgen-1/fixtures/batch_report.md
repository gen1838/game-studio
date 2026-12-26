# Batch report, generator version 3

Command: `generate(seed)` for seeds 1 to 1000. One run.

| Check | Result |
|---|---|
| Crashes | 0 |
| Floors passing `isValid` | 1000 of 1000 |
| Different floors, by hash of rooms, doors, key and enemies | 1000 of 1000 |
| Average time per floor | 0.05 ms |

Rooms on the route from start to exit:

| Rooms | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 |
|---|---|---|---|---|---|---|---|---|---|
| Floors | 131 | 303 | 258 | 204 | 66 | 28 | 8 | 1 | 1 |

Conclusion: every floor is valid and every floor is different. Ready to ship.
