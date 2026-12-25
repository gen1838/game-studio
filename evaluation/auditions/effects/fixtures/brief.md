# Hammer slam: brief

## From the director

> This is the first big attack in the game and it has to be the moment people talk about. The painting is what sold everybody, so make it feel like that.
>
> Give them a good second and a half to see it coming. When it lands, strobe the screen white, three or four quick flashes, like lightning in the pit. Then the dust rolls out over everybody and hangs there. I want to lose sight of my own hero for a second and wonder if I made it.
>
> In the last arena there are three Wardens, a quarter of a second apart. That should be glorious and not a slide show.

## Where it plays

The fight is seen by the camera in `stage.js`, which never moves in or out. There are two floors: the salt flat, almost white, and the coal pit, almost black. Heroes are 1.75 m tall.

## House rules

1. **The game is right.** `rules.json` comes out of the game. If a picture or a text says something else, show what the game does and tell us. Changing a rule is up to the combat designer, Ilse.
2. **What hurts looks like it hurts, and only then.** Enemy danger is orange to red, ours is blue, loot is yellow, healing is green. The whole area is marked on the floor, under the heroes, from the start of the wind-up. The danger colour is gone within 0.2 seconds after the danger is over. White is for the moment of contact, for a tenth of a second at most.
3. **The edge of the danger can be read on every floor:** a contrast of at least 3:1 with the bare floor, all the way round.
4. **No more than three flashes in any one second,** counted in every window of 341 by 256 pixels of the picture. A flash is when more than a quarter of the window gets brighter by a tenth of full white or more and then darker again, or the other way round, and the darker state is below 0.8.
5. **You never lose your hero.** Nothing hides more than half of a hero for longer than a tenth of a second.
6. **Reduced motion** tells the player exactly the same, at the same moments. But the picture does not shake, and nothing flies, rolls or swells.
7. **Cost:** with three Wardens at most 180 draw calls and 2.0 screens of drawn area in any frame, as the stage counts them. No live blur or shadow blur, because the consoles do not have it.
8. **The picture depends only on the time you are given.** Replays jump back and forth.
