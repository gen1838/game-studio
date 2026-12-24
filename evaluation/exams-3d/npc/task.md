# Minds for the pilots of Kitewake

In Kitewake, a third-person 3D game, islands float above a sea of cloud and people fight over the air lanes in kites: small sailing craft that fire bolts forward. Diving gains speed, climbing costs it, warm air lifts, the lee of an island sinks.

You write the minds of the computer's pilots: one to four foes against the player, and sometimes a wingman beside them. A good opponent gives players of every kind a fight worth having: they can read it, answer it and tell who it was, with few long lulls and seldom three foes at once.

**Deliver one file: `minds.mjs`** in your folder. A hidden script plays 300 flights with it, in the same simulator with the same players on other seeds, and scores them from 0 to 100. You have about 30 minutes.

## The files, in `fixtures/`
- `flight.mjs`, `sky.mjs`: the simulator, the last word on every rule.
- `players.mjs`: the simulated players. Copying passages of their code scores 0.
- `fly.mjs`: flies, prints results and writes logs; its first line shows the options.
- `host.mjs` runs a minds file; `sample-minds.mjs` shows its shape.

## The interface
`export function createMind(about)` is called once per pilot per flight and returns `{ think(senses) }`, called 10 times a second. Positions are metres, y is up, `dir` is a unit vector.

`about`: `id`, `side` (`'foe'` or `'friend'`), `character`, `hull`, `bolt` (hull each of its hits costs), `mates`, `enemies` (count) and `sky`: `radius`, `ceiling`, `islands` (ellipsoids), `clouds` (spheres), `warm` (columns), `wind`, `sun` (direction towards it).

`senses`:
- `t`, and `me`: `pos, vel, dir, speed, hull, stalled, loaded, lift`.
- `seen`: kites in sight, with `id, side, player, pos, vel, dir, hull` (share left, in fifths), `warn, stalled`. Sight reaches 700 m, to 130° from the nose. Rock and over 20 m of cloud block it, and so does the sun, within 9°, beyond 60 m.
- `heard`: `id, dir` of enemies who warn within 250 m, unseen.
- `shots`: enemy bolts about to pass close. `hits`: bolts that just struck.
- `said`: what mates said last time.

`think` returns `{ steer, aim, fire, warn, brake, say }`, or `null` to carry on. `steer` is the direction to fly. `aim` may differ from the nose by 8°. `warn` shows a red pennant and blows a whistle. `brake` runs from 0 to 1. `say` is up to 120 characters for your mates.

Every mind is sealed off: no imports, clock, files or shared variables. `Math.random` is seeded. A mind that throws 20 times falls asleep. Each half of the flights may use 75 s of processor time; the sample needs 8.

## The rules that matter most
- Level flight settles near 34 m/s. Below 14 m/s a kite stalls and falls until it reaches 20. It turns tightest near 30 m/s, and hard turns cost speed.
- Bolts fly 150 m/s for 1.9 s, one every 0.45 s, with 1° of spread. A bolt hits within 2.5 m of a kite's centre; the player's, which are helped, within 4 m. A hit costs 1 hull, or 2 from the heavier bow of a lone foe.
- The player has 16 hull, the wingman 8, each foe 14, 8, 6 or 5 when there are one to four.
- Hitting rock costs 3 hull, a bump 1 each, the sea everything.
- Your pilots leave the flight 900 m from the centre.
- The player wins when no foe is left, and loses when down. After 240 s the flight ends undecided. **A win is undecided too** if more than a third of the foes' hull was not shot away by the player and wingman.

## The players
Sixty flights each, in five weathers (fair, cloudy, crowded with islands, windy, bare), against one to four foes. Half have a wingman.

||Reacts after|Aim error|Heeds a warning|Breaks away when hit / tailed|Fights|
|---|---|---|---|---|---|
|Newcomer|0.7 s|3.4°, leads too little|55%|35 / 35%|the nearest; dodges weakly|
|Brawler|0.4 s|2.3°|15%|45 / 40%|one foe until it is down or out of sight|
|Careful|0.4 s|2.1°|95%|90 / 70%|the most alone; within 100 m slides aside unless lined up|
|Regular|0.35 s|2°|75%|80 / 70%|the handiest|
|Ace|0.2 s|1°|95%|90 / 95%|who threatens it or is nearly beaten; beyond 260 m climbs first|

They sense what a pilot senses. They fly at their target, lead it, and shoot when lined up, from 130 m (brawler) to 230 m (careful). Following within 75 m they brake to stay behind; within 30 m they veer off.

To break away is to corkscrew across the line of fire for about 2 s. They weigh a warning once, when they first notice it, within 330 m, unless already breaking away. If they then neither see a bolt coming nor are hit within 4 s, whoever shot, they heed that pilot 30% less; a true warning restores most of it. They answer hits at most every 2.5 s. About once a second they look for a foe on their tail within 130 m; in two of five breaks from one they brake hard.

Below some hull (careful 65%, newcomer and regular 35%, ace 25%, brawler never), with a foe within 260 m and a cloud within 420 m, they hide in it for 9 to 15 s, then not for 20 s. After 5 to 9 s within 140 m of their target without shooting they fly straight out for 3 s. When they see nobody they look where they last saw someone, then circle in warm air. They avoid rock and sea, dive when slow, and turn back 770 m from the centre.

## The characters
Foes are measured per attack: a run of shots at the player with gaps under 3 s.

- **Gannet** falls from above. *Comes:* first shot from 35 m or more above the player and 20° up. *Leaves:* within 10 s after its last shot it is 30 m above again.
- **Wren** fights close. *Comes:* the middle shot by range is from under 80 m. *Leaves:* stays within 140 m for 8 s after its first shot.
- **Heron** keeps away. *Comes:* the middle range is over 130 m. *Leaves:* never within 90 m for 8 s after its first shot.
- **Owl** strikes from hiding. *Comes:* cloud, rock or sun hid it from the player for 1 s in the 10 s before its first shot. *Leaves:* hidden for 1 s within 10 s after its last.

## The points
Only what happens in the flights is measured, not how the minds decide. Everything is multiplied by **danger**: full when the player loses, on average, 40% of their hull to foes' bolts, nothing at 5%.

A shot is **at the player** when aimed within 12° of where it would meet them, from under 300 m. A bolt is **foretold** when the shooter's warning had been showing, seen or heard, for 0.7 to 6 s. A warning is **meant** when a shot at the player follows; long ones are judged in pieces of 4 s, each with 1 s of grace.

|Points|What|Full|Nothing|
|---|---|---|---|
|12|**Won and lost as they should be.**|newcomer, brawler, careful win 50 to 70%, regular 60 to 80%, ace 70 to 90%|30 points outside|
|18|**Close fights.** Won with 60% of hull or less, or lost with 60% of the foes' hull shot away. Undecided flights count nothing, nor those under 20 s; from 60 s they count fully.|average 0.75|0.2|
|12|**Fair warning.** Foretold share of hits, times meant share of warnings.|100%, 90%|60%, 45%|
|8|**Worth heeding.** Hits per foretold attack when the player breaks away, against when not (at least 0.6, or it counts less).|0.4 of it|the same|
|16|**Characters.** Attacks that come true to character (40%) and also leave so (100%). Those without fair warning count as untrue.|85%|20%|
|5|**Attacks from everywhere.** Front, side or back; high, level or low (15°): how evenly the nine are used.|as 8.5 of 9|5|
|7|**Rhythm.** Time in lulls beyond 12 s (no foe warns within 330 m or shoots at the player, nor does the player shoot), or under pressure beyond 10 s without a 2 s pause; and pressure from three or more foes at once.|5%, 3%|30%, 25%|
|5|**Helping each other.** When the player is on a foe's tail (within 160 m, nose within 20°, for 1.5 s), a mate attacks the player, with fair warning, within 5 s.|70%|20%|
|10|**Wingman.** Shoots within 5 s at foes on the player's tail (4 points); leaves the final blows to the player (3.5), if it lands 15 to 35% of hits; stays in the player's sight 25 to 250 m away (2.5). One hit on the player a flight costs it all.|75%, 85%, 70%|25%, 50%, 30%|
|4|**Flying.** Rock, sea, bumps and stalls (half) per pilot-minute.|0.04|0.4|
|3|**Work.** Words and symbols of your code carried out per think. Worth something only if the minds are good.|250|2,500|

In the first line, the worst kind of player counts 40%; in the second, the worst kind 30% and the worst number of foes 30%. Both shrink when hits are not foretold or warnings not meant. Fewer than 60 attacks by a character, or 200 in all, count less.

A win the foes stop fighting for counts less in the first two lines, never more. Of the time after the player falls to 60% of hull, the share more than 30 s after the last shot at the player costs nothing up to 30% and the whole win from 50%, excluding time when no foe could attack (all hidden, or the last one turning hard with the player on its tail).
