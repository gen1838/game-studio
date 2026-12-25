# Kitewake: how it plays

By `designer`, 2026-12-25. Everything is **proposed** unless marked. Nobody has played it. All numbers and ranges: `numbers.json`.

## 1. The core dynamic

**Height is your only money. You spend it on speed, speed winds your crossbow, and a careless attack leaves you low, slow and out of bolts.**

There is no throttle. The wind rushing past winds the crossbow's spring. A dive gives speed and shots together; then you must win the height back.

- **A second:** nose down for speed and shots, or up for safety?
- **A flight:** read the air, climb where it rises, choose when to spend, get home.
- **An evening:** five flights in an hour, one new sort of air or pilot.

**Why fly again?** My guess: you can see what you wasted, and fix it next time.

**The main skill is planning where a dive ends.** A beginner dives, turns hard and ends slow beneath the rival. An expert ends the same dive in rising air.

## 2. Mechanics

| You | Gamepad | Keyboard, mouse | Costs | Beaten by |
|---|---|---|---|---|
| **Steer** | Left stick | Mouse | Hard turns eat speed | Stalling |
| **Spread wings:** brake, land | Left trigger | Space | Speed | Being caught slow |
| **Slip:** jump 20 m any way | A + stick | Shift + WASD | 5 m/s, 1.2 s wait | Bad timing |
| **Shoot** | Right trigger | Left button | Wound shots, 12 at most | A slip |
| **Ring bell** | Y | Q | Enemies hear it | Distance |
| **Throw line** | X | E | Flying close, straight | Missing |

### Flight

Level speed 34 m/s. Stall below 14, recover at 20. Best turn 80 degrees a second at 30 m/s. Warm air lifts 8 m/s; the sheltered side of an island sinks 6.

- **Dive:** 100 m at 45 degrees takes 34 to 52 m/s in 3.2 s and winds 5 to 6 shots.
- **Turn:** radius 21 m at 30 m/s, 65 m at 52. Turning back at 52 costs speed worth 75 m of height: the price of a careless attack.
- **Climb:** 45 degrees stalls after 57 m. The best steady climb is 2.9 m/s, so warm air is about three times faster.

### Fighting: why dodging pays

In my simulation, dodging was safe but earned almost nothing: the rival was still *behind* when his weak moment ended. So:

1. **He warns:** red pennant and whistle, 0.9 s before five bolts, from behind, 105 to 120 m away.
2. **You slip.** The first bolt lands about 1.6 s after the pennant. A slip works from 0.2 to 1.4 s after it.
3. **His pennant drops** if at most one bolt hit. He is **open**: 2.5 times damage. Your slip also winds 6 shots.
4. **He passes and climbs away in front,** open until 4 s *after passing*. Spread your wings and he passes sooner.

If his volley hits, he is not open.

| One simulated attack | You lose (of 100) | He loses (of 140) |
|---|---|---|
| Beginner, best without slip | 32 | 17–27 |
| Beginner, slip then spread | 0 | 42–65 |
| Expert, best without slip | 24–32 | 42 |
| Expert, slip then spread | 0 | 134–165 |

A beginner who dodges wins in three or four attacks, about a minute. One who never dodges falls in the fourth or fifth. Real people will steer worse.

**Seeing behind you:** a round brass **mirror** at the top of the screen shows his pennant. *Cost:* drawing some sky twice. If it fails, he must attack from in front, with new numbers.

**Waiting must not be the best plan.** Rivals who stall, or are surprised from sun or cloud, are open too.

**Losing:** you sink into cloud, someone fetches you, and the fight restarts within 3 s.

**The grapple becomes "the line".** It never touches a flying rival: pulling would replace flying. It fetches fallen pilots and post, and may later swing you round a mast without losing speed.

### What the story asks for

| Request | Answer |
|---|---|
| **Wake** | **Adopt.** Beside a wingtip, up to 40 m behind: 2 m/s of lift, so you fly 38 instead of 34. Directly behind: your aim shakes, except when he is open. *Cost:* small. **Not in the first flight,** which has one kite, nor the first fight, where it would blur the dodge test. First in phase 3 |
| **Bell** | **Adopt.** Heard to 400 m. The answer takes as long as real sound (2.4 s from 400 m, 0.6 from 100), so waiting tells distance. *Visible equal, always on:* the cloud glows where the answer comes from, tighter when nearer; behind you, in the mirror. A false bell flickers twice; Maud's lights all the cloud. No arrows. *Cost:* small. Untested |
| **Rising cloud** | **Change.** It climbs 40 m after each of three chapters, never during a flight. Flying room shrinks from 300 m to 180, so winter takes your money. Jobs on drowned islands move. *Cost:* small, plus checking every place at each level |
| **Followers** | **Change.** Up to twelve, but they fly the path you flew, so they cannot hit rock. They manage 26 m/s alone, 32 in your wake. Fly straight and level and they drop off in 11 s; climb 2 degrees or weave and they stay. A lost one waits and rings, and nobody dies. *Cost:* medium. Test three in plain shapes early in phase 3; if slow or dull, use six |

I agree the last flight needs no enemy, if that test holds. **One rule to add:** pilots can fly inside the cloud sea to 60 m deep; below that they are lost.

## 3. Structure and length

**Recommended: about 5 hours for the main story, 9 for everything.** Drop the 12 hours: at 12 minutes each, that is 60 main flights, and we do not have 60 different ideas.

| Region | New | Story + lesson flights | Main minutes | Optional flights |
|---|---|---|---|---|
| Nearly, Shrug | Warm air, sun, bell | 5 + 2 | 84 | 6 |
| Sunday | Cloud fights, false bells, line | 5 + 2 | 84 | 6 |
| Mind the Goat | Sinking air, long shots | 4 + 1 | 60 | 6 |
| Long Breath | Followers, high cloud | 4 + 1 | 60 | 6 |
| **Total** | | **18 + 6** | **288 (4.8 h)** | **24 (240 minutes)** |

Main flight: 7 minutes flying, 2 trying again, 3 in harbour. Optional: 10 minutes. Guesses until phase 3. The 18 match the story.

**Fallback: 2.6 hours, 3.9 with everything.** Regions one and four: 13 main flights (156 minutes), 8 optional (80). Fergus's and Vesna's chapters go, as the story allows.

**Other games.** I could open no web page. These come from search summaries; check them first.

- [The Falconeer](https://www.gog.com/en/game/the_falconeer), [one developer](https://wccftech.com/review/the-falconeer-stuck-holding-pattern/): 9.5 hours. [Reviewers](https://www.gamesradar.com/uk/the-falconeer-review/) disliked repeated missions.
- [Project Wingman](https://www.gog.com/en/game/project_wingman), three people: 11 hours, though [one review](https://games.mxdwn.com/?p=76348) says five at most.
- [Ace Combat 7](https://www.grouvee.com/games/114622-ace-combat-7-skies-unknown/): 11.5 hours, [20 missions](https://twinfinite.net/guides/ace-combat-7-campaign-how-many-missions-long/).
- In [412 Steam games](https://link.springer.com/chapter/10.1007/978-3-319-66715-7_65), typically about 10% of players finished.
- Steam refunds games played [under two hours](https://store.steampowered.com/steam_refunds). Our fallback is longer.
- **Against me:** a [marketing writer](https://howtomarketagame.com/2023/05/30/respect-players-time-by-making-longer-games/) says Steam players want 16 to 50 hours. A shorter game may sell less. **Unknown.**

## 4. What the player gains

- **Knowledge.** Each region teaches one sort of air and one rival's habits. It never expires.
- **Kite parts trade.** A wide wing climbs better and turns worse. No part changes a number by over 10%.
- **The first kite can finish the game.** Simulated pilots must prove it.

## 5. Prototype

**First flight (step 1).** One kite, three islands 500 m apart, one warm column, one cloud bank, plain shapes. Each island has a pole to round.

| Minute | What happens |
|---|---|
| 0–2 | Start in the air. Dive, climb, stall. Round the first pole |
| 2–4 | The next island is 120 m higher; climbing straight fails at 57. Drifting seeds show warm air: circle 15 s |
| 4–6 | Cloud: through it blind, or round? Sinking air, then land on a 60 m deck below 22 m/s |
| 6–10 | No instructions. We watch what you choose |

**First fight (step 2).** Same sky, one rival, plus slip, crossbow and mirror.

| Time | What happens |
|---|---|
| 0:00 | He flies past, higher |
| 0:15 | Pennant, whistle, a volley wide on purpose. He passes and climbs away |
| 0:30 | A real attack. Slip; his pennant drops; he passes; four seconds to hit him |
| 0:45 on | Again every 15 s. Find height between attacks |
| By 2:00 | Someone falls. Again within 3 s, about five fights in ten minutes |

**Questions.** After step 1: *Do you want to go on flying? What annoyed you? Did it stutter?* After step 2: *Why were you hit last time? What did dodging get you? Another fight?*

| If we see | We do |
|---|---|
| Owner stops early, or never chooses warm air after minute 6 | Change speeds and lift, twice at most |
| Still no wish to fly | **Drop or rethink the game** |
| Attack unnoticed before the hit | Fix mirror and whistle before numbers |
| A dodge earns under 1.5 times an undodged attack | Longer opening |
| Player only waits for attacks | Wind faster, or a bolder rival |

One owner is one opinion. Step 2 also needs one person who has not read this.

## 6. Cut list

First to go: mast swings; rematches; sun; half the optional jobs; wake shaking; twelve followers become six; Fergus's region; Vesna's region. **Never cut:** warm air, spring, slip, warning.

## Open decisions for the owner

1. **How long?** I recommend 5 hours, 9 with everything. Decide on the fallback after phase 3.
2. **May the grapple stop being a weapon?** I recommend yes.
3. **Open world, or flights from a harbour?** I recommend flights, free to roam within a region.
4. **What does losing cost?** I recommend only the time since the fight began.
