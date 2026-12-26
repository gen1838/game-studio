# Brief: the wardens of Low Tide

*Low Tide* is a top-down night game. The player gathers glowing shells on a walled salt marsh and carries them back to a boat. A small squad of wardens walks the marsh and tries to stop them. Wardens cannot be killed. The marsh, the movement, the blows and the senses are finished. **The wardens have no minds yet. Please write them.**

Deliver one file in this folder: `npc.js`. Every warden runs its own copy of it. A two- or three-line `NOTES.md` on what you chose and what is still weak is welcome, but only `npc.js` is played.

You have Node 22 and everything in `sim/`. Nothing can be installed, and there is no web. Plan for 20 to 30 minutes. Measure as you go: `run.js` tells you what happened, not whether it was good.

```
node run.js npc.js --player regular --map sheds --seed 1     # plays one night, prints what happened
node run.js npc.js --quiet --trace night.json                # one summary line, plus every tick in a file
```

`example-npc.js` shows the interface with a warden that only walks its beat. `run.js` shows how to load the simulator from your own test script (start it with `node --expose-internals`).

We will play your wardens on marshes, seeds, squads and players you have not seen, plus a few staged situations. The three players and three marsh styles in `sim/` are only samples:
- **Players** also differ in what they are after. Some creep and lie low in reeds, some throw pebbles to mislead you, some shut every gate, some come looking for a fight, some take the shells in an odd order, and some start again as a different player halfway through a night (a friend takes the pad, or a shy one finds their nerve). The traits are explained at the top of `sim/player.js`.
- **Squads** have 2 to 7 wardens, and may be all reeves or all slingers.
- **Marshes** run from about 32 by 20 to 56 by 34 tiles (`makeMap` takes options), with 5 to 7 shells.

Change anything in `sim/` for your own tests, but we use our own copy.

## What we want players to feel

Points out of 100 are given after each heading. Reaching an aim stated below is good; the best marks need most nights to go well, not just the average.

**1. A close night, whoever is playing (28).** The player starts with 6 hearts. A good night ends *home, with three or four hearts lost, spread over the night*. Losing two or five is about half as good; losing one, or none, is dull. Being downed is a bad night, and so is still being out there when dawn comes at 300 seconds. Three or more hits within 15 seconds feels like a mugging, and a night with no hit in its second half fizzles out; both take something off. We judge you heavily on the group of players you serve worst (first-timers, steady players, players who change, experts), and separately on squads that are small or all of one kind. There is no difficulty menu. The wardens must read the player from what they see and feel, and notice when that changes.

**2. Fair blows (8).** Every blow has a wind-up, and you choose its length. A blow that lands is fair when all of these hold:
- The player could see the warden for the whole time needed to read the wind-up and act. A first-timer needs about 1.2 seconds from the start of the wind-up to the hit, an expert about 0.6.
- The player had already seen that warden wearing its hunting face for a second or so.
- It did not land within 1.5 seconds of the last hit.

Two wardens' blows arriving at the same instant (within about 0.3 seconds) also feel cheap, even if they miss. One after another is good play.

The player's screen reaches 10 tiles left and right, and 7 tiles up and down. Walls hide a warden; reeds and shut gates do not hide it from the player.

**3. A squad that uses the ground (20).**
- When two or more hunt together they should come from clearly different sides and not bunch up (closer than about 1.4 tiles). No more than two should be winding up, or standing within arm's reach, at once.
- Some players run round and round a block, always away from the nearest warden and a little faster than any of you. Trailing them never works. Close them in.
- **The last run home should be the best part of the night.** Once the last shell is taken, we want the player hunted, to find a warden between them and the boat, and to have to deal with at least one real blow before they get there. But nobody should loiter by the boat all night waiting for it (within about 5 tiles, not hunting, while more than two shells are left). The squad should be there because it judged that the player was nearly done.

**4. A cast the player can learn (18).** Every warden has a `temper`, whatever its kind. After a few nights a player should be able to tell them apart with the names hidden, and use it against them:
- The **hothead** strikes most often, clearly more than the others, and has the quickest wind-up.
- The **sentry** has the slowest wind-up, about half a second longer than the hothead's. It fights, but it does not leave its ground: it stays within 10 tiles of some point of its beat. A player can escape it by leaving.
- The **fox** does not follow. It gets in front of a moving player and shows its hunting face there. Its wind-up lies between the other two.
- Experts learn each warden's own timing, and we want them to be able to. One warden's wind-ups should change little from one to the next (0.1 seconds or so); let them drift as you learn about the player. Surprise should come from place and teamwork, not from a random beat.

**5. They recover, and are not fooled twice (8).**
- Players can shut gates, and gates open again by themselves later. A shut gate can be seen through but not walked or struck through. If there is another way round, take it promptly. If there is none, wait sensibly instead of grinding against the bars, and get going again soon after the way opens.
- Some lanes are one body wide. When wardens meet there, somebody must give way so that everybody gets where they were going.
- A nearby noise should bring one or two wardens to look, not everybody. A pebble sounds just like running feet. The same trick from the same place should have stopped working by the fifth time, without making anyone deaf to a noise from somewhere else.
- When the player vanishes, search widely and in different places for a while. Aim to be back on the full beat in under a minute.

**6. Rhythm, nerve and real danger (13).**
- Pressure should come in waves. More than about 25 seconds of being chased with no let-up is exhausting. More than about 30 seconds with nobody after you is dull. A player who is downed never got a rhythm.
- A limping player must still be in danger. If the wardens only pretend from then on, players notice. While they limp we want about one honest blow every half minute: one that hits, is dodged, or comes within a tile. Close shaves count.
- A warden may change its mind, but should not dither: aim for no more than about three changes of face per warden per minute, and few about-turns.
- A ready, hunting warden standing next to a visible player for more than six seconds while nobody strikes looks broken.
- Shouting is good. More than about 30 shouts a minute from the squad is a racket.

**7. Cheap (5).** The simulator counts work the same way every run: each loop turn and each function call in your code costs 1, `api.sight` costs 3 and `api.path` costs 150. Aim for the *whole squad* to average 100 or less per tick, with the worst ticks under 350. Four times that cannot ship. Loading may cost up to 60,000 for each warden.

These goals pull against each other. Choose well, not perfectly. Wardens that leave the player alone earn nothing for being fair, tidy, full of character or cheap.

## The interface

`npc.js` is one plain script without `require`:

```js
module.exports = function create(info, api) { return { tick(sense) { return action; } }; };
```

Each warden gets its own sealed copy. Nothing is shared between copies except through `say`. There is no clock, and `Math.random` is seeded. If a tick throws an error or uses more than 200,000 work, that warden does nothing for that tick.

One tick is 0.1 seconds. Distances are in tiles. `y` grows downward. Angles are radians, as in `Math.atan2(dy, dx)`.

**`info`** (once)
| field | meaning |
|---|---|
| `id`, `kind`, `temper` | your number (0, 1, 2...), `'reeve'` or `'slinger'`, and `'hothead'`, `'sentry'` or `'fox'` |
| `spawn`, `beat` | where you start, and the points of the round you walk when nothing is going on |
| `squad` | `[{id, kind, temper}]`, everyone |
| `map` | `w`, `h`, `rows` (text: `#` wall, `.` floor, `"` reeds, `G` gate), `gates [{id,x,y}]`, `shells [{x,y}]` (where they lay at dusk), `boat` |

**`sense`** (every tick) is all this warden can know:
| field | meaning |
|---|---|
| `t` | tick number |
| `me` | `x`, `y`, `facing`, `state` (`ready`, `windup`, `recover`, `stagger`), `bumped` (`null`, `'wall'`, `'gate:2'`, `'npc:1'` or `'player'`: what stopped your last step) |
| `player` | `null` when you cannot see them, otherwise `x`, `y`, `vx`, `vy` (tiles per tick), `facing`, `look` (`fresh` 5-6 hearts, `hurt` 3-4, `limping` 1-2), `act` (`still`, `walk`, `run`, `dodge`, `swing`, `reel`) |
| `mates` | wardens you can see: `id`, `kind`, `x`, `y`, `state`, `mood` |
| `noises` | `kind` (`steps`, `fight`, `gate`, `shell`), `x`, `y`: roughly where, less exact the further away. A pebble makes `steps` |
| `heard` | shouts since last tick: `from`, `x`, `y`, `t`, `msg` |
| `gates` | gates you can see: `id`, `open` |
| `shells` | numbers (positions in `info.map.shells`) of shells you can see still lying there |
| `last` | how your last blow ended, told once: `hit`, `missed`, `dodged`, `hit-mate`, or `countered` (the player knocked you down) |

A warden sees 10 tiles ahead in a 120-degree cone, and 2 tiles all round. Walls block sight. Reeds hide whatever is in or behind them from more than 2 tiles away.

**`action`** (all fields optional)
| field | meaning |
|---|---|
| `move: {x,y}`, `speed` | step straight toward this point, `'walk'` (0.16 a tick) or `'run'` (reeve 0.34, slinger 0.30). You steer; bodies slide along walls but do not find their own way |
| `face: {x,y}` | turn toward a point (you otherwise face where you walk) |
| `mood` | the face the player sees over your head: `calm`, `curious`, `hunting`, `searching`. It stays until you change it |
| `strike: {windup}` | start a blow; `windup` is 4 to 25 ticks. You stand still while winding up, but can turn with `face` |
| `cancel: true` | give up a wind-up (a reeve can until 3 ticks before the end) |
| `aim: {x,y}` | slingers: where the stone goes, read at the tick of release; otherwise straight ahead |
| `say: anything` | a shout, up to 300 characters of JSON. Wardens within 14 tiles hear it next tick. At most one every 5 ticks |

- **Reeve.** The last 3 ticks are a lunge of about 0.4 tiles a tick in the direction faced, then the hook reaches 1.3 tiles in front. Recovers for 10 ticks.
- **Slinger.** The stone flies 0.8 tiles a tick for up to 10 tiles, and hits the first body in the way, wardens included. Recovers for 14 ticks.
- **Player.** Walks 0.25 a tick, sprints 0.4 in short bursts, and can dodge: untouchable for 5 ticks, then not again for 10. Experts learn each warden's wind-up and dodge on time. A player who sees a reeve recovering may knock it down for 2 seconds. A hit costs one heart, and nothing can hurt them for 0.8 seconds after.
- A warden's body is 0.7 tiles wide. Two wardens cannot stand in the same place, nor pass each other in a lane one tile wide.

**`api`**
- `api.path(from, to, {avoid: [gateIds]})` gives a list of points `[{x,y}...]` from start to goal, or `null` if there is no way. It knows walls, but treats every gate as open unless you list it in `avoid`.
- `api.sight(a, b)` is true if nothing blocks the view from a to b, whichever way you face.
