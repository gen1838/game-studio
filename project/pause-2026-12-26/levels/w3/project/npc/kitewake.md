# Kitewake: the other pilots

By `npc`, 2026-12-25. **Decided:** one rival in prototype step 2. **Proposed:** everything else. **Unknown:** whether any of it is fun. Only the first rival (part 6) was simulated, and no person has played it.

## 1. What makes a good opponent

1. **Read:** red pennant and whistle, always both, always before the first bolt. No surprise hits, ever.
2. **Answer:** you slip. In the simulation no bolt landed sooner than 1.67 s after the pennant.
3. **Be paid:** his pennant hangs, he flies straight, and hits count 2.5 times.
4. **Recognise:** you know who it is from the way they fly, before any name appears.

One sign works everywhere: **a pilot who weaves is alert; a pilot who flies straight with a hanging pennant is open.**

## 2. The four who fight

All use the same warning. What changes is the thinking around it.

| | Barnaby | Vesna | Fergus | Maud |
|---|---|---|---|---|
| **Comes** | From the sun, 150 m above you | Level, stays 200 to 260 m away | Out of cloud, 80 to 100 m away | Same height, straight, unhurried |
| **Warns** | 1.3 s, a showy whistle | 1.4 s, the ordinary attack whistle. Her two short notes, like "sor-ry", are only for you as her friend (16) | 1.1 s, the cloud glows red first | 0.9 s, one plain note |
| **Attacks** | 4 bolts of 8, at 60 m/s | 1 bolt of 20 | 3 bolts of 10, at 45 m/s | 3 bolts of 12, only when you are below 24 m/s or beneath her |
| **Leaves** | Down past you, then climbs | Backs away at 34 m/s | Into the nearest cloud, within 5 s | By the shortest way to warm air |
| **If chased** | Rolls, dives, never enters cloud | Keeps her distance, will not turn her back | Hides, rings a false bell | Does not weave. Simply climbs better |
| **Your answer** | Keep height, then dive after him | Slip while diving *at* her: speed closes the gap | Ignore the bell that flickers twice; wait where the cloud glows | Stay fast; reach the warm air before her |
| **The mistake** | A victory roll after every pass, hit or miss: 2 s open | Dips her wings to apologise after each shot: 1.5 s straight | Cannot resist answering your bell, which shows where he is | Always takes the best line, so you know where she will be |
| **At half hull** | No sun, no roll: two low dives, 5 s apart | No apology: two shots, 1.5 s apart | A second bell hangs in the cloud. Only the true one is steady | A second warning and volley, 3 s after the first |
| **Hull** | 140 | 100 | 110 | 180 |

**Character without words**
- *Barnaby* takes up the whole sky. Ribbons, wide turns, applause for himself. At a cloud he brakes and goes round.
- *Vesna* is exact. She lines up her wings before each shot and never fires at a kite that is falling.
- *Fergus* breaks off to catch a dropped letter.
- *Maud* moves once where others move three times. When you fall, she circles until someone fetches you.

**Fair at half hull:** second shots come at least 1.5 s apart, because a slip needs 1.2 s before the next.

**Cost:** medium. All four share one state list; each adds one habit and one special rule. **Goes first:** the half-hull changes, then Fergus's second bell. Build Barnaby first (nearest to the first rival), Fergus last (needs bell and cloud).

## 3. Ordinary raiders

- **Gannet:** the first rival, with 60 hull. Dives from behind.
- **Heron:** stays 200 m off, one bolt of 12 after 1.2 s. Teaches Vesna.
- **Wren:** small, 40 hull, three bolts of 5 from 90 m. Teaches quick turns.
- **Owl** is a Gannet that starts in cloud. Add it only if time allows.

At most **three in the air and one attacking**. The next pennant waits until 3 s after the last volley, and never rises during an opening you earned. Nobody attacks unless the pennant is in view or in the mirror *and* the whistle can be heard. The others circle high, in sight. *Goes first:* Wren.

## 4. Difficulty

Chosen by the player, changeable at any time, never altered in secret. After two losses the game offers "Gentle" once.

| | Gentle | Standard | Keen |
|---|---|---|---|
| Warning | 1.3 s | 0.9 s | 0.9 s |
| Volley | 5 bolts of 5 | 5 bolts of 8 | 6 bolts of 8, faster |
| Opening | 6 s, near shots fly true | 4 s | 3 s |

In simulation, a clumsy pilot who dodges won 27% of fights on Standard and 70% on Gentle, within three minutes.

## 5. Followers and Jory

They fly the path you flew, 15 m apart, always behind. They never pass you, block a shot, bump you or get shot at. When you turn back they part to both sides. If one drops off, it rings once and waits. One call every 20 s at most, for all together.

**Jory** copies your last move one second late and overdoes it. Outside his fall, nothing can hurt him. *Goes first:* the copying.

## 6. The first rival

The complete list with numbers is `kitewake-first-rival.json`.

`fly_by → gain → get_behind → dive → warn → volley → pass → leave → gain`

Plus `front` (he comes at you head-on if you keep turning towards him), `stalled`, `lost_you`, `avoid` and `fall`. Those last four and `fly_by` were not simulated.

**He cheats in one way, on purpose:** while climbing and getting behind you he has a stronger wind (4 m/s² extra). It never touches his aim, his warning or the opening.

## 7. Does dodging still pay?

**With the designer's numbers, no. With the first four fixes below, yes.**

My simulated pilots react late (0.5 s expert, 0.8 beginner, 1.1 clumsy), sometimes miss the warning (2, 15, 30%), steer behind the target, aim unsteadily and can stall. One attack from behind, 300 runs each:

| He loses, of 140 (you lose, of 100) | Clumsy | Beginner | Expert |
|---|---|---|---|
| Designer: fly straight on, then shoot | 45 (27) | 71 (27) | 99 (29) |
| Designer: slip | 53 (10) | 73 (10) | 92 (21) |
| Changed: fly straight on, then shoot | 29 (37) | 49 (38) | 70 (40) |
| **Changed: slip** | **46 (11)** | **84 (5)** | **173 (1)** |

Whole fights with the changes, 60 each, three minutes at most: nobody who flew straight on without slipping ever won. Beginners who slipped won 88%, typically in 87 s; experts 100%, in 28 s.

### What broke, and the smallest fix

1. **Quick players were punished.** A slip 0.3 to 0.6 s after the pennant was followed by his aim and failed half the time or more. *Fix:* a slip fixes his aim until the volley ends. Then 0.3 to 1.6 s works.
2. **Doing nothing opened him.** From 45 to 60 degrees off your tail his bolts miss by themselves. *Fix:* attack within 40 degrees.
3. **He could never attack.** With the same air as the player he never got into position: no attack in three minutes. *Fix:* the extra wind. Even so, attacks come every 30 s, not 15; the longest wait was 55.
4. **Turning at him for ever stopped the fight.** *Fix:* the head-on attack. Experts then win every time; beginners only 35%, though they never lose.
5. **"Slip, then spread wings" is bad advice.** You stall, and he loses 29 instead of 84. Teach the slip alone.

For comfort: he climbs away at 20 degrees, not 30. Stalls while chasing him fall from over 90% to under 30%.

### Limits

- The pilots are my guesses, not measured people. No wind, rock, cloud or sun. No screen: whether the mirror is noticed is **unknown**.
- Kites must start turning within about 0.2 s. At 0.35 s beginners won 42% of fights instead of 92% (24 fights each).
- **Height hardly matters in this fight.** Flying level and waiting was the best plan for everyone, and winding the crossbow more slowly did not change it. I have no tested fix. Watch for it in step 2.

To run it again: `node final.mjs` in `/tmp/claude-0/s/599889995537/scratchpad/npc-design`, about a minute. That folder is temporary.
