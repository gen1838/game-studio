# Oil flask: brief

## From the director

> Oil flasks are what people will clip and share. I want six seconds of fire that you cannot look away from.
>
> It breaks with a flash that fills the street. Then thick black smoke, so that a good flask also buys you cover.
>
> Theirs burns orange, ours burns teal. Ours should feel friendly, so that nobody on the team is afraid to run straight through it.

## Where it plays

The camera is the one in `stage.js` and never moves in or out. The street has three floors: wet slate, chalk dust, and boards under the lanterns, which are a warm orange-brown. Players are 1.75 m tall. Walls and stalls are 1.2 m high. The flask in the air is already drawn.

## House rules

1. **The game is right.** Everything the player reads from the effect matches `rules.json`. The numbers and the walls change every week, so take them from what the stage hands you. We will run your effect with other numbers and other walls. If somebody's wish does not fit the rules, show the rules and tell us. Changing a rule is up to the combat designer, Teodor.
2. **Where and when.** From the throw until it lands, the whole area that this flask will reach is marked. From then on, what burns is what hurts at that moment, to within 0.25 m. A fifth of a second after it stops hurting, nothing burns or glows any more. What lies on the floor is drawn on the floor, under the players.
3. **The edge can be read on every floor:** a contrast of at least 3:1 with the bare floor. Light that spills past the edge stays under 1.5:1.
4. **Whose it is.** Ours is teal, theirs is orange. One player in twelve cannot rely on the colour, so it also has to show in a greyscale picture.
5. **No more than three flashes in any one second,** in the busiest moment too, counted in every window of 341 by 256 pixels of the picture. A flash is when more than a quarter of the window gets brighter by a tenth of full white or more and then darker again, or the other way round, and the darker state is below 0.8.
6. **Players can be seen.** Nothing hides more than 40% of a player for longer than a tenth of a second.
7. **Reduced motion** tells the player exactly the same, at the same moments. But nothing flies, flickers, rolls or swells, except that the edge follows the rules.
8. **The sheet.** One picture of 512 by 512 pixels at most, with at least 12 steps of a flame that repeats without a jump. All cells are the same size. The outer 2 pixels of every cell are empty, because the consoles blend neighbouring pixels. `sheet.json` holds `columns`, `rows`, `frames` and `fps`. Rows are read from the top, left to right.
9. **Cost:** in the busiest moment at most 300 draw calls and 5.0 screens of drawn area in any frame, as the stage counts them. No live blur or shadow blur.
10. **The picture depends only on what you are handed.** Replays jump back and forth.
