# Kitewake: how it plays

By `designer`, revised 2026-12-25. **Decided by the owner:** the full story by 4 January, two more chapters before release (D31), no optional flights. All else is **proposed**. Only the owner has played. All numbers and ranges: `kitewake/rules/numbers.json`.

## 1. The core dynamic

**Height is your only money. You spend it on speed, and speed loads your crossbow and gives its bolts their force.**

There is no throttle. Diving gives speed; climbing wins the height back.

- **A second:** nose down for speed, or up for safety?
- **A flight:** climb where the air rises, choose when to spend, get home.
- **An evening:** five flights in an hour, one new sort of air or pilot. My guess at why you fly again: you can see what you wasted.

**The main skill is having height when you need it.** A beginner chases the rival everywhere, always slow. An expert climbs while nothing happens, then dives when it counts.

## 2. Mechanics

| You | Gamepad | Keyboard, mouse | Costs | Beaten by |
|---|---|---|---|---|
| **Steer** | Left stick | Mouse | Hard turns eat speed | Being slow |
| **Spread wings:** brake, land | Left trigger | Space | Speed | Being caught slow |
| **Slip:** jump 20 m any way | A + stick | Shift + WASD | 5 m/s, more upwards; 1.2 s wait | Bad timing |
| **Shoot** | Right trigger | Left button | Wound shots, 12 at most | A slip |
| **Ring bell** | Y | Q | Enemies hear it | Distance |
| **Throw line** | X | E | Flying close and slow | Missing |

### Flight

Level speed 34 m/s. **Holding "up" always climbs:** steeply when fast, easing to the best steady climb at 20 m/s. Only a slip when slow stalls you, briefly. Best turn 80 degrees a second at 30 m/s. Warm air lifts 8 m/s; the sheltered side of an island sinks 6.

- **Dive:** 100 m at 45 degrees takes 34 to 52 m/s in 3.2 s.
- **Turn:** radius 21 m at 30 m/s, 65 m at 52.
- **Climb:** the best steady climb is 2.9 m/s, so warm air is about three times faster.

### Fighting

1. **Climb** while he gets into position, about 30 s.
2. **He warns:** red pennant and whistle, 0.9 s before five bolts, from behind.
3. **Slip, then dive.** Slipping 0.3 to 1.6 s after the pennant works. It also fixes his aim.
4. **His pennant drops** if at most one bolt hit. He is **open**: 2.5 times damage.
5. **He passes and climbs away. Follow with the speed of your dive.** He stays open 4 s after passing.

If you keep turning towards him, he comes at you head-on. Do not spread your wings after a slip: you would be an easy target.

**New rule: force.** Damage is multiplied by your speed divided by 34, from 0.7 to 1.5. A fast bolt looks longer and sounds deeper. *Cost:* one line of code.

**Why.** The npc role simulated late, clumsy pilots and found that waiting beat chasing. I tested the plan above in the same simulation. It wins with or without force; force and 150 hull make the gap clear for experts, who could otherwise win one opening by waiting.

| 150 fights, 4 minutes at most | Wait, slip | Climb, slip, dive | Chase always |
|---|---|---|---|
| Clumsy | 45% won | **85%, 83 s** | 3% |
| Beginner | 95%, 130 s | **99%, 44 s** | 36% |
| Expert | 100%, 73 s | **100%, 23 s** | 100%, 68 s |

Dodging pays: per attack a beginner takes 41 of his 150 hull without slipping, 71 with a slip, 115 with slip and dive, and loses 38, 5 and 5 of 100.

**Not solved**

- **Chasing is what newcomers will do,** and it is the worst plan. They rarely lose, but fights drag. Flight 3 must teach "climb, whistle, slip and dive, follow".
- **The purse rarely runs empty.** In a short fight, starting at 80 m or 150 makes no difference. In fights nearly three times longer, clumsy pilots who dive but never climb do run out.
- **Warm air did not help** in my crude test.
- Waiting pays a clumsy pilot less than before (45%, was 64%). "Gentle" is there for them.

**Seeing behind you:** a round brass **mirror** at the top of the screen shows his pennant. It stays during an attack, but quiet: the red stroke alone calls for the slip. *Cost:* drawing some sky twice.

**Losing:** someone fetches you, and the fight restarts within 3 s.

**The grapple becomes "the line".** It never touches a flying rival: pulling would replace flying. It fetches crates, post and fallen pilots.

### What the story asks for

- **Wake.** Beside a wingtip, up to 40 m behind, you fly 38 instead of 34.
- **Bell.** Heard to 400 m. The answer is as slow as real sound, so waiting tells distance. *Visible equal, always on:* the cloud glows where the answer comes from, tighter when nearer. A false bell flickers twice.
- **Rising cloud.** 40 m higher before flights 8, 15 and 24, never during a flight. Flying room shrinks from 300 m to 180.
- **Followers.** Up to twelve, flying the path you flew. Fly straight and level and they drop off in 11 s; climb gently or weave and they stay.

### Settled for particular flights

| Question | Answer |
|---|---|
| **Lost in cloud** (5, 7, 10, 11, 23–27) | White cloud reaches higher than any kite can: above 450 m the air sinks faster than you climb. The only way out is sideways. You lose **direction, never up**: white above, grey below. No camera shake, no secret turning, a soft edge, at most two flashes a second. Lost for 40 s, and the bell you need rings by itself |
| **Vesna, flight 4** | She attacks like the first rival, close and from behind, with 100 hull. Her long shots appear in 16, for you, and in 18, against you |
| **Watchers** (13, 17) | One rule: do not stay 2 s in their sight. In 13 it is a lamp shining forward, 20 degrees either side, in 17 a mirror looking back, 15, that glints before each look. Cloud and rock hide you. Caught: back to the last hiding place |
| **Raiders who ignore you** (20) | They steal Ilka's scrap: drop back beside her, whistle, and have it 10 s later. **A pilot busy with someone else is open to you.** One hit, and he flies home. She falls at the third theft in a wave. See `flight-20.md` |
| **The shrinking sky** (26) | Maud strikes whoever is slow or beneath her. Climbing back past you, she is open. High cloud comes down each time Maud loses a third of her hull; the cloud sea stays. Room: 180, 140, 100 m. When she falls it closes. Her small bell answers yours 200 m away. Lead her 600 m to Doorstep's bell. **Hurry and she falls behind** (torn wing, and in the white she has only your wake and your bell): more than 40 m back for 3 s, and she rings once and circles. She never comes back by herself unless you pass within 30 m: ring, and once she has answered she comes from 60 m, 30 m more for each further answer, 150 at most. No fall, no restart, no limit on how often. Decided 30 December, not flown yet |
| **The slow crossing** (27) | Ring, and twelve lamps on the mirror's rim light up, one place for each family. No bell goes silent, because that would look like a fault. The ringer you reach says how many are missing and keeps ringing; the next starts at eight. After 60 s the missing find him |

## 3. Structure and length

**Twenty-eight flights, about 3.0 hours; 3.7 with second turns and the post, 5 with two later chapters.** Estimates: `project/kitewake/length.md`. Flights: `project/levels/kitewake.md`.

| Flights | Places | New | Minutes |
|---|---|---|---|
| 1–7 | Doorstep, Shrug, Ladle | Warm air, slip, bell, sun, wake | 55 |
| 8–14 | Halfloaf, Sunday | Line, false bells, watchers, two rivals | 41 |
| 15–22 | Mind the Goat, Ladle | Sinking air, long shots, sharing a load | 51 |
| 23–28 | Doorstep to Long Breath | Searching, leading, the shrinking sky | 35 |
| **Total** | | | **about 180** |

The 13 flights built first give about 1.5 hours.

**Other games,** from search summaries only, as I could open no web page: [The Falconeer](https://www.gog.com/en/game/the_falconeer) takes 9.5 hours, and [reviewers](https://www.gamesradar.com/uk/the-falconeer-review/) disliked its repeated missions. Steam refunds games played [under two hours](https://store.steampowered.com/steam_refunds).

## 4. What the player gains

- **Knowledge.** Each region teaches one sort of air and one rival's habits. It never expires.
- **Two tools:** bell, then line.
- **No kite parts in the first release.** No flight needs them.

## 5. Prototype

**First flight (step 1).** One kite, three islands 500 m apart, one warm column, one cloud bank, plain shapes. Each island has a pole to round.

| Minute | What happens |
|---|---|
| 0–2 | Start in the air. Dive, climb, slow down. Round the first pole |
| 2–4 | The next island is 160 m higher; a perfect climb gains 138 on the way. Drifting seeds show warm air: circle 20 s |
| 4–6 | Cloud: through it blind, or round? Sinking air, then land on a 60 m deck below 22 m/s |
| 6–10 | No instructions. We watch what you choose |

**First fight (step 2).** Same sky, one rival, plus slip, crossbow and mirror.

| Time | What happens |
|---|---|
| 0:00 | He flies past, higher |
| 0:15 | Pennant, whistle, a volley wide on purpose |
| 0:45 | A real attack. Slip and dive; his pennant drops; follow |
| Then | Again every 30 s. Climb between attacks |
| By 3:00 | Someone falls. Again within 3 s, three or four fights in ten minutes |

**Questions.** After step 1: *Do you want to go on flying? What annoyed you? Did it stutter?* After step 2: *Why were you hit last time? What did you do between his attacks? Another fight?*

| If we see | We do |
|---|---|
| Owner stops early, or never chooses warm air after minute 6 | Change speeds and lift, twice at most |
| Still no wish to fly | **Drop or rethink the game** |
| Attack unnoticed before the hit | Fix mirror and whistle before numbers |
| Player still chases everywhere in the third fight | Teach climbing first, then a slower climb-out |
| Nobody feels the difference in force | Cut the rule |

One owner is one opinion. Step 2 also needs one person who has not read this.

## 6. Cuts

The order is in `ten-days.md` and `project/levels/kitewake.md`. **Never cut:** slip, warning, warm air, bell.

## Open decisions for the owner

1. **May the grapple stop being a weapon?** I recommend yes.
2. **What does losing cost?** I recommend only the time since the fight began.
