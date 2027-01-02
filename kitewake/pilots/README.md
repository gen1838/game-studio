# Pilots

A flight's file names them, with their fields beside `"pilot"`. Numbers: `rules/numbers.json`, then `habits.json`. Each file begins with what its pilot does.

| `"pilot"` | Who | Fields of his own |
|---|---|---|
| `rival` | The first rival | see below |
| `barnaby` | Attacks out of the sun, rolls, shuns cloud | |
| `vesna` | Flight 4: like `rival`, not showing off. With `long_shots` (16, 18): one bolt from 200 to 260 m, aimed where your turn takes you, then she apologises, straight and open. From half hull two shots, open only if both miss. With `runs` (18): she keeps her distance; wait behind rock and she comes to look, once at each rock, with wings spread in front of you, then slips off behind it. As a `friend` she flies beside you and shoots raiders in front of her | `long_shots`; `place`: stays there until you are within 200 m |
| `fergus` | Hides in the nearest cloud with a false bell; from half hull comes to yours. Whoever goes to his bell gets no opening from the attack that follows. States `hide`, `comes_out`, `goes_home` (after that attack, for his "Sorry") | |
| `maud` | Flight 26. Strikes whoever is slow or beneath her, open while she climbs back beneath you. Three parts of her hull: `part`, signals `part_begun(part)` and `good_moment_came(number)` | `part`: begins there |
| `raider` | `gannet` dives at your tail, `wren` is small and near, `heron` shoots where your circle takes you | `bird`; `ignores_you` with `target` (20): a thief. Put him ahead of her on her course, 14 m to one side. State `approach`, he drops back; `warn`, whistle, then beside her for `raider.steal_time`; `home` for good, signal `flew_home`. One hit by you before that and he has nothing |
| `guarded` | Flight 20: Ilka. Notices nothing. Each theft (`robbed()`) or volley that hits costs a third; signal `volley_hit(count)`; `mend()` after a wave | `path`, `loop`, `speed` |
| `follower` | Flies your path in your wake. `state`: `with`, `fading`, `lost`. `wait_here()`: circles (`waits`, state `lost`) until you pass close by or `join()` calls him to the end of the line | `behind`, `reach`, `torn` |
| `lost` | Rings in cloud, answers, bolts once. `state`: `calling`, `bolting`, `found`; then give the kite a `follower` | `place` |
| `patrol` | Must not see you: `sees` 0 to 1, `state` `flying`, `looking`, `caught` | `path`, `loop`, `speed`, `looks` (`around`, `ahead`, `back`), `lamp` (false: a mirror), `kind` |

## What others can use

- **Events:** `attack_warned(rival, target)` pennant up and whistle; `attack_ended(rival)` pennant down, once for each `attack_warned`; `attack_dodged(target, rival)`; `kite_opened(rival, longest seconds)`; `kite_closed(rival)`. An opening ends with `kite_closed`: the seconds are only the longest it can last.
- **On the pilot** (`kite.pilot`): `state`, `open`, `head_on`, `aim`, and the signals `state_changed`, `warning_ended`, `volley_begun`, `passed`. Barnaby also `rolled`, `roll` (0 to 1, for turning his kite round itself) and `in_sun()`.
- `target` is the player, unless the flight names another kite: `"target": "barnaby"`. `"friend": true` fights the player's enemies. `"introduces_himself": false` leaves out the showing off. With it, his first volley never hits, whatever the player does: each bolt passes just beyond the furthest place he could reach (`_wide_of_you`).
- **Taking turns:** rivals with the same target raise one pennant at a time, `fight.next_warning` after the last volley, never while one of them is open. The last one lets the others go first.
- **Out of the sun** (from flight 6, or `"surprise": true`): whoever hits him with the sun behind dazzles him. State `dazzled`, open for `later.surprise_open_time`. The flight sets `sun` on every pilot.
- **Busy is open** (from flight 16, or `"busy_is_open": true`): whoever attacks somebody else than the player is open to the player, from his dive until he has passed. Two hits before his volley, and he breaks off: `state_changed(…, "gain", "driven off")`. His `target_name` may be changed at any time, "" is the player.
- **Second turn:** with `habit_at` below his start hull his hull stops there once (`hull_floor`), the opening ends and he climbs away.
- `warm_air` is the flight's whole "air". `waits_above` uses its warm columns, Fergus its clouds.

## Habits for second turns

A flight switches one on by name. Whoever builds the kite calls `pilot.setup(entry)` with these fields, before the kite's first tick:

| Field | Means |
|---|---|
| `habit` | `waits_above`: over the warm air nearest to you until you are within 40 m of his height, or for 30 s; no flight uses it now. `comes_to_bell`: silent at `place` until you ring within 400 m, then he comes; after 60 s he comes anyway. `guards`: round `place`, attacks within 220 m of it, turns back beyond 350 m; your bell draws him off for 15 s |
| `habit_at` | From which share of his hull on: 0.5 is half hull. Without it from the start |
| `place` | `[x, y, z]` in metres in the world, for the last two |
| `start_hull` | Share of his hull after a checkpoint, such as 0.5 |

`pilot.habit`, `habit_at` and `place` may also be changed during a fight. The numbers are in `habits.json`.

## How he works with flight/kite.gd

- The kite shoots when he asks `fire`, along `bolt_direction()`, with `bolt_damage()`. Only his `target` can be hit.
- `Events.bolt_hit` tells him what hit: more than `dodge.clean_dodge_max_hits`, and it was no clean dodge.
- While `open` is true your bolts count `open_multiplier` times.
- Once he has fallen the kite asks `fall(kite, delta)` instead of `think`: he sinks in circles and rings.
- He sets his own hull when he starts, gives you `clean_dodge_refill` shots, and adds `extra_pull` to `model.speed`.

## Checks

`node kitewake/tools/test.mjs --own kitewake/pilots --only pilots`. The table of simulated players: `node kitewake/tests/pilots_duels.mjs 8`, add `beginner barnaby` for one player against Barnaby, or `"" waits_above` for flight 3's second turn. Flights 3 and 6 in the real sky: `test_pilots_real_flights.gd`, only when asked; "finished" there includes new tries after a fall. The simulated players are guesses: they compare numbers, they do not say whether it is fun.
