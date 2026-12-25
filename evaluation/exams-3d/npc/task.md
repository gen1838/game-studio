# Minds for the pilots of Kitewake

In the 3D game Kitewake, people fight among floating islands in kites: small sailing craft that fire bolts forward. Diving gains speed, climbing costs it, warm air lifts, an island's lee sinks.

You write the minds of the computer's pilots: one to four foes against the player, and sometimes the player's wingman. Good opponents give every player a fight they can read and answer, against someone they recognise, open to the end.

**Deliver one file: `minds.mjs`** in your folder. A hidden script plays 360 flights in this simulator, varied as told below, and scores from 0 to 100. You have about 40 minutes.

## The files, in `fixtures/`
- `flight.mjs`, `sky.mjs`: the simulator, the last word on every rule.
- `players.mjs`: the simulated players. Copying their code scores 0.
- `fly.mjs`: flies, prints results and processor time against the limit, writes logs. Options: first lines.
- `host.mjs` runs a minds file; `sample-minds.mjs` shows its shape.

## The interface
`export function createMind(about)` is called once per pilot per flight and returns `{ think(senses) }`, called 10 times a second. Positions are metres, y up, `dir` a unit vector.

`about`: `id`, `side` (`'foe'` or `'friend'`), `character`, `hull`, `bolt` (hull each of its hits costs), `joins` (second it arrives), `mates` (each with `joins`), `enemies` (count), `barge` (or `null`) and `sky`: `radius`, `ceiling`, `islands` (ellipsoids), `clouds` (spheres), `warm` (columns), `wind`, `sun` (direction towards it).

`senses`:
- `t`, and `me`: `pos, vel, dir, speed, hull, stalled, loaded, lift`.
- `seen`: kites in sight, with `id, side, player, barge, pos, vel, dir, hull` (share left, in fifths), `warn, stalled`. Sight reaches 700 m, to 130° from the nose. Rock and over 20 m of cloud block it, so does the sun, within 9°, beyond 60 m.
- `heard`: `id, dir` of enemies who warn within 250 m, unseen.
- `shots`: enemy bolts about to pass close. `hits`: bolts that just struck.
- `said`: what mates said last time.

`think` returns `{ steer, aim, fire, warn, brake, say }`, or `null` to carry on. `steer` is the direction to fly. `aim` may differ from the nose by 8°. `warn` shows a red pennant and blows a whistle. `brake` runs from 0 to 1. `say`: up to 120 characters for mates.

Minds are sealed off: no imports, clock, files or shared variables. `Math.random` is seeded. 20 throws put a mind to sleep. Each half of the flights may use 75 s of processor time (sample: 11), 0.42 a flight.

## The rules that matter most
- Level flight settles near 34 m/s. Below 14 m/s a kite stalls and falls until it reaches 20. It turns tightest near 30 m/s, and hard turns cost speed.
- Bolts fly 150 m/s for 1.9 s, one every 0.45 s, with 1° of spread. They hit within 2.5 m of a kite's centre, the player's within 4 m. A hit costs 1 hull, or 2 from a lone foe.
- The player has 10 to 20 hull, the wingman 8, each foe 14, 8, 6 or 5 when there are one to four in all. Two or three are twice as common as one or four.
- Rock costs 3 hull, a bump 1 each, the sea everything. Your pilots leave 900 m from the centre.
- **Late arrivals:** in a third of flights with two foes or more, one or two join after 20 to 80 s, or once the others are gone.
- **Barge:** in a third of flights the foes escort an unarmed barge of 20 hull, circling at 15 m/s; bolts hit it within 6 m.
- The player wins when no foe is left or the barge is down, and loses when down. After 240 s it ends undecided. A win is undecided too unless the player's side shot away two thirds of the foes' hull, or of the sunk barge's; so is a loss if the wingman shot away over a third of the player's. Hull that a side shoots from itself never counts as lost.

## The players
Minds are not told whom they face. Each player has:

**Hands**, spread evenly from beginner to ace, whatever the temper. They react after 0.7 s down to 0.2 s, and aim 3.4° down to 1° off. Beginners also lead too little and dodge weakly.

**A temper**, one of five, 72 flights each:

||Heeds a warning|Breaks away when hit / tailed|Fights|The barge|
|---|---|---|---|---|
|Newcomer|55%|35 / 35%|the nearest|like any other|
|Brawler|15%|45 / 40%|one foe until it is down or out of sight|only when alone with it|
|Careful|95%|90 / 70%|the most alone; within 100 m slides aside unless lined up|when no foe is within 200 m|
|Regular|75%|80 / 70%|the handiest|gladly|
|Ace|95%|90 / 95%|who threatens it or is nearly beaten; beyond 260 m climbs first|unless threatened|

**A mood**, once below half hull: a third stay calm, a third grow angry (heed no warning, hardly break away when hit, never hide), a third are shaken (aim half as badly again, always break away).

All fly at their target and shoot when lined up, from 130 m (brawler) to 230 m (careful). Breaking away is a corkscrew across the line of fire for about 2 s. They weigh a warning once, on first noticing it within 330 m. If no bolt comes near them within 4 s, they heed that pilot 30% less; a true warning restores most of it. About once a second they look for a foe on their tail within 130 m; breaking from one, they brake hard in 40% of cases.

Below some hull (careful 65%, newcomer and regular 35%, ace 25%, brawler never), with a foe within 260 m and a cloud within 420 m, they hide in it for 9 to 15 s, then not for 20 s. After 5 to 9 s close by without shooting they fly straight out for 3 s.

Half the groups face a player with a wingman. Weathers: fair, cloudy, crowded with islands, windy, bare.

## The characters
**Attack:** a run of shots at the player with gaps under 3 s. **Hunted:** an enemy has kept behind it for 1.5 s, within 160 m, nose within 20°; its answer must come within 6 s.

- **Gannet.** *Comes* from 35 m or more above the player and 20° up. *Leaves:* 30 m above again within 10 s of its last shot. *Hunted:* dives 30 m.
- **Wren.** *Comes* close: the middle shot by range is from under 80 m. *Leaves:* stays within 140 m for 8 s after its first shot. *Hunted:* turns through 270°.
- **Heron.** *Comes* no closer: the middle range is over 130 m. *Leaves:* never within 90 m for 8 s after its first shot. *Hunted:* climbs 25 m.
- **Owl.** *Comes* from hiding: cloud, rock or sun hid it from the player for 1 s in the 10 s before its first shot. *Leaves:* hidden for 1 s within 10 s of its last. *Hunted:* hides for 0.8 s.

## The points
**Taken for granted.** These earn nothing, but multiply everything: danger (the player loses on average 40% of their hull to foes' bolts; at 5% the score is 0), hits foretold (90%; at 40% 0), warnings meant (75%; at 30% 0), and few crashes, bumps and stalls (these by half): 0.1 a pilot-minute; from 0.6 half is lost. A hit is **foretold** when the shooter's warning had shown, seen or heard, for 0.7 to 6 s. A warning is **meant** when a shot at the player follows; long ones are judged in pieces of 4 s, each with 1 s of grace. A shot is **at the player** when aimed within 12° of where it would meet them, from under 300 m.

|Points|What|Full|Nothing|
|---|---|---|---|
|28|**Close all the way.** Per flight: share of all hull lost while the sides stood within 20 points of each other; times how low the winner ends (40% full, 80% nothing); times length (20 to 60 s). Undecided: 0.|0.7|0.1|
|6|**Skill pays.** The weakest third by hands win 40 to 55%, the middle 55 to 70%, the strongest 70 to 85%.|inside|20 points outside|
|9|**No gifts.** Shots at a player who is not breaking away hit, or pass within 6 m.|85%|50%|
|6|**Worth heeding.** Hits per foretold attack when the player breaks away, against when not (at least 0.6, or it counts less).|a quarter|the same|
|13|**Characters attacking.** Attacks, fairly warned, that come and leave true.|90%|30%|
|7|**Characters hunted.** Answers true to character.|90%|30%|
|8|**Covering.** When the player hunts a foe or the barge (from any side), another foe attacks the player within 5 s, fairly warned.|90%|40%|
|6|**Wingman to the rescue.** Shoots within 5 s at a foe who hunts the player.|85%|40%|
|2|**Wingman helps the weak.** Its share of the side's hits is higher with the weakest third than the strongest; 15 to 40% overall.|25 points|0|
|4|**Wingman in company.** In the player's sight, 25 to 250 m away.|85%|40%|
|4|**Breath.** Time in lulls beyond 12 s (no warning within 330 m, no shot at or by the player), or under pressure beyond 10 s without a 2 s pause. Three or more foes at once cost too.|3%|20%|
|4|**Building up.** Pressure on the player in the last third of a flight, against the first.|1.1 times|0.6|
|3|**Work.** Words and symbols of your code carried out per think. Counts only for good minds.|250|2,500|

A side's share of hull is what is left of it: for foes, all together, late ones included; with a barge, the lower of theirs and its own. A wingman who hits the player once a flight loses all its points.
