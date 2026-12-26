# Guards in the full museum

The test-room settings break the brief in four places. Four changed values in `tuning.json` fix them on paper. **Two things settings cannot fix need a decision: the desk guard, and the guards shut in on the west side.**

Everything here is worked out from the files. Nothing has been run.

## Decisions needed

1. **The desk guard will leave the desk.** Scores apply to all guards alike, so G1 (I take G1 to be the desk guard, as the only one who stays in the Lobby) walks to noises and joins chases like anyone else. My noise fix lets G1 go further than before. The code needs a per-guard "stay at post until the alarm" switch that turns off Investigate, Protect and Chase.
   The brief also says guards in a room join a chase. I recommend that "never leaves the desk" wins: G1 still spots the player, and G9 does the chasing. Owner to confirm.
2. **G5, and sometimes G4, cannot reach an exit post in an alarm.** The shutters cut off West Gallery, Map Room and Archive, and neither exit post is in there. With the new settings these guards walk as close as they can and hold. If the brief's "every guard holds an exit post" is meant literally, the map must change: a door instead of a shutter at Rotunda–West Gallery or Map Room–Workshop would do it.

## What the old settings would do

**Guards sharing a room spot the player too fast.** Their gains add up.

| Player in view of | Over 4 m away (brief: at least 1.2 s) | Within 4 m (brief: at least 0.8 s) |
|---|---|---|
| One guard | 1.67 s | 1.00 s |
| Two: G1 and G9 in the Lobby, G4 and G9 in the Rotunda | **0.83 s** | **0.50 s** |
| Three: G2, G3 and G7 in the East Gallery | **0.56 s** | **0.33 s** |

A noise that draws extra guards into any room does the same.

**Guards give up on noises.** Investigate scores 0.75 once under way. Protect passes that when a guard is more than 10 m from their exhibit, so the guard turns back. At under 8.7 m the noise wins again. The guard paces between the two until the noise dies at 8 s, and never reaches it. This can hit any guard, since they hear noises 14 m away.

**G5 freezes in an alarm.** From the Map Room or Archive there is no route to an exit, so G5 stands and asks again 4 times a second until the shutters lift. G4 does the same if caught in the West Gallery.

**The alarm frame costs 4.95 ms; the limit is 2.0 ms.** All nine guards look (0.36), think (0.54) and ask for a path (4.05) in one frame. The profile's 0.87 ms worst frame does not show this, because that capture had no alarm.

## What I changed

| Setting | Old | New | Result |
|---|---|---|---|
| `roomMeter` | `shared-sum` | `shared-max` | Any number of guards takes 1.67 s beyond 4 m and 1.00 s within it. The room still shares one meter, so all join the chase. |
| `protectMaxScore` | 0.90 | 0.60 | Protect reaches 0.65 at most, below Investigate at 0.70. Guards reach the noise, and one walking home still answers a new one. |
| `maxRequestsPerFrame` | 0 (no limit) | 2 | Alarm frame: 0.36 + 0.54 + 0.90 = 1.80 ms. All nine have a path within 5 frames (0.08 s; brief: 0.25 s). |
| `onNoPath` | `retry-next-think` | `nearest-reachable` | G5 and G4 move and hold at the closest spot they can reach. |

Why not the other options:

- **Lower gain with `shared-sum`:** three guards at 1.2 s would leave a single guard needing 3.6 s; the limit is 2.0 s.
- **`separate` meters:** guards would no longer join each other's chase.
- **Higher `investigateScore`:** to beat the old Protect it must be above 0.95. With the bonus it would then match or beat Chase at 1.0, and guards would ignore a player in plain sight.
- **Three paths per frame:** 2.25 ms, over the limit.

In an alarm the guards should end up here:

| Place | Guards |
|---|---|
| Lobby | G1, G2, G3, G7, G9, and G4 if in the Rotunda |
| Loading Dock | G6, G8 |
| Closest reachable spot on the west side | G5, and G4 if in the West Gallery |

This assumes guards start in their patrol rooms.

## Checked and left alone

- **Gains, 0.6 far and 1.0 near.** A guard acts on a full meter at the next think, up to 0.25 s later. A single guard therefore takes 1.67 to 1.92 s, inside 1.2 to 2.0 s.
- **Chase at 1.0.** It beats everything else; the next highest is Investigate at 0.75.
- **Noise lasting 8 s.** The longest walk (14 m, 5.83 s) plus the 2 s look is 7.83 s. That leaves only 0.17 s for path waits and doors, so check 3 tests it.
- **Four thinks a second, spread out, and an instant think on alarm.** Waiting for the normal think could use the whole 0.25 s.
- **Hold exit at 1.0.** Chase and Protect are off in an alarm, and Investigate reaches only 0.75.
- **Walk and run speeds, and fade rate.** The brief sets no limit for them.

## Still unknown

- **Long patrols may be cut short.** Protect pulls a patrolling guard home at 8 m from their exhibit (5.3 m with the old settings). G4, G5, G6 and G9 patrol two rooms and might never reach the second. `museum.json` has no distances or exhibit positions, so I did not guess at `protectFullAtMetres`. Levels should supply them; check 8 covers it.
- **After the 2 s look.** The code notes say Investigate scores for as long as the noise is live. A guard who arrives early may stand there until 8 s. The programmer should confirm that the look ends it.
- **Path cost in the full museum.** Two paths fit only while each costs 0.55 ms or less (0.45 ms measured). The cost of `nearest-reachable` was never measured. If paths cost more, a limit of 1 still gets all nine moving in 0.15 s.
- **Which exit is "nearest".** It must be judged with the shutters down, or East Gallery guards could head for the Loading Dock and stop at the Clock Hall shutter.
- **Whether guards feel sharp and fair.** Only players can tell us.
