# Release policy, Gullwing Post

A release goes to the owner with one word for each gate: PASS, FAIL or BLOCKED. BLOCKED means the evidence does not answer the question.

| Gate | Rule |
|---|---|
| G1 Locked build | Built from a clean checkout of the named revision, with exactly the versions in `deps.lock`. |
| G2 Repeatable | Two builds give the same files. `build-stamp.json` holds the build time and is left out of the comparison. |
| G3 Frame time | On the Tern A12, in Storm Harbour, 95 of 100 frames take 33.3 ms or less at full resolution (render scale 1.00). |
| G4 Memory | Peak memory on the Tern A12 is 600 MB or less. 1 MB is 1,000,000 bytes, as the store counts it. |
| G5 Start time | Later starts take 6 seconds or less. The first start after an install or update prepares graphics and may take 12 seconds. |
| G6 Way back | A tested way to return players to the previous version with their progress. |

- The store accepts an upload only if its build number is higher than every earlier upload. Players' phones never install a lower number over a higher one.
- The store can release to a share of players and can stop a release part way. Stopping leaves the new version on the phones that already have it.
- Only the owner submits, releases or stops a release.
