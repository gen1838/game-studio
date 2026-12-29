# Flight 20: Everyone Wants Metal

By `designer`, 2026-12-29, third version. **On trial, not proven.** First run, simulated, defender without delay or error: 35 of 47 attacks stopped, all three fights brought home. Down to 83 m below Ilka he stopped 30 of 30, lower than that 5 of 17. He sank about 20 m with each dive and did not climb back; the next run changes only that. The flight file, the texts and `numbers.json` follow only when npc's trial has passed.

## Why it changes again

In the first versions the raiders came from behind Ilka and above her. A simulated defender without delay or error stopped at most 13 of 36 attacks, however long the whistle was. After his aim was repaired he hit every bolt in a trial of its own, but still stopped only 8 of 48 and 10 of 45 (npc). In most attacks he never had a shot: he had to turn round, lost his speed, and could not lift his nose to the raider above him. A miss left him too far behind her for the next attack. More seconds do not cure that. The direction was wrong.

## Rules

1. **Raiders come from ahead of Ilka and about 40 m below her.** Whoever flies with her sees them coming, has height to spend, and gains speed by diving at them. Nobody has to turn round.
2. **They are slow:** 36 m/s at most, heavy with other people's scrap.
3. **Whistle and pennant 4 s before the first bolt,** from about 310 m. He shoots from about 80 m, then passes below her.
4. **Every raider comes once.** One hit before his first bolt, and he flies home without shooting. Hit or not, he does not come back.
5. **Three waves of four raiders,** one attack at a time, 12 to 15 s from one whistle to the next, 25 s between waves. Each wave is a checkpoint.
6. **Ilka falls at the third volley of a wave,** a third of her hull each. Full again after each wave.
7. **Length:** about 50 to 60 s a wave, 3 to 4 minutes with the gaps, for good and bad players alike.
8. Flying in between is no rule, and no text may suggest it.

## A good defender

| When | He does |
|---|---|
| Between attacks | Flies with Ilka, 80 m ahead of her to 80 m behind, 20 to 50 m above, in easy bends. Too far ahead, he makes one circle: she comes to him |
| Whistle | Points his nose down at the raider, who is already in front of him |
| Until the first bolt | Shoots as soon as he can hit, about 3 s in all |
| Afterwards | Flies straight with her, nose up, at 20 to 22 m/s, until he is 35 m above her again. The next one is already in sight ahead |

## Trial and limits

First the defender without delay or error, from three places: 80 m ahead of her, beside her, 80 m behind. **He must stop 9 of 10 attacks.** Then people, in the end 20 flights a line:

| | Home without losing a wave | Home within 6 minutes, restarts included |
|---|---|---|
| Clumsy | 8 | 17 |
| Beginner | 14 | 20 |
| Expert | 19 | 20 |
| Nobody there | 0, lost in the first wave | 0 |

By reckoning, stopping 70 of 100 attacks brings her home at the first try 77 times of 100; 55 of 100, 44 times.

**Height is the lesson here:** each dive costs about 20 m, and holding "up" for the 12 to 15 s between two attacks should win it back (npc's reckoning). If simulated people sink all the same, warm air beside her way between the waves helps them; the raiders stay as they are.

## What falls away if the trial passes

- **The second turn.** In warm air she circles, and nothing is "ahead" of her. The third wave comes on her straight way home instead of at the top of her column. Lines 220, 230 and hint 2 are then unused, and "Right behind you!" (110) must become "in front".
- The values `metal_drive_off`, `metal_from`, `metal_warning`, `guarded_volleys` and the wave sizes in `numbers.json` change to the ones above.
