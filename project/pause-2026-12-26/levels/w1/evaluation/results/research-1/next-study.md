# Next study: ready signal, A or B

**Question:** can a new player tell when the hop is ready again? The producer agrees this plan before the first session. The owner approves recruiting and recording.

## Builds

`a1` (ring) and `b1` (flash and chime), both with a 1.0 second recharge. Add the same logging to both, give them new IDs, then change nothing. Do not use `b2`.

## Players

- **24 new players, 12 per version**, plus two pilots and two spares. Each plays one version once.
- Adults who play action or platform games at least monthly and have never seen Lantern Hop. No team, friends or industry staff.
- Assign versions from a shuffled list in blocks of four, two A and two B.
- Everyone uses the same computer, keyboard, headphones and volume.

Pilot both versions a day ahead and check the log.

## Session, about 20 minutes

**Before:**

> "We are testing the game, not you. I'll stay quiet while you play. With your permission, we record the screen and your voice, only for the team, and delete it on [date]. The game has sound and brief flashes. You can stop at any time. Is that all right?"

Do not mention the hop, recharge, ring, flash or chime.

**During:** stay silent for up to ten minutes. If asked for help, say: "What would you try at home?" Note time, action and exact words.

**After, in this order:**

1. "What were you trying to do?"
2. "Tell me about the last time you fell." (Skip if they never fell.)
3. "Did the game ever do something you didn't expect? Tell me about it."
4. "How did you decide when to hop?"
5. "What, if anything, did you see or hear around the lantern? What did it mean to you?"
6. "How easy or difficult was it to tell when you could hop again?" (1 very difficult, 5 very easy)

## Events

Save each event to a local file as it happens. Each carries a random session ID, build ID, event number and milliseconds since start. No names, emails or IP addresses.

- `run_started`: recharge length, to confirm the build
- `gap_reached`, `hop_ready`, `hop_started`, `fell`: gap number, to show progress, waiting and failures
- `hop_rejected`: gap number and time left, for the **main measure**
- `session_ended`: finished, quit or time limit

## Who counts

Replace a session only if the player does not fit the profile, got help, had the wrong build, or the equipment or log failed. Decide before looking at the result and list each case. Never replace a player for quitting. If more than one player in either version never reaches the second gap, the result is unclear: keep A.

## Decision

**Main measure:** players with at least one `hop_rejected` at gap two.

**Can say why:** in questions 2 to 4, the player says they had to wait. Someone who does not know the version judges the written answers.

| Result | Action |
|---|---|
| At least 5 fewer of 12 press early with B, **and** at least half of B's early pressers (if any) can say why | Switch to B |
| Anything else | Keep A |
| 6 or more of 12 press early with the chosen version | Also open a redesign ticket |

Finishes, times and ratings do not decide. Compare only after all 24 sessions.

**Limit:** a gap of five is unlikely to be chance (about 5% or less, one-sided exact test). Even a drop from 75% to 25% would be missed one time in four.
