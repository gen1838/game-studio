# Pilots

`rival.gd` is the first rival; `barnaby.gd` is built on him. A flight's file names them: `"pilot": "rival"`, `"pilot": "barnaby"`. Numbers: `rules/numbers.json`, then `habits.json`. The states are explained at the top of `rival.gd`.

## What others can use

- **Events:** `attack_warned(rival, target)` pennant up and whistle; `attack_ended(rival)` pennant down, once for each `attack_warned`; `attack_dodged(target, rival)`; `kite_opened(rival, longest seconds)`; `kite_closed(rival)`. An opening ends with `kite_closed`: the seconds are only the longest it can last.
- **On the pilot** (`kite.pilot`): `state`, `open`, `head_on`, `aim`, and the signals `state_changed`, `warning_ended`, `volley_begun`, `passed`. Barnaby also `rolled`, `roll` (0 to 1, for turning his kite round itself) and `in_sun()`.
- `target` is the player unless a flight sets another kite.

## How he works with flight/kite.gd

- The kite shoots when he asks `fire`, along `bolt_direction()`, with `bolt_damage()`. Only his `target` can be hit.
- `Events.bolt_hit` tells him what hit: more than `dodge.clean_dodge_max_hits`, and it was no clean dodge.
- While `open` is true your bolts count `open_multiplier` times.
- Once he has fallen the kite asks `fall(kite, delta)` instead of `think`: he sinks in circles and rings.
- He sets his own hull when he starts, gives you `clean_dodge_refill` shots, and adds `extra_pull` to `model.speed`.

## Checks

`node kitewake/tools/test.mjs --own kitewake/pilots --only pilots`. The table of simulated players: `node kitewake/tests/pilots_duels.mjs 8`, add `beginner barnaby` for one player against Barnaby. The simulated players are guesses: they compare numbers, they do not say whether it is fun.
