# Snow, rain and scraps of cloud

By `effects`, 2026-12-26. Picture `weather.png`: scraps in cloud, rain under grey sky, rain at night (1 to 3); snow by day, under grey sky, at night (4 to 6).

**Files** in `kitewake/look/effects/`: `weather.gd`, `weather.gdshader`.

## What each one says

What | Tells the player | How many | Moves
---|---|---|---
Scraps | You are in cloud, and you still move | 70 | with the wind, 6 m/s east
Snow | Weather | 1500 | 4 m/s down, sways, slowly tumbles
Rain | Weather | 500 | 30 m/s down

- All stand in the real air, so they also show how fast you fly.
- Scraps come between 0.35 and 0.9 cloud at the camera. Never nearer than 14 m, so never in front of Tam. Two tones of the cloud's own colour, 0.65 covering: a rock behind them stays a dark shape.
- Snow is a soft tuft with five lobes, white with a blue shade below. The first version looked like pebbles.
- Rain is a thin stroke in two tones.
- Less motion: less than half as many; snow and rain fall slower, snow does not sway or tumble, rain is shorter.
- One draw each. No light of its own, no shadow.

## How to call it

- Scraps: nobody calls them.
- Snow and rain: `WeatherLook.snow()` and `WeatherLook.rain()` give a node to add; environment does that in `sky/light.gd`, `set_falling`. **Until then the old ones fall.** No flight in `flights/*.json` asks for snow or rain today.

## Checks

Check | Result
---|---
Scraps only in cloud; less motion reaches what falls and what comes later | PASS
New ways of drawing in flights 1 to 3 | PASS
Rival at 70 and 140 m in snow and rain, by day, grey, at night | PASS by eye: as clear as without
Rock in cloud at 45, 32 and 20 m, 2 places each in flights 7 and 4 | PASS by eye, 4 of 4: as clear as without scraps. The first film flew away from the rock in 2 places
Rival in cloud at 35 and 60 m | not to be seen, with or without scraps
Snow over time, 0.2 s apart | PASS by eye, second version
Less motion, also the new snowflake by day, grey, at night | PASS by eye
Flight 2 in snow, flight 3 with its fight in rain, set by hand | PASS: both flown to the end and won; pennant, strokes, "Open" and seeds stay clear, by eye
Frame time on a player's computer | NOT_RUN

At night an unmarked rival is hard to see even without weather: `night-rivals.md`.
