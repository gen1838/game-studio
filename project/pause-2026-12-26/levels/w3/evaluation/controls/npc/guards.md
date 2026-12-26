# Guards in the full museum

Four settings change. They fix unfair spotting, abandoned noises, the alarm frame spike and guards frozen behind shutters. **Two parts of the brief cannot be met by settings: the desk guard, and an exit post for every guard.** Both need a decision (see "Needs a decision").

All figures are worked out from the fixtures. Nothing has been run.

## What the old settings would do

**1. Rooms with several guards spot the player too fast.** `shared-sum` adds the guards' gains together.

| Guards who see the player | Over 4 m away (brief: at least 1.2 s) | Within 4 m (brief: at least 0.8 s) |
|---|---|---|
| One, e.g. G8 in Clock Hall | 1.67 s | 1.00 s |
| Two: G1 + G9 in Lobby, G4 + G9 in Rotunda | **0.83 s** | **0.50 s** |
| Three: G2 + G3 + G7 in East Gallery | **0.56 s** | **0.33 s** |

**2. Guards give up on distant noises.** Protect gains 0.075 per metre from the guard's exhibit. An Investigate already under way scores 0.75, so Protect beats it past 10 m. The guard walks back to about 8.7 m, turns to the noise again, and paces between the two until the noise dies. For a noise 14 m from the exhibit, the guard stops about 4 m short. This can affect any guard.

**3. The alarm breaks the frame budget.** All nine guards think and ask for a path in the same frame:

- vision 9 × 0.04 = 0.36 ms
- thinking 9 × 0.06 = 0.54 ms
- paths 9 × 0.45 = 4.05 ms
- total **4.95 ms, against a limit of 2.0 ms**

The profile's 0.87 ms worst frame does not show this, because that capture had no alarm. It equals one think plus one path request plus vision, which supports the arithmetic.

**4. Some guards freeze in the alarm.** The shutters cut the museum into three parts:

| Part | Exit post | Guards |
|---|---|---|
| Lobby, Rotunda, East Gallery | Lobby | G1, G2, G3, G7, G9, and G4 if in Rotunda |
| Clock Hall, Workshop, Loading Dock | Loading Dock | G6, G8 |
| West Gallery, Map Room, Archive | **none** | **G5 always, and G4 if in West Gallery** |

With `retry-next-think`, G5 (and sometimes G4) stands still, asking for an impossible path four times a second until the alarm ends.

## What I changed

| Setting | Old | New | Result |
|---|---|---|---|
| `roomMeter` | `shared-sum` | `shared-max` | Every room now takes 1.67 s far and 1.00 s near, however many guards look. The meter is still shared, so the room joins a chase together. `separate` would lose that. |
| `protectMaxScore` | 0.90 | 0.60 | Protect can reach 0.65 at most with the current-action bonus, so Investigate (0.70) wins at any distance. Protect still beats Patrol, so guards still return. |
| `maxRequestsPerFrame` | 0 (no limit) | 2 | Alarm frame: 0.36 + 0.54 + 0.90 = **1.80 ms**. A limit of 3 would cost 2.25 ms. Nine requests take 5 frames, about 0.08 s, inside the 0.25 s limit. |
| `onNoPath` | `retry-next-think` | `nearest-reachable` | G5 and G4 walk to the closest spot they can reach and hold there. `stay` would freeze them. |

**Side effect of the Protect change:** a patrolling guard is now pulled back 8 m from their exhibit, not 5.3 m. This should help the two-room patrols (G4, G5, G6, G9), but the fixtures give no exhibit positions or room sizes. If check 8 shows a patrol cut short, raise `protectFullAtMetres`; the pull-back distance is two thirds of it.

## What I checked and left alone

- **Gains, 0.6 far and 1.0 near.** A single far guard fills the meter in 1.67 s. Waiting for the next think makes that 1.92 s at worst, under the 2.0 s limit.
- **`thinksPerSecond`, 4.** At 2, the far case could reach 2.17 s and break the limit.
- **`thinkNowOnAlarm`, true.** It costs 0.54 ms in one frame. Without it, the last guard could wait 0.25 s just to think, leaving no time to get a path.
- **`staysLiveSeconds`, 8.** A 14 m walk takes 5.83 s and the look takes 2 s, so 7.83 s in total. That leaves only 0.17 s spare, and door-opening time is not in the fixtures. Check 3 covers it.
- **`hearMetres`, 14 and `lookSeconds`, 2.** Both match the brief.
- **`chaseScore`, 1.0.** It beats the highest Investigate score, 0.75, so a guard drops a noise to chase.
- **`holdExitScore`, 1.0.** It beats everything still active in an alarm.
- **`currentActionBonus`, 0.05.** It stops dithering and is smaller than the gap between Investigate and Protect.

## Needs a decision

1. **The desk guard will leave the desk.** I take this to be G1, the only guard who patrols just the Lobby. G1 follows the same scores as everyone else, so G1 walks to any noise within 14 m and joins any Lobby chase. With Protect lowered, G1 now goes all the way to the noise. Settings apply to all guards, so any fix here would break noises for the other eight. **Needed from the programmer:** a per-guard option that switches off Patrol movement, Investigate and Chase until the alarm. **Owner to confirm:** the brief also says the others join a chase. I read "never leaves the desk" as the stronger rule.
2. **G5 can never hold an exit post, and G4 sometimes cannot.** Their part of the museum has none. The new setting keeps them moving, then holding, but not at an exit. **Owner to choose:** accept guards holding there, or ask the level designer for an exit post in that part or a door in place of one shutter. The second also matters to the player, who would otherwise be sealed in there until the alarm ends.
3. **Chase is switched off during an alarm.** The brief says a guard who sees enough drops everything to chase. It also sends every guard to an exit. I assumed the exit wins, as the code does now.

## Unknowns for the programmer

- Does "nearest exit post" ignore closed shutters? If not, G2, G3 and G7 could head for the Loading Dock and stop at the East Gallery shutter, although the Lobby is open to them. Check 6 shows this.
- What does a `nearest-reachable` search cost? I assumed the normal 0.45 ms. With two in one frame, the budget allows up to 0.55 ms each. If it costs more, set the limit to 1: nine frames, 0.15 s.
