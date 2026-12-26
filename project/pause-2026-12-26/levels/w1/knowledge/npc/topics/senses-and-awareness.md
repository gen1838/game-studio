# Senses and awareness

Read this for stealth, guards, patrols, alarms, or when players say "it saw me through a wall" or "it is blind". Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. What senses are for

Not realism. The Blacklist team worked towards four goals: fair, consistent, clear feedback, and always plausible. When the honest simulation and the player's belief disagreed, belief won [19]. For each sense write one sentence the player could say: "If I am behind something and quiet, they do not notice."

## 2. Sight

**Shape.** A plain cone is wrong twice: it misses a player standing beside the guard, and sees too much far away. Shipped shapes are wide near the character and narrow with distance [19] [24].

**The ray test.** Two teams went opposite ways:

- Blacklist tests eight bones; how many must be visible depends on the player's stance [19].
- The Last of Us first tested many joints. Players could not predict when they were hidden, so it became **one point**: the chest in stealth, the top of the head in combat [24].

Start with one point. In a 2D game, test the centre of the body and add a second point only when a test shows a wrong case.

**The timer.** Seeing is not noticing. Add time while visible, take it away while hidden, react at a limit. The Last of Us used about 1 to 2 s for a typical enemy, shorter in combat [24]. Scale it by distance. Show it: Blacklist drew it on screen [19]. A timer the player cannot see feels random.

## 3. Sound

Measure along the **path**, not in a straight line. Blacklist adds up distance through rooms and doorways [19]; Mark of the Ninja uses its path finder [25]. A guard on the other side of a wall then stops hearing things he could not reach.

Limit alarms. A solo developer had to weaken hearing and calls for help, because one shot would wake the whole map [32]. State the furthest an alarm may travel, and test it.

Blacklist also halves hearing for some events when the listener is off screen and far away, since players cannot connect that alarm with anything they did [19].

## 4. One list of interesting things

Mark of the Ninja puts sights and sounds in the same data driven form, an **interest source**: sense, kind, position, radius, priority, lifetime. About 60 were enough for the game [25]. Rules worth copying:

1. **The source looks for listeners**, not the other way round. It sees everyone in range at once, so it can hand out roles: one leader who speaks, one or more who go and look, the rest bystanders. This stops the whole room walking to one coin.
2. **An agent holds one interest**, with no queue. A higher priority replaces it. On equal priority the **newest** wins.
3. **Keep few priority levels.** The team first ranked bodies far above noises. Then guards staring at a body ignored footsteps running up behind them. Bodies and noises now share a level.
4. **Each agent notices a source once.** Remove the source once investigated.
5. **Merge repeats.** A new footstep close to the last one updates that interest instead of starting a new reaction.

## 5. After losing sight

- Store the last known place and share it in the group [24]. Aim and search there, never at the real position.
- Send somebody. In an early version of The Last of Us, enemies held their ground and a fight cycle took nearly two minutes. Making one advance when the player had moved over 5 m from the believed place cut that to about 30 s [24].
- Search by marking where the player **could** be: spread the mark through neighbouring cells over time and clear cells that are seen [24]. This looks clever and never cheats.
- React with surprise when the player turns up somewhere else, and with confusion when a search begins [29].
- Agents with no line of sight watch a door or window [19].
- If the player cannot be reached, do not stand and take it. Blacklist's enemies throw a grenade or fall back out of sight, and say so [19].
- If the same trick works a third time, change the response [29].

## 6. Test list

Seeded, without drawing:

- Player behind a full wall for 60 s: awareness stays at zero.
- Player crosses the view faster than the timer: a look, no attack.
- One noise with six guards in range: at most the planned number investigate.
- Loud noise behind a wall with a long way round: heard only within path distance.
- Body found while footsteps approach: the newest one wins.
- Player moves after sight is lost: aim stays on the last known place.
- Log for each detection: sense, source, distance, time from first sight to reaction.

Then watch people play. About half of the final decisions for The Last of Us's enemies came from play test videos [24].
