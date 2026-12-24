# Colour, light and atmosphere

Open this when choosing a palette, setting a time of day, lighting a scene, or using fog and depth. Numbers in brackets point to `../references.md`.

## Start with one light idea

Write a single sentence before touching a palette: where the main light comes from, what colour it is, and what the shadows are filled with. "Low sun from the left, warm; shadows filled by a clear blue sky." Everything else follows. Most scenes that look wrong have two suns, or shadows with no source of fill.

A small light in a large dark looks brighter than a large light with a little dark, says Poore [2]. His strongest device is a series of gradations that brings the lightest light against the deepest dark.

Then pick one tone plan per area. Poore's plates show six [2]: light and dark split on a diagonal; light ringed by dark; dark ringed by light; a slide from dark to light; mostly grey with small black and white; black against white with grey around. Neighbouring areas should differ.

More contrast between parts gives intensity, more similarity gives calm [7]. Plan it over the whole game. If the first room is at full intensity there is nowhere to go.

## Planes

Carlson's theory of angles gives a sound starting order for daylight landscape [5]: sky lightest, flat ground next, slopes darker, upright things darkest. It follows from how much sky each plane faces. It breaks at sunset, in snow, and where a lit upright meets a dark storm. Use it as a default and break it on purpose.

## Palette

- **Choose values before hues.** Four flat tones are enough for the first pass. Loomis taught picture planning in simple tones [4]. Then trade variety against contrast: scenery close in value can hold many shapes and strong hues, while a wide value range needs a few simple masses [3].
- **Judge colours in place.** Albers showed that a colour changes with its neighbours [10]. Put the swatch in the scene before arguing about it.
- **Give each area a colour identity.** One dominant family, one support, one small accent. A 60/30/10 split is a common rule of thumb.
- **Reserve one accent for gameplay.** If the goal is lime, no plant is lime.
- **Do not paint an area in one hue.** Rift Apart's lava cave matched its red concept art, and players could not find the way. The fix was to knock out a wall and let in sky light of another colour [77].
- **Shift, do not dirty.** Ruskin advises moving all the colours by the same step when the light changes, and darkening towards a deeper hue instead of grey or black [1]. Valve's shadows go cool, not black [63].
- When a palette feels flat, first check that large natural areas shift in both lightness and purity across their width [1]. Then run through Itten's contrasts [9]: hue, light and dark, warm and cool, complementary, simultaneous, saturation, area. Usually one of these is missing altogether.

## Depth through air

Leonardo's notes hold up [13]. With distance, things turn bluer, softer and lower in contrast. Darks change first; lights hardly move. The base of a hill is paler than its top, because the air is thicker low down. The sky pales towards the horizon.

Build it like this:

1. Take each layer's local colours.
2. Give each layer a distance `d` (play layer 1, scroll factor `1/d`). Mix all its colours towards the air colour by the same `1 - exp(-k(d - 1))`, with `k` set so that the farthest lands at 60 to 90 percent.
3. Do not mix darks extra. In pale air they already move most; in dark air the lights do.
4. Reduce the range of values and the amount of detail at the same rate as the size. Speed notes that mist simplifies tone [3]; a pale far hill with crisp leaves breaks the illusion.
5. Paint each layer paler at its foot if there is mist.

The air colour is a design choice. Firewatch's fog is reported to change colour with distance instead of using one tint; the slides we read do not cover it [67]. Night, dust and underwater all have an air colour too.

A warning for games: air tints everything equally, including the pit. Keep dead space darker or in some other way different from ground.

## Lighting a playable space

Yang's order: light the whole place in blockout first, then exits and the main path, then set pieces, then iterate and stop [36]. He builds a hierarchy, so the important exit gets more light. When in doubt, add fill, and use few lights.

Insomniac's order for Rift Apart [77]: lock exposure, set key and sky, then bounce and reflections, then placed lights, then post effects last. Changing an early step undoes the later ones.

1. Fill: the lowest light in the scene. Nothing the player needs may fall below it.
2. Key: the main direction. Insomniac photographed a grey card on a sunny afternoon and found sun to shade at about 3:1 [77]. Start there for a clear day.
3. Gameplay lights: exits, choices, dangers. Rank them. The important exit is brighter than the side room.
4. Accents: windows, screens, fire. Every one needs a believable source.
5. Darken around the goal as well as lighting it. Give the exit light a different hue from its surroundings [77].

**Too bright or too flat?** Remove lights before adding any. Three to five large lights are easier to control than ten to fifteen [77]. Games add light, so scenes drift towards over-lit [85]. On wet floors, keep direct light low and let the reflections draw the silhouettes [86]. Keep fights brighter than the walk between them [85].

INSIDE placed bounce, rim, occlusion and shadow by hand instead of trusting automation [64]. That works for a fixed view, and in Canvas 2D it is the only choice: light there is paint.

## Physical light levels

If the engine uses real units, start from the real world [47]. Approximate lux:

| Scene | Lux |
|---|---|
| Direct sun at midday | 110,000 to 120,000 |
| Clear blue sky at midday | 20,000 |
| Overcast midday | 1,000 to 2,000 |
| Supermarket | 750 to 1,000 |
| Kitchen | 300 to 750 |
| Bedroom | 150 to 300 |
| City street at night | about 30 |
| Moonlight | under 1 |

The lesson even for stylised work is the size of the steps. An indoor room is hundreds of times dimmer than direct sun, so a doorway should glow.

## Which global light method

From the Godot docs, with equivalents elsewhere [48]:

- Static place, low-end or browser: bake lightmaps. Best quality for the frame cost. Needs a second set of UVs. Useless for generated levels.
- Moving light or generated levels: probes, or real-time methods on strong machines.
- No budget: a second light from the opposite side, no shadows, 10 to 40 percent of the energy, no highlights.
- Thin walls leak light in most methods. Make them thicker or add hidden blockers.

When baking for the web, keep texel size even, keep charts from overlapping, and expect very dark materials to bake badly [51].

## Fog and gradients

- Depth fog for distance, height fog for valleys, volumetric fog for shafts and rooms. Volumetric fog has a limited range, so combine it with depth fog [49].
- Mist is near white; smoke is darker [49].
- Tint fog towards the sky colour, so that the far edge disappears.
- Dark gradients show bands. Bake a little noise into them, or turn on the engine's debanding [58]. In Canvas 2D, draw a small noise tile over the gradient at very low opacity.

## Checks

- Every shadow points away from the same source.
- Shadow colour matches its fill, and is not black.
- Far layers are lower in contrast than near ones, in order.
- The gameplay accent appears nowhere else.
- The scene still reads in greyscale and on a dim phone. A person has to check the second one.
