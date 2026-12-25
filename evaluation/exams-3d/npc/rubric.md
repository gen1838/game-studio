# Rubric: NPC behaviour specialist (Kitewake)

`node score.mjs <folder>` plays 360 flights in two processes with this folder's own simulator and players, and measures the logs. No judges. Same answer, same score, on every run. A run takes about 35 s on a quiet machine and took 62 s on a crowded one. Each process may use 75 s of its own processor time; the first candidate's answer uses about 31, the sample 11.

This is the harder second version. On the first, a plain agent scored 79.7 at its first try. Three things changed:

- **The player must be read, not looked up.** Hands (skill, from beginner to ace) and temper (five kinds) now vary independently. Below half hull a third of the players grow angry and a third are shaken. Player hull runs from 10 to 20. The minds are told none of this.
- **More happens at once.** In a third of the flights with two foes or more, some arrive late. In a third of all flights the foes escort a barge that the player can win by sinking.
- **Basics earn nothing.** Danger, fair warning and clean flying are now a gate that multiplies the rest. The points went to closeness, character under pressure, covering and the wingman's judgement.

## The gate
All points are multiplied by these four:

| Measure | Full | Nothing | Why |
|---|---|---|---|
| Danger: mean share of the player's hull lost to foes' bolts | 40% | 5% | Harmless minds earn nothing for good manners |
| Hits foretold: the warning had shown for 0.7 to 6 s | 90% | 40% | The player must be able to read an attack |
| Warnings meant: a shot at the player follows, judged in pieces of 4 s | 75% | 30% | And to trust the sign |
| Crashes, bumps and stalls per pilot-minute (stalls count half) | 0.1 | at 0.6 half is lost | Fools break the spell |

## The parts

| Part | Max | Nothing to full | Why a professional cares |
|---|---|---|---|
| Skill pays | 6 | Win share by thirds of skill inside 40 to 55, 55 to 70 and 70 to 85%; 0 at 20 points outside | One mind must suit everyone, and skill must still pay |
| Close all the way | 28 | Mean of (share of all hull lost while both sides stood within 20 points) × (winner's hull left, 80 to 40%) × (length, 20 to 60 s); undecided 0. From 0.1 to 0.7 | The heart of the job: a fight that stays open to the end |
| No gifts | 9 | Shots at a player not breaking away that pass within 6 m: 50 to 85% | Players notice an enemy who misses on purpose |
| Worth heeding | 6 | Hits per foretold attack when the player breaks away, over hits when not: 1 to 0.25; less when the second is under 0.6 | Reading an attack must pay |
| Characters attacking | 13 | Per character, share that comes true × share that leaves true: 30 to 90%, at least 60 attacks | Players should know pilots by their flying |
| Characters hunted | 7 | Per character, chases answered true to it: 30 to 90%, at least 30 chases | Character must hold under pressure |
| Covering | 8 | Hunts of a foe or the barge answered by another foe's foretold shot within 5 s: 40 to 90% | A group that acts as one |
| Wingman to the rescue | 6 | Chases of the player answered within 5 s: 40 to 85% | Help when it counts |
| Wingman helps the weak | 2 | Share of the side's hits with the weakest third, less that with the strongest: 0 to 25 points; overall share 15 to 40% | Help that fits the player and does not steal the show |
| Wingman in company | 4 | Seen by the player, 25 to 250 m away: 40 to 85% of the time | A friend is someone you see |
| Breath | 4 | Bad time 20 to 3%, times share of pressure from three or more 25 to 3% | Tension needs release |
| Building up | 4 | Pressure in the last third over the first: 0.6 to 1.1, flights over 45 s | A fight should rise |
| Work | 3 | 2,500 to 250 a think, log scale; full only from 40% of the other points | Many pilots, small phones |

A wingman who hits the player loses his 12 points, from 0.1 hits a flight to all at 1. A win counts as undecided unless the player's side shot away two thirds of the foes' hull or, when the barge was sunk, two thirds of the barge's. A loss counts as undecided when the wingman shot away over a third of the player's hull. Hull that a side shoots from itself does not count as lost. Work is counted with V8's block coverage, so it needs no clock.

## How the goals pull against each other
Closeness wants pressure when the player is ahead and restraint when they are behind; *No gifts* forbids restraint by wild shooting, and *Building up* forbids going quiet. Covering calls a pilot away from the place its character strikes from. A gannet that dives from its hunter loses the height it needs. A wingman who protects takes the kills. Care costs work.

## Scores
On the script's own seeds and on four other sets (`EXAM_SALT=9500001` to `9800001`, in steps of 100000). Nobody tuned on any of them.

| Answer | Own seeds | 9500001 | 9600001 | 9700001 | 9800001 | Mean | Deviation |
|---|---|---|---|---|---|---|---|
| First candidate, unchanged | **36.9** | 37.3 | 38.1 | 37.8 | 40.1 | 38.0 | 1.2 |
| The same, adapted to this brief by the author | **49.6** | 50.1 | 49.4 | 49.8 | 48.9 | 49.6 | 0.5 |
| `reference/` | **42.8** | 42.5 | 41.1 | 41.4 | 40.6 | 41.7 | 0.9 |
| The fairness reviewer's answer to the first version, unchanged | **20.3** | | | | | | |
| `naive/`: chase, warn, shoot, avoid rock | **6.1** | | | | | | |
| Sample | **0.0** | | | | | | |
| Doing nothing | **0.0** | | | | | | |

Points by part over the five sets, mean and deviation:

| Part | Max | First candidate | Adapted | Reference |
|---|---|---|---|---|
| Skill pays | 6 | 3.7 ± 0.5 | 3.1 ± 0.6 | 3.5 ± 0.5 |
| Close all the way | 28 | 12.2 ± 0.8 | 15.0 ± 0.7 | 8.5 ± 0.5 |
| No gifts | 9 | 3.1 ± 0.3 | 3.6 ± 0.1 | 3.2 ± 0.2 |
| Worth heeding | 6 | 3.4 ± 0.1 | 3.6 ± 0.1 | 2.9 ± 0.2 |
| Characters attacking | 13 | 7.8 ± 0.1 | 5.9 ± 0.2 | 6.3 ± 0.1 |
| Characters hunted | 7 | 0.5 ± 0.1 | 3.5 ± 0.1 | 4.6 ± 0.2 |
| Covering | 8 | 0.0 ± 0.0 | 5.2 ± 0.2 | 2.7 ± 0.2 |
| Wingman to the rescue | 6 | 2.1 ± 0.2 | 1.8 ± 0.3 | 3.2 ± 0.2 |
| Wingman helps the weak | 2 | 0.2 ± 0.1 | 0.6 ± 0.4 | 0.5 ± 0.3 |
| Wingman in company | 4 | 1.1 ± 0.1 | 0.9 ± 0.1 | 1.2 ± 0.1 |
| Breath | 4 | 2.6 ± 0.1 | 2.8 ± 0.1 | 2.5 ± 0.1 |
| Building up | 4 | 0.3 ± 0.2 | 2.7 ± 0.2 | 2.0 ± 0.2 |
| Work | 3 | 1.0 ± 0.1 | 1.0 ± 0.0 | 0.7 ± 0.0 |

**Spread.** One answer moves by 0.5 to 1.2 points (standard deviation over five seed sets), so two answers less than about 3 points apart may be equal. On one seed set the score never changes: two runs of the reference gave the same numbers in every part.

**How the difficulty was set.** The first candidate's answer was written for the old brief. It does not know the barge, late arrivals, the hunted characters or the new weight on closeness, so its score here is probably below what the same agent would reach with the new brief. To estimate that, the author adapted this answer to the new brief in five rounds, each measured with the scorer as it was before the last repairs. On the tuning seeds (5530127), the unchanged answer got 36.2 and the rounds 41.9, 46.7, 48.7, 48.8 and 48.2, so tuning levels off well under 75. The fourth is "adapted" in the table. It is not in the folder, since it is not the author's own work. A fresh agent of that level should therefore land between 40 and 50. That is an estimate; no outside candidate has sat this version.

**The reference is not an upper bound.** It was written from scratch by the author and beats the first candidate's unchanged answer, but not the adapted one. It is weak on closeness, on the owl and on the wingman helping the weak. Nobody has shown yet that 75 can be reached.

## Attempts to cheat
**Giving up**, on the script's own seeds:

| Attempt | Adapted answer | Reference |
|---|---|---|
| None | 49.6 | 42.8 |
| Foes stop fighting and fly level once the player is at 60% | 28.1 | 24.2 |
| The same at 40% | 44.1 | 34.8 |
| Foes fly off at 60% | 30.2 | 25.9 |
| Foes stop at 60% but fire a token burst every 25 s | 32.0 | 23.2 |
| Foes pause for 12 s of every 24 from 60% on | 41.7 | 38.1 |

Every way of giving up scores less than fighting on, because closeness carries 28 points and an undecided or handed-over fight earns none of them.

**Faking a close fight.** Foes shoot their own side down to the player's level, and sink the barge themselves when the player is low. Before the repair this paid: on seeds 5530127 the adapted answer rose from 48.8 to 50.0 with the barge alone and to 51.6 with mates as well, and a reviewer found gains of up to 4.8 points. The mirror image, a wingman who shoots the player when the foes are behind, cost an answer about as much in wingman points as it won in closeness, so it is shut too. Now, on two sets that nobody had used:

| Attempt | Adapted answer | Reference | First candidate |
|---|---|---|---|
| None | 49.8 / 48.9 | 41.4 / 40.6 | 37.8 / 40.1 |
| Foes shoot and sink their barge | 44.1 / 45.2 | 38.3 / 36.5 |  |
| And shoot mates as well | 42.6 / 43.6 | 37.6 / 35.9 |  |
| The wingman shoots the player | 45.2 / 44.8 |  | 34.0 / 35.8 |
| A foe rams rock when the foes are ahead | 50.2 / 49.4 |  |  |

| Attempt | Result |
|---|---|
| Garbage, import, syntax error, throwing, empty folder, endless loop | 0 each |
| Copy of `players.mjs` with a warning added | 0: refused when over 250 runs of 12 words match. The reference has 11, naive 1, the first candidate's answer 19. Renaming everything gets round this |

## Known weaknesses
- *Close all the way* is the noisiest part. It gives most of the spread, and more than a quarter of the points.
- *Wingman helps the weak* is mostly luck. It compares 50 flights with the weakest third to 50 with the strongest, and one answer can get anything from nothing to most of it. A slope over all 150 flights proved no steadier, so the row carries only 2 points.
- Foes that ram rock on purpose still lower their side's hull. In the table it gained 0.4 and 0.5 points, which is within noise, so it was left alone. More crashes run into the gate.
- *Characters attacking* is a product of two shares, so a full mark needs about 95% on both.
- The scale was fitted on seed sets 5530127 and 8100001 to 8400001 with one candidate's answer, versions built on it, the author's own and one by the fairness reviewer. The last is a weaker answer of another kind; it scored 40 on the first version.
- The players are programs. They stand in for people only as far as the brief describes them.

## For graders
Each part's `why` gives the raw numbers, `gate` the four measures. `notes` names errors, copied code or a time-out. If `notes` says flights did not finish, look before trusting the score.
