# Encounters and pacing

Read this when placing enemies or hazards, or when a level feels flat, tiring or chaotic.

## Start from the question, not the enemy

Mike Stout treats every enemy or hazard as a question that the player answers with their tools [21]. Two simple ones cover most action games: "can you avoid this?" and "can you hit me?" [29].

- Write each question in a sentence. If you cannot, the player cannot read it either.
- **Terrain changes the best answer.** The same weak shooter is one problem on flat ground, another behind cover, on a ledge or beside a twin [21]. Try each enemy in all four before asking for a new enemy.
- **Give a delay and a signal before every attack** [29].
- **Get difficulty from overlap.** Two clear questions at once are hard. One unclear question is only confusing [29].
- Build up: one alone, then two together, then two in awkward terrain [21]. In a good mixed setup the player must ask who to deal with first, and with what.

## How many kinds of enemy at once

Starting points from The Level Design Book [14]:

| Kinds | Feels like | Use for |
|---|---|---|
| 1 | Lesson or rest | First meeting |
| 2 | Normal fight | Most of the level |
| 3 | Complex | A peak |
| 4 | Brawl | Rare; split into two against two |
| 5 or more | Chaos | Avoid |

Count kinds and bodies separately. Three of one kind can be easier to read than one each of three.

## Getting the player out of the doorway

Three ways to do it [14]:

1. **They ambush.** Enemies are visible and unaware, so the player chooses the start.
2. **They are ambushed** after crossing a line well inside. Keep it easy: dying twice to a surprise feels unfair.
3. **They look, then drop in.** A view of the arena, then a one way entrance. If players ignore the view, put something useful there.

Decide how the player knows the fight is over. Silence is not enough: open a door, change the light or the music.

## Pacing is three dials

Activity, intensity and duration [25]. A level that only gets harder moves one of them.

1. Tag each beat with its activity: combat, puzzle, exploration, scripted scene or view.
2. Give it an intensity from 0 to 5 and an expected time.
3. Read the columns. The same activity three times running, or high intensity for more than about ten minutes, tires people [14]. In a one minute browser level, scale that down and check it by watching.
4. Look at the levels before and after. An inn in Half-Life 2: Episode Two exists because players were tired of driving [25].

| Tired of | Try |
|---|---|
| Fighting | New enemy, new mix, or a short beat of something else |
| Exploring | A small fight, or a new way to move |
| Puzzles | A rest, or a time limit. Use fights sparingly |

Source: [25]. Also:

- Begin quietly. Do not put the hardest fight last: finish on mastery, not exhaustion [14].
- Leave space between the test and the twist. A twist straight after the test feels like a trick [14].
- Prototype many small beats, keep the best, then put them in order [14].

## Small, single-screen action levels

- **Safe zone at the start.** The player must be able to stand and read the screen before anything can reach them [26]. Draw every line of fire and patrol, and look at what is left.
- **Hint first.** Show a hazard where it is harmless, or let it catch something else [26].
- **Layer before you add.** Combine two known hazards before inventing a third, and check the result, since mixes can turn unfair by accident [26].
- **Use a rhythm.** Taha Rasouli, with few inputs and no scrolling, built levels on "one, two, three, action": three similar inputs, then a different one. Holding the last beat back builds anticipation. Used everywhere, it goes stale [30].

## Randomness in a level

From one small Payday 2 level [27]:

- Randomise what changes the **route or decision** (where the goal is, which exit), not decoration.
- Build one tested piece and move it, instead of hand making each variant.
- Look for the worst roll. Long patrols sometimes stacked eight guards in one place; shorter loops cut that to about four with the same cover.
- Not every combination can be tested. Script a check of the rules that must always hold (see `metrics-and-reachability.md`) and run it over many seeds.

Numbers in brackets refer to `../references.md`.
