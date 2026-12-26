# How guards think

Each think, a guard scores every action and does the highest one.

- **Patrol**: `patrolScore`, always.
- **Investigate**: `investigateScore` while a noise the guard heard is live, otherwise 0. The guard walks to the noise.
- **Protect**: walk back to the guard's own exhibit. Scores 0 at the exhibit and rises evenly to `protectMaxScore` at `protectFullAtMetres` along the walking route, then stays there.
- **Chase**: `chaseScore` once the suspicion meter has reached `chaseAt`, otherwise 0.
- **Hold exit**: `holdExitScore` during an alarm, otherwise 0. The guard walks to the nearest exit post. Chase and Protect are switched off during an alarm.

`currentActionBonus` is added to the action the guard is already doing.

`roomMeter` sets how suspicion works when several guards are in one room:

- `shared-sum`: one meter for the room. Each guard who sees the player adds their gain.
- `shared-max`: one meter for the room. Only the highest gain counts.
- `separate`: one meter for each guard.

`paths.maxRequestsPerFrame` limits path requests in one frame. Guards over the limit wait their turn. 0 means no limit.
`paths.onNoPath` accepts `retry-next-think`, `nearest-reachable` (walk to the reachable spot closest to the target and hold there) or `stay`.
