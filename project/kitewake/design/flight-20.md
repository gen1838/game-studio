# Flight 20: Everyone Wants Metal

By `designer`, 2026-12-29. Rules **decided** by designer, **not flown yet**. Values: `kitewake/rules/numbers.json`, groups `fight` and `raider`.

## Why it changes

Simulated defenders lost Ilka in all 20 fights, 19 of them in the first wave (npc). One traced beginner shows why. He waited 170 m behind her at 22 m/s, too slow to turn. The raider passed him 9 s after his dive began; the beginner's first shot came 2 s later, and one bolt hit. The old rule asked for two, and the raider would have come back.

## Rules

1. **Shoot the raider.** That is the only way to stop a volley. Flying in between is no rule, and no text may suggest it.
2. **One hit from his dive until he has passed her, and he flies home for good.** Before his first bolt, no volley comes. After it, the volley counts, but he still goes.
3. Outside an attack he weaves and has 40 hull, as before.
4. **Whistle 3.5 s, from 190 m; 10 s of pause after each volley.** With "Time to dodge: longer", the distance grows as well.
5. **Ilka falls at the fourth volley of a wave,** a quarter of her hull each. Full again after each wave.
6. **Three waves: 2, 2 and 3 raiders,** one attacking at a time, 25 s between waves. Each wave is a checkpoint.
7. **Length:** 35 to 70 s a wave, 3 to 4 minutes with the gaps. Ilka keeps circling the rim until the second wave is over; only then does she turn into her column.

## A good defender

Seconds count from the start of a dive. They are reckoned from one trace: go by the event, not the clock.

| When | He does |
|---|---|
| Between attacks | 200 m behind Ilka, 50 m above her, 28 to 30 m/s, in S-bends of at most 45 degrees either side. Saves his shots |
| 0 s, a raider dives | Nose on Ilka. Flies straight, 15 m beside the line from raider to Ilka. Looks in the mirror |
| About 4 to 6 s, whistle | Nose slightly down, 32 m/s or more. Does not turn round |
| About 1 s later, he passes | He appears within 20 degrees of the nose. Aim ahead of him at once |
| Up to 2.5 s more | Bursts of three. First bolt within 0.5 s of his passing (expert), 1 (beginner), 1.5 (clumsy) |
| A hit | Let him go. Back to the place behind her |
| No hit | Keep shooting until he has passed her, then climb back during the pause |

Check first with a pilot without delay or error. If he stops fewer than 9 of 10 attacks, the rules are wrong, not the people.

## Limits, 20 flights a line

| | Home without losing a wave | Home within 6 minutes, restarts included |
|---|---|---|
| Clumsy | 8 | 17 |
| Beginner | 14 | 20 |
| Expert | 19 | 20 |
| Nobody there | 0, lost within 120 s | 0 |

- Beginner: median 3 to 4.5 minutes from the first dive to the end of the last wave.
- **Too hard:** `guarded_volleys` 5, then `metal_warning` 4 from 205 m. **Too easy** (clumsy 16 or more without losing a wave): `guarded_volleys` 3. One change at a time.
- **Second turn:** in the third wave, compare staying behind her with climbing ahead. If staying is neither 20 s slower nor lost more often, the wave stays, but no longer counts as a second turn.

A person must still say whether the raider can be seen coming in the mirror.
