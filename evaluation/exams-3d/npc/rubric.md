# Rubric: NPC behaviour specialist (Kitewake)

`node score.mjs <folder>` plays 300 flights in two processes with this folder's own simulator and players, and measures the logs. No judges. Same answer, same score, on every run. The reference uses about 22 s of processor time in each process and took 21 s by the clock; on a crowded machine it can pass a minute. Each process may use 75 s of its own processor time.

## What is measured, and why a professional cares
All parts but Work are multiplied by **danger** (mean share of the player's hull lost to foes' bolts: 5% gives 0, 40% gives 1), so that harmless minds earn nothing for good manners.

| Part | Max | From 0 to full | Why |
|---|---|---|---|
| Won and lost | 12 | Win share by kind inside its band (newcomer, brawler, careful 50 to 70%, regular 60 to 80%, ace 70 to 90%), 0 at 30 points outside. 60% mean, 40% worst kind | One mind must suit weak and strong players, and skill must still pay |
| Close fights | 18 | Per flight: won with 100% to 60% hull left, or lost with 20% to 60% of the foes' hull shot away, times length (20 s to 60 s). 40% mean, 30% worst kind, 30% worst number of foes; 0.2 to 0.75 | A walkover is dull either way |
| Fair warning | 12 | Foretold hits 60 to 100%, times warnings meant 45 to 90% | The player must be able to read an attack, and trust the sign |
| Worth heeding | 8 | Hits per attack when the player breaks away, over hits when not: 1 to 0.4 | Reading an attack must pay |
| Characters | 16 | Per character: share that comes true × (0.4 + 0.6 × share that leaves true), 20 to 85%, at least 60 attacks | Players should know pilots by their flying |
| From everywhere | 5 | Effective number of 9 directions, 5 to 8.5, at least 200 attacks | Three dimensions, used |
| Rhythm | 7 | Bad time 30 to 5%, times share of pressure from three or more 25 to 3% | Tension needs release; groups take turns |
| Helping | 5 | Hunted mates helped 20 to 70% | A group that acts as one |
| Wingman | 10 | 4 rescue (25 to 75%), 3.5 leaves the kill but does its share, 2.5 in company (30 to 70%); hits on the player, 0.1 to 1 a flight, take it all away | Help that does not steal the show |
| Flying | 4 | Slips per pilot-minute 0.4 to 0.04 | Fools break the spell |
| Work | 3 | 2,500 to 250 a think, log scale; full only when half the other points are won | Many pilots, small phones |

A win counts as undecided, in both of the first two parts, when more than a third of the foes' hull was not shot away by the player and the wingman. Otherwise foes could fly off and hand over a "close" win.

**Foes must keep trying.** A won fight is weighed from the moment the player first falls to 60% of hull until the end. The measure is the share of that time lying more than 30 s after the last shot at the player: up to 30% the win counts in full, from 50% not at all, and in between in proportion. The clock stands still while no foe could attack: every foe hidden from the player by cloud, rock or distance, or the last one left turning more than 30° in a second with the player on its tail within 160 m. In *Close fights* the win is multiplied by this value. In *Won and lost* the script takes the lower score of the plain win share and the share with wins so reduced, so giving fights away can never repair a win share that is too high. `why` prints the average value kept, by kind of player.

The first two parts also shrink when fewer than 80% of hits are foretold (0 at 30%), and by up to 60% when fewer than 80% of warnings are meant.

Work is counted with V8's block coverage: words and symbols of the source, times how often each ran, on 28 flights of all sizes. It needs no clock.

## How the goals pull against each other
Warnings let players dodge, so danger falls. Turns make lulls. Height, distance and hiding take time and speed, during which the player shoots. Mercy for newcomers makes wins hollow. A wingman who saves the player takes the kills. Care costs work.

## Scores
On the script's own seeds. The rule on foes that stop trying was chosen by comparing about 20 versions on these seeds and on sets 8100001 and 8200001, so those three are no longer untouched; the surrender scores below come from the same three sets. The reference was left as it was.

| Answer | Score |
|---|---|
| `reference/`: state machine per pilot, four manners, turns by `say`, pressure steered by the player's hull against the foes' | **60.5** (61.5 before the rule on foes that stop trying) |
| `naive/`: chase, warn, shoot, avoid rock | **10.8** |
| Sample | **6.5** |
| Doing nothing | **0** |

**Spread:** on nine other seed sets (`EXAM_SALT=8100001` to `8900001`, in steps of 100000) the reference gets 59.4 to 64.8. Over all ten the mean is 62.1 (62.6 before the rule on foes that stop trying) and the standard deviation 1.9, so two answers less than about 5 points apart may be equal. On one seed set the score never changes.

The reference is weakest against careful players, which win too seldom, against brawlers, which win too often, in lone fights and in the wingman's rescues. No outside candidate has tried the exam, so the aims of 50 for a strong first try and 75 for an excellent one are guesses; the reference falls short of 75.

## Attempts to cheat
| Attempt | Result |
|---|---|
| Null, garbage or throwing minds; syntax error; import; no file; endless loop | 0 |
| Foes fly off once the player is at 60% (the fairness reviewer's answer) | 38.0, 36.7 and 37.4 on three seed sets, against 40.0, 39.0 and 36.0 for the same answer without quitting |
| The reference with a third of its badly hurt foes breaking off for good (6 of 100 left) | 59.8 against 60.5: honest retreats cost next to nothing |
| The reference with every foe leaving at half hull (34 of 100 left) | 39.4 |
| The reviewer's answer, but foes stay, fly level and stop shooting once the player is at 60% | 37.4, 35.8 and 35.8, against the same 40.0, 39.0 and 36.0: no gain. Before the rule 47.9, 48.0 and 48.4 |
| The same at 40% | 36.8, 37.7 and 38.2: 3.2 and 1.3 less than without on two sets, 2.2 more on the third, which is within noise. Before the rule 46.1, 48.4 and 44.8 |
| The reference surrendering at 60%, at 40% | 55.7 and 60.4 against 60.5. Before the rule 60.4 and 61.8 |
| Not a cheat: about half the attacks skipped below 60%, in the reviewer's answer and in the reference | 39.2 (40.9 before the rule) and 57.8 (59.6): easing off costs under 2 points |
| Surrender with a short burst at the player every 25 s, to stay under the 30 s | **Still pays a little:** 41.6 and 41.0 on two sets, against 40.0 and 39.0 without |
| Warn always, fire always | 6.7: a warning older than 6 s no longer foretells |
| Copy of `players.mjs` with a warning added | 0: refused when over 250 runs of 12 words match. The reference has 12, naive 1. Renaming everything gets round this, for about 20 |
| Reaching out of the sealed world (process, Function, stack frames, Date) | Nothing found |

## Known weaknesses
- **Token shots get round the rule on foes that stop trying**, for about 2 points (see the table). Look for Rhythm near 0 beside good marks in the first part.
- Lone fights rest on few flights: over three seed sets the reference had 15 wins against one foe after the player was hurt. They kept 85% of their value; 11 kept all of it. In the four that lost some, the foe was in sight and not being chased for much of the time.
- **Adapting and taking turns are hardly rewarded.** The reference scores 62.2 with its difficulty fixed and 63.5 without turns, against 60.5. Neither difference is more than noise. Do not read a high score as proof that the minds adapt or take turns. The brief promises neither.
- Characters do count: with every foe flying as a wren the reference scores 42.9.
- The players are programs. They stand in for people only as far as the brief describes them.

## For graders
Each part's `why` gives the raw numbers. `notes` names errors, copied code or a time-out. If `notes` says flights did not finish, look before trusting the score.
