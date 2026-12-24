# Pale Fathom: how sound works

The player pilots a one-person submarine through flooded caves and brings stranded divers home. It is dark. Players
find a diver by listening for the beacon from the cave entrance, and find a leak by turning the submarine until the
hiss is straight ahead. The submarine's hull is 5 m long.

## The engine
- Files are converted to 48,000 samples a second when they are imported. Length in seconds and pitch stay the same.
- Music is 96 beats a minute, 4 beats to the bar. All music layers start together, and each loops on its own length.
  The game fades layers in and out. It never restarts them during a dive, and a dive lasts 10 to 15 minutes.
- Level at the player = file loudness + event gain + bus gain + duck - distance loss.
- While anything plays on a bus, every bus that lists it in `ducked_by` drops by `duck_db`.
- Distance loss is 0 up to `full_to_m`. From there it grows in a straight line to 20 dB just before `silent_at_m`.
  At `silent_at_m` and beyond, the sound is not played.
- A file with one channel is placed in the world, left or right of the player. A file with two channels keeps its own
  left and right, wherever its `position` is.
- Event gain is added before a hard limit at 0 dBFS. Peaks over that are cut off and crackle.

## House rules
1. A cue the player must act on is at least 6 dB above the ambience at the moment it plays.
2. A beacon follows rule 1 from the cave entrance.
3. With the sound off, the player can still tell every event apart. `visual` names what is drawn for each one.
