# Stylised and anime-like effects

Open this when the art direction is drawn, painted, cel-shaded or toy-like, or when a "realistic" effect looks pasted into such a world. Numbers in brackets point to `../references.md`. Joseph Gilland's *Elemental Magic* [24] is the standard book on this subject and has not been read here. Put it first on the study list.

## Turn the word into measurements

"Stylised" is not a brief. Ask for precise words instead: clear graphic shapes, flat shading, hard edges, few colours [9]. Fill this in from the project's own pictures before you start:

| Question | Example answer |
|---|---|
| How many tones in one puff? | 2, light and shade |
| Edge | Hard, with a slight wobble |
| Smallest shape allowed | 5% of the main shape |
| Outline | None, or one colour at this width |
| Drawn at how many pictures a second? | 12, camera still at full rate |
| How does it end? | Breaks into crescents, no fade |

A style is what you leave out: less fine detail and a clearer silhouette [6]. If you cannot say what is missing, it is only a realistic effect with bright colours.

## Movement: hold, jump, settle

Drawn animation has few pictures, and each is chosen.

- **Step the picture, not the movement of the world.** For Guilty Gear Xrd, Arc System Works removed in-betweens from the character animation, because smooth motion looked like 3D [28]. That talk covers characters; applying it to effects is our step. One League of Legends artist did it to arrows: stepped image sequences and stepped fades, with a few soft glows kept [29].
- **How:** quantise the time that shape and noise read, `floor(t * 12.0) / 12.0`. A shader artist imitates drawn frames in the same way [31]. Leave position on full-rate time. Stepped position on a fast shot looks like a dropped frame.
- **Change the shape at every step.** Holding a picture and then showing nearly the same one looks like lag. Offset the noise by a new amount each step.
- **Break perfection on purpose.** Arc System Works bends its models at each key pose so they do not look rigid [28]. For effects: vary the thickness of an arc, make one spike too long, leave a gap in the ring.
- **Never step anything the player aims at or avoids.** The true position and the true edge move smoothly.

## Shape: a few big, well-cut pieces

- **Start with the black shape.** Crescents, teardrops, stars with uneven points, S-curves. Every curve has a thick middle and thin ends.
- **Group.** Ten puffs that overlap into one cloud with three bumps are better than ten separate balls. One artist built a whole explosion from a small set of drawn puffs [32].
- **Let the inside follow the outside.** Put the light tone on the side of the sun, the same side for every puff. A shade that turns with the sprite gives the trick away.
- **Speed lines** taper at both ends, vary in length, and avoid the centre where the player looks.

## Endings: erode, do not fade

A soft fade of opacity is the clearest sign of a default particle. Drawn smoke opens holes, thins to crescents and is gone. Use a threshold that rises over life (recipe in `shaders-and-textures.md`):

- smoke puffs and fire from soft round masks, combined, then cut with a narrow `smoothstep` for a clean edge [30]
- shrink the puff slightly during the last part, so the remains look lighter
- make the holes start on the side away from the wind

Halo 3 found the same thing in a realistic game: fading only the opacity of fire looked bland, so the shader crushed the dark parts first, and that gave better shapes [51].

## The Zelda example

Two artists rebuilt effects in the manner of *Breath of the Wild* and wrote down what they learned.

- **An explosion in five parts:** spiky ball, shock ring, debris, heated smoke, clearing. The first three are very fast, the last two slow [5].
- **Bright spikes for a few frames, then round smoke.** The change of shape carries the force.
- **Very fast, then nearly still.** The cloud reaches its size at once, then only turns and opens. Its spin even gathers speed as it dissolves [4].
- **Smoke can be three painted layers** sliding upward over a mesh whose points sway [4].
- **Simple masks in the colour channels** (shade, fire, erosion, opacity) with each particle driving its own progress [5].

*The Wind Waker*'s curling puffs and white wind lines are often named as a model. No first-hand account of how they were made could be opened, so study footage and measure it. Do not repeat second-hand recipes.

## Fitting effects into a 3D scene

A drawn effect in a lit world is the harder case.

- **Take the light from the scene.** Use the sun's direction and two colours from the current palette. Particles that ignore the light around them look pasted on [52].
- **Share one trait with the world:** its line width, its number of tones or its paper texture. One shared trait is often enough.
- **Break the world's rules only for a reason.** *Need for Speed Unbound* set drawn effects against a realistic world as a reward for good driving [33]. RAGE 2 keeps ordinary guns plain and saves strange colour for strange weapons [13]. DOOM lets only its strangest energy ignore physics [15].
- **Turn flat cards towards the camera** and check them from above, below and the side. In a game with a free camera, a slash or ring usually needs a mesh.

## Checks

- Freeze on any frame. It should look like a drawing somebody chose.
- Play it at full speed beside footage of the style you are following. Compare the number of distinct shapes, not the colours.
- Count the tones with a colour picker. More than the style allows means a blend or a filter has crept in.
- Look at the last third. If it is a grey veil, the ending is still a fade.
- With reduced motion on, stepped flicker is gone and shapes still change.

## Sources

[4] [5] [6] [9] [13] [15] [24] [28] [29] [30] [31] [32] [33] [51] [52].
