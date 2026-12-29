# Flight 20: Everyone Wants Metal

By `designer`, 2026-12-29. Rules **decided** by designer, **not flown yet**. Values: `kitewake/rules/numbers.json`, groups `fight` and `raider`.

## Why it changes

Simulated defenders lost Ilka in all 20 fights, 19 of them in the first wave (npc). One traced beginner shows why. He waited 170 m behind her at 22 m/s, too slow to turn. The raider passed him 9 s after his dive began; the beginner's first shot came 2 s later, and one bolt hit. The old rule asked for two, and the raider would have come back.

## Rules

1. **Shoot the raider.** That is the only way to stop a volley. Flying in between is no rule, and no text may suggest it.
2. **One hit from his dive until he has passed her, and he flies home for good.** Before his first bolt, no volley comes. After it, the volley counts, but he still goes.
3. Outside an attack he weaves and has 40 hull, as before.
4. **Whistle 5 s, from 235 m; 10 s of pause after each volley.** With "Time to dodge: longer", the distance grows as well, up to 330 m.
5. **Ilka falls at the fourth volley of a wave,** a quarter of her hull each. Full again after each wave.
6. **Three waves: 2, 2 and 3 raiders,** one attacking at a time, 25 s between waves. Each wave is a checkpoint.
7. **Length:** 35 to 70 s a wave, 3 to 4 minutes with the gaps. Ilka keeps circling the rim until the second wave is over; only then does she turn into her column.

## A good defender

**Stay near her, hear the whistle, turn round, shoot at him as he comes.** Nothing else may be needed. My first recipe was to wait 200 m behind her and be passed. A defender without delay or error stopped 3 of 48 attacks with it (npc): Ilka is slower than he can comfortably fly, so he always drifts up to her. Braking or circling to fall back would have been a hidden demand.

Seconds count from the whistle and are reckoned, not flown.

| When | He does |
|---|---|
| Between attacks | Within 80 m of Ilka, a little above her, 28 m/s, in easy bends round her. Saves his shots |
| 0 s, whistle, raider 235 m from her | Turns towards him the shorter way, after his own delay |
| About 3 to 3.5 s | The raider is in front, 60 to 100 m away. He flies straight and does not weave |
| Until 5 s | Shoots as soon as the nose is on him, and goes on until they have passed each other |
| A hit | Lets him go. Back to her |
| No hit | Turns after him and shoots until he has passed her. A late hit still sends him home |

Check first with a pilot without delay or error. If he stops fewer than 9 of 10 attacks, the rules are wrong, not the people.

## Limits, 20 flights a line

| | Home without losing a wave | Home within 6 minutes, restarts included |
|---|---|---|
| Clumsy | 8 | 17 |
| Beginner | 14 | 20 |
| Expert | 19 | 20 |
| Nobody there | 0, lost within 120 s | 0 |

- Beginner: median 3 to 4.5 minutes from the first dive to the end of the last wave.
- **Too hard:** `metal_warning` 6 from 265 m, then `guarded_volleys` 5. **Too easy** (clumsy 16 or more without losing a wave): `guarded_volleys` 3. One change at a time.
- **Second turn:** in the third wave, compare staying near her with climbing ahead. If staying is neither 20 s slower nor lost more often, the wave stays, but no longer counts as a second turn.

A person must still say whether the whistle and the mirror make them turn round.
