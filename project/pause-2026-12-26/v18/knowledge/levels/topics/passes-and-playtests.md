# Passes, blockout and playtests

Read this when planning the order of work on a level, or before and after watching people play.

## Passes: what to leave out

Bethesda took every level through one pass before starting the next, on projects with more than 150 levels [15]. Knowing what **not** to do yet is the useful half.

| Pass | Finish | Do not touch yet |
|---|---|---|
| 0 Plan | One page: the pitch, one unique thing, list of assets needed | Detailed maps, building in the editor |
| 1 Layout | Whole route, connections, rhythm | Encounters, lighting, clutter, optimisation |
| 2 Gameplay | Enemies, loot, placeholder beats, rough performance limits | Deep scripting. Do not rebuild the layout just to make it different |
| 3 Complete | Nothing missing, nothing temporary, side paths included. Embarrassing but shippable | Polish |
| Then | Art passes, then polish with the time that is left | |

Why it works: the best ideas come late, when the whole game can be seen, so the plan must leave time for them [15]. For a studio of agents it also means each pass is a build that can be checked.

**Side areas are your spare budget.** Keep the main route separable, so that a branch can be cut without breaking it [14].

## Blockout

- Test by **walking in the game**, with real gravity and collision, never by flying round the editor [14].
- Expect waste. Neon White shipped over 100 levels and threw away about as many; one had more than 50 changes [14].
- If a walk feels long, it is too long. A competitive shooter in the book aimed for 8 to 12 seconds from start to objective [14].
- Blocks answer questions about space and movement. They cannot answer questions about mood or story [14].
- **Act it out first.** Before scripting Payday 2 objectives, designers walked the blockout while one of them called out the goals and pretended the guards were there [27]. As agents: walk the beat sheet through the level data on paper, second by second, and write what the player sees and wants at each step. This finds dull waits and missing reasons for free. It is not a playtest, so never report it as one.

## Helping people find the way

Start subtle, and add stronger signs only where testers get lost [14]. Rough order, weakest first: sound, composition, light and colour, signs in the world, repeated shapes, trails of pickups, active enemies, screen markers, solid walls. The book puts guesses on these, from about 15 percent for sound to 98 for a wall, and says that they are not scientific. Use the order, not the numbers.

- People look where they are moving, notice contrast, and rarely look up unless something draws them [14].
- Overlap a weak sign with a strong one if missing it would stop the game.
- Pickups can lead towards a drop that looks deadly, which makes them the usual way to say "this one is safe" [26].

## Running a test

**Before.** Write the question, the build ID and what you will record. A level is a guess, and the test is an experiment [19].

**Say almost nothing.** Do not explain the goal, the controls, the story or what is missing. Say only that the game is unfinished [28].

**Let them play the whole thing.** Testing one spot hides the worse problem beside it [28].

**Watch, then ask.** What people do outranks what they say. A suggested fix is often poor, but the trouble behind it is usually real [14].

**Fix one-minute problems between testers** [28]. An obvious fault hides the next one. Note the new build ID, and do not add the two groups together.

**Mix the testers.** A group of keen players can pass straight through a bottleneck and never show it [28].

**Make it cheap.** Keep a list of testers and ready-made invitations, and start from the first playable build, not the last month [28]. In de Jongh's experience, about 30 percent of remote testers answered within a week and as many again after one reminder. Invite about twice as many people as you need.

**Expect to misjudge your own level.** When testing alone, play as a newcomer: go the wrong way, read nothing, stop halfway [25].

## Afterwards, one row per finding

| Where | What they did | How many of how many | What we think it means | Next change |
|---|---|---|---|---|

Keep columns two and four apart. Mixing them is how a guess becomes a "finding".

Experts disagree on surveys: see the designer's `playtest-evidence` topic.

Numbers in brackets refer to `../references.md`.
