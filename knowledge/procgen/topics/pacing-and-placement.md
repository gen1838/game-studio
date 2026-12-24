# Pacing and placement in generated levels

Read this when the layout works but the level feels flat, unfair or random. Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. Put markers in rooms, not things

Place **spawners** in authored rooms and let rules decide what they become [24]:

- certain: always there, such as the start
- chance: Eldritch's traps appear one time in two or three, so one room looks different each time
- choice: a weighted table of enemies or loot
- **group**: collect all enemy markers of the level, remove those near the start, then use only as many as the level should have

The group step matters most. Without it, the number of enemies depends on which rooms were drawn.

## 2. Let the shape of the room decide

Eldritch first spread everything evenly. Players learned to skip dead ends. Then [24]:

| Room shape | Put there | Reason |
|---|---|---|
| Dead end | Loot, sometimes trapped | A reason to go in |
| Two exits | Traps | Makes walking through interesting |
| Three exits or more, open space | Enemies | Room to fight or go round |

## 3. How many enemies

**From the length of fighting ground.** Dead Cells adds up the tiles of its combat rooms and divides. Its example: 250 tiles at one enemy per 5 gives 50. Dangerous ones use up 10 tiles instead, some may appear once per room, some never share a platform [17]. One number per area then sets density, whatever the layout.

**From progress.** When a mission needs an exact number, Warframe uses a curve: how far along the route, against what share has appeared. A steep part is a crowd, a flat part a rest. Two peaks, not a straight line, and the second is moved to the room where the battle should be [26].

Measure progress as walking distance to the goal, counted outwards from it [26].

## 4. A simple director

For levels played in real time, after Warframe [26]:

```
intensity rises    with damage taken (share of health) and with kills, near ones most
intensity holds    while an enemy targets the player
intensity decays   otherwise
at the top         hold a moment, then no new enemies until it is back to zero
```

- Spawn ahead of the player, near, out of sight, and not in a room just left. Enemies behind are never met.
- Remember for a few seconds what was seen, so that nothing appears when the player turns round.
- Limits by room type: low in corridors, high in arenas, highest at the goal. The layout then gives the rhythm.
- Limit special enemies at one time. Weights alone will some day put four in one room.

The director makes the run depend on how the player plays. Give it its own random stream and record its decisions, or seeds stop repeating. A turn-based or daily game should use the fixed curve instead.

## 5. Fair by placement

Rules from Deep Rock Galactic: Survivor, easy to copy [30]:

- enemies never appear at the entry point, on goals, or at the edge of a drop
- goals and supplies keep a minimum distance from edges and from each other
- more items than the goal needs, so nobody hunts for the last one
- small islands removed, tiny holes filled, so that shapes read clearly
- each mission changes the ground: a clear path for an escort, an open middle for a nest

Write these as repair steps after the rough layout, each with a test.

## 6. Chance that feels fair

True chance has long runs, and players take them for a fault or a cheat. With 10% critical hits, three in a row are very likely over a 30 hour game [29].

- **Few outcomes that must all come:** use a deck. See `assembling-rooms.md`.
- **Yes or no chances:** when the next result would make a run of four, turn it round three times in four. A fourth in a row drops from 1 in 8 to 1 in 128, as the authors compute it [29].
- **Numbers in a range:** draw again if it repeats the last one or the one before that [29].
- Keep a separate history for each decision; a shared one lets the runs back in [29].
- Do not filter what players work out as odds, or trade. Say what the rule is.

Filters use the seeded stream, and their history belongs in the save.

## 7. Checks

- Over 1,000 seeds: enemies per level, longest walk without an event, longest fight without a rest. Plot them and look at the extremes.
- No enemy within the set distance of the start. No spawn in view, or in a place that cannot reach the player.
- Dead ends without a reward: counted, near zero.
- With a scripted player who never fights and one who always does, intensity reaches both the top and zero.
- Longest run of the same result for each filtered chance.

Whether the rhythm is good is for people to say. Ask where they rested and where they were bored.
