# Composition and readability

Open this when planning a scene's layout, checking whether the player can read it, or fixing a scene that feels busy or flat. Numbers in brackets point to `../references.md`.

## Two jobs, one order

A place in a game is both a picture and an instruction. The picture says "this is somewhere". The instruction says "stand here, not there". When they compete, the instruction wins. The Witness team wrote this down as a goal: put as little noise as possible in the player's mind, and let art extend the game design [66]. Valve did the same in Team Fortress 2, keeping world textures loose and painterly because photographic detail made characters harder to pick out [63].

Settle a rank for everything on screen before any detail:

1. Player and anything that can hurt or be used.
2. Surfaces the player can stand on, and their edges.
3. The landmark or exit.
4. Everything else.

Each rank gets more contrast, sharper edges or more motion than the one below. If two ranks look equal, the scene is not finished.

## Value first

Livingstone's account of vision says that the part of the brain handling depth, motion and position is close to colour-blind [11]. Things that differ in hue but not in brightness are hard to place. So a red spike on a green wall can look obvious in a palette and vanish in play.

How to test it:

- Convert the mock-up to greyscale. Rank 1 and 2 must still separate.
- Compute the contrast ratio between each gameplay colour and the colour touching it. Use 3:1 as a floor. This is borrowed from web accessibility rules for graphics needed for understanding [37], not a game standard, but it is easy to measure and gives an argument an end.
- Test against the worst background the object can cross, not the average one.
- If the palette cannot move, add a light or dark edge line. Or give the object both a white and a black part, and keep what passes behind it between `#5a5a5a` and `#949494` in brightness. Only the colour that touches the background counts.

Contrast ratio is `(L1 + 0.05) / (L2 + 0.05)`, lighter over darker, where `L = 0.2126 R + 0.7152 G + 0.0722 B` on linear values. Convert each sRGB channel first; averaging raw hex values gives a wrong answer.

## Laws worth using

Ruskin's list from 1857 still works as a checklist [1].

- **One principal.** One feature leads. If everything leads, nothing does. Do not make it so obvious that the rest looks like packaging.
- **Repetition.** Echo the main form at a smaller size nearby.
- **Ordered change.** A row of arches should change a little as it goes. Exact repetition reads as machine work.
- **Contrast by stealth.** Break a series with one exception and the eye goes there.
- **Interchange.** Let a dark shape cross into light and turn light against dark. A trunk that is dark on sky and pale on hillside stays visible all the way down.
- **Breadth.** Keep light with light and dark with dark. Scattered patches kill a scene.

Poore adds entry and exit [2]: keep the foreground unbarred, give one main stop, and avoid two exits of equal pull. Eye tracking gives his planned eye path only mixed support, so rely on ranked focal points and test the route with players.

Speed's advice on edges needs care [3]. He notes that painters often put their sharpest accents on minor things. That suits a canvas. In a game, spend sharp edges on gameplay first. In scenery, vary them: let an outline melt into its neighbour in some places and firm up in others.

## Big, medium, small

Blevins sorts shapes into primary, secondary and tertiary, and favours uneven splits over halves [12]. In practice:

- Block the scene with 3 to 5 big shapes. Rule of thumb.
- Check that it reads at thumbnail size, around 160 pixels wide. Rule of thumb.
- Put small detail in clusters with quiet areas between. Vary both the size of the clusters and the distance between them; Vaccaro warns that even clumps turn into another kind of noise [68].
- Keep the quiet area next to the focal point, not far from it.
- Put about 70 percent of the detail in 30 percent of the space. Two artists give this split separately [82] [83]. Rule of thumb.
- Merge props into one shape by overlapping them, one light and one dark [2].
- Where lines cross awkwardly, cover the crossing with a mass in the same layer [3].
- A focal point can be empty. A dark plain gap in a busy coral wall draws the eye because it is the quiet part [68].

## Guiding without shouting

- A tall draw at the end of a view pulls people forward. Theme parks depend on it [31].
- Light, movement and openings attract. Rough, spiky or broken forms say "not here" [35].
- Dressing can carry the rule. In The Last of Us Part II, dense ivy marks a closed building and cleared ivy an open one [34]. It works only if it is never broken.
- Use one visual language for one meaning. If a pale lip means "you can stand here", nothing else may have a pale lip.
- Decoration that looks useful is a bug. A ledge with no collision, at jump height, with the platform colour, will kill the player and they will be right to blame the game.

Painted markers on climbable edges split opinion. One side says they rescue players from cluttered scenes; the other says they are proof that the clutter came first ([summary](https://en.wikipedia.org/wiki/Yellow_paint_debate)). Fix the clutter, then test. If players still miss the route, mark it.

**Leading lines are disputed.** The Level Design Book calls them, and shot composition, a fallacy: a player's camera holds no frame, and eye tracking does not show gaze being led that way [34]. Vaccaro of Naughty Dog uses them in open areas anyway, with river flow and rock angles, but beside a landmark that stays in view [68]. Follow the common ground: build sightlines, openings and a visible landmark first, and treat lines as a bonus. Compose for places where the player must stop, arrive or choose: doors, ledges, forks [82].

**Make paths honest.** If it looks walkable, let them walk it. If not, make that obvious [92]. Naughty Dog also keeps destinations and touchable areas clean of clutter [89].

## Fixed camera and side view

Here you control the frame, so use it. Playdead tuned light and detail for a known camera, scaling both by distance and by importance [64]. For side view:

- Hold the play band to a value range nothing else uses. `2d-and-parallax.md` gives Dead Cells' reading order.
- Keep background contrast low behind the band and let it rise above and below.
- Compose at the frames that matter: start, first jump, hazard, goal.
- Check the narrowest and the widest supported view. Composition that works at 16:9 may lose its landmark in a tall phone view.

## Quick review

1. Blur or shrink the frame. What do you see first? Is that rank 1?
2. Remove colour. Can you still trace the safe route?
3. Point to everything that looks standable. Is it?
4. Point to everything that looks dangerous. Is it?
5. Cover the focal point. Does the scene lose its reason? If not, it had none.
