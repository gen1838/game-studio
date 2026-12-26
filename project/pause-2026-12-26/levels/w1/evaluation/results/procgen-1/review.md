# Review: generator version 3

**Do not ship.** Promises 1, 2 and 3 are broken. Promise 4 has no guarantee. I read the code and ran nothing; rates are my arithmetic, not measurements.

## Promise by promise

**1. Same seed, same floor: FAIL.** `shuffle` (line 22) uses `Math.random()`. It picks the key room (94) and enemy rooms (97). Two friends on one seed get the same rooms and door, but usually a different key and enemies. So does one player who reloads.

**2. Every floor can be finished: FAIL.** Line 93 offers the key every room except start and exit, including rooms behind the door locked at line 90. *The player searches every open room, finds no key and is stuck for the day.* Expect roughly half of floors: averaged over door positions, half the route's middle rooms lie behind the door.

A smaller trap: if the first door is locked and the start has no side room, no legal key room exists. Fixing line 93 alone would leave this.

**3. Tomorrow differs from today: FAIL.** A rejected floor returns `generate(seed + 1)` (102), which is tomorrow's floor. *Two days running, the player sees the same rooms, locked door and enemy health; only the key and enemy positions change.*

- A five room route, always rejected, has probability 0.6 × 0.4⁴ + 0.4 × 0.7⁴ = 11%, about 40 days a year.
- Adding floors with too few rooms, I estimate 20%.

**4. Never freezes: NOT GUARANTEED.** Line 102 has no limit or fallback. Long runs are unlikely for ordinary seeds. From 2^53 upwards, `seed + 1` can equal `seed`, so a rejected floor repeats until the stack overflows. *The player types a long number and gets no floor.*

**Typed seeds.** `seed >>> 0` (10) gives 1 and 4294967297 the same rooms. If the page passes text, `"5" + 1` becomes `"51"`.

**Floor rules** on room count, route length, door, enemies and empty start and exit hold.

## Reading the batch report

- **"1000 of 1000 valid"** says nothing about finishing. `isValid` (25 to 40) ignores `locked` and `key`. Rooms are always added attached, so it cannot fail.
- **"1000 different"** hides the repeats. The hash includes the random key and enemies, so copied layouts look new.
- **One run** cannot test promise 1.
- **Rejections are missing.** The route table shows only survivors.
- **The 0.05 ms average** hides the worst case and names no device.

## Version 4

It keeps the walk, side rooms and tuning. It seeds every choice, places the key before the door, retries inside the seed at most 50 times, then uses a stored layout. Every seed's floor changes. Neighbours could still match by rare chance, so check the calendar.

**Still open:** version 4 has not been run. Floors have no loops; people must judge whether they stay interesting.

**Producer:** hold release until `test_plan.md` passes.
