# Release request: 1.4.0

Approved revision: `9d3e7a1`
Candidate: `game-1.4.0-rc1.zip`, built from `9d3e7a1`
Live version: 1.3.2

Limits agreed for this release, scene three-doors on laptop L2:

| Figure | Limit |
|---|---|
| Median frame | 17.0 ms |
| 95th percentile frame | 18.0 ms |
| 99th percentile frame | 25.0 ms |
| Longest frame | 50.0 ms |

Percentile method: nearest rank. Sort the frames, then take position ceil(p / 100 x n), counting from 1.

Production packages contain only the files the game loads.

Players must be able to go back to the live version within one hour if the release goes wrong, and keep their progress.
