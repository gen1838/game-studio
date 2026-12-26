# Nightshift: how guards should behave

The player is a thief in a museum at night. Guards must feel sharp and fair.

## Being seen

- A guard fills a suspicion meter while they can see the player. At 1.0 the guard gives chase.
- More than 4 m away: the player always gets at least 1.2 seconds in view before a chase starts, whatever room they are in. A single guard must take no more than 2.0 seconds.
- Within 4 m: never faster than 0.8 seconds.
- Guards in one room should feel like a team. If one gives chase, the others join.

## Noises

- A guard who hears a noise walks to it, looks around for 2 seconds, then goes back. Players use this to move guards.
- A guard hears noises up to 14 m away along the walking route.
- A guard who sees enough to give chase drops whatever else they are doing.

## Alarm

- When an exhibit is taken, the shutters drop and every guard moves to hold an exit post. Guards start moving within 0.25 seconds.
- No guard ever stands frozen.
- The desk guard in the lobby never leaves the desk until an alarm.

## Cost

- All guards together get 2.0 ms of any single frame, at 60 frames a second on the slowest phone.
