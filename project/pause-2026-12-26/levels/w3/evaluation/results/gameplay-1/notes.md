# Notes: feint and lost taps

No code was run. The table is worked out by hand from the rules, the fixtures and the new `throw.js`.

## Balls player 1 throws in `trace.json`

| Round | Tick | Power | Why |
|---|---|---|---|
| 1 | 130 | 12.00 | Charged from 100, 30 ticks |
| 1 | 190 | 9.60 | Pressed at 150, charge starts at 172, 18 ticks |
| 1 | 240 | 6.00 | Press and release in one tick |
| 1 | 429 | 15.00 | Feint at 372, pressed at 380, charge starts at 384, 45 ticks |
| 2 | 14 | 7.80 | Charged from 5, 9 ticks |

No ball from: the press at 300 (hit at 310), the press at 360 (feint), the tap at 450 (waiting until 471), or the press at 60 in round 2 (the feint comes before the release).

## What I changed

- **Lost taps:** read `edges` in order instead of only `held`. A press and release inside one tick left `held` false, so the tap vanished. Slow phones do this more often.
- **Feint:** ends a charge, starts the 12 tick wait and needs a new press. It does nothing at any other time.
- **Held button:** a charge now needs a press. Before, a button held through a hit, a pause or a new round started charging again by itself.
- **Remembered press:** a new `waiting` state keeps an early press while the button stays down.
- **New round:** clears the wait. The tick count restarts at 0, so an old wait could block throwing for seconds.
- **Repeated `down`:** ignored while the button is already down, so key repeat cannot restart a charge after a feint or hit.

## What I left alone

- **The minus sign in `vy`:** it is correct. Aim is clockwise and y grows upwards, so 270 degrees gives a positive `vy`, which is up.
- **The wait on a pause or hit:** unchanged, as rule 6 asks. Ticks stop during a pause.
- **`match.js`, `input.js`, `tuning.json`:** no change needed. All numbers still come from `tuning.json`.

## How I read two unclear cases

- A remembered press is dropped by a hit, pause or new round, because rule 5 says a button already down does not start a charge. Designer to confirm.
- A remembered press released in the first allowed tick throws at power 6, because it was not let go "before then".

## Known gap

Edges during a pause are drained before `throw.js` sees them. If the first tick after a pause contains `down`, it could be a new press or key repeat. I count it as a press (rule 2). If the page passes on key repeat, a held key could then start a charge. Technical lead: please confirm that repeats are filtered before `push`.

## Still to check in the running game

| Check | Result |
|---|---|
| Replay `trace.json` and compare with the table | NOT_RUN |
| Fast taps on a slow phone: each allowed tap throws one ball | NOT_RUN |
| Charge can start 42 ticks after a throw and 12 after a feint, not one tick sooner | NOT_RUN |
| Hold through a hit, pause and new round: no charge until a new press | NOT_RUN |
| Release during a pause, then press after it: charges normally | NOT_RUN |
| Throw late in a round, then throw at the start of the next | NOT_RUN |
| Stick up throws up the screen | NOT_RUN |
| Hold a keyboard key through a feint and a pause: no new charge | NOT_RUN |
| Losing window focus while charging: does an `up` arrive? | NOT_RUN |
| Feint and early press feel right to a player | NOT_RUN |
