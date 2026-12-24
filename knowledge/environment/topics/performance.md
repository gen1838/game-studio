# Performance for environments

Open this when setting budgets, when a scene is slow, or before final art. Numbers in brackets point to `../references.md`.

## Budget before art

An environment is usually the largest cost on screen. Agree these with the architect before making final assets:

- Target device, resolution and frame time. At 60 frames a second everything has 16.67 ms, and art gets a share of it.
- Draw calls, triangles in view, texture memory, transparent layers, shadow lights.
- Download size, for the browser.

A rough published guide for WebGL: 100 to 200 draw calls on low-end phones; strong desktops cope with thousands [59]. Test on the weakest device you promise to support, early [56].

## Find the limit first

Do not optimise by habit. Run this test from the Godot docs [56]: compare speed in a very large window and a very small one.

- **Small window much faster:** the limit is pixels. Look at overdraw, transparency, post effects, resolution, heavy materials.
- **No difference:** the limit is elsewhere. Look at draw calls, materials, object counts, scripts, vertices.

Then change one thing and measure again. Record device, resolution, scene and camera with each number. A figure without those is worthless.

## Draw calls and materials

- Share materials. Many objects over a hundred materials draw far faster than the same objects with one each [56].
- One atlas or trim sheet for each kit.
- Instancing for repeats such as grass, posts and rocks. One batch is shown or hidden as a whole, so split it by area [57].
- Merge small static pieces that are always seen together. Do not merge the whole level: the engine can no longer skip hidden parts [56].
- An omnidirectional light with shadows draws the scene up to six more times [59]. Use few, or bake.

## Pixels and overdraw

4K has 27 times the pixels of 640 x 480 [56]. Every layer of transparency pays that price again.

- Trim the empty area from sprites and leaf cards. Slightly more geometry in exchange for less empty transparency is often a good deal [56].
- Use cut-out or dithered edges instead of blending where you can. Blended objects also sort badly [58].
- Limit fog cards, light shafts and smoke that fill the screen. Two or three full-screen layers is a lot on a phone. Rule of thumb.
- Phones handle overdraw especially badly, because of how they render in tiles [56].
- Cap the device pixel ratio. A ratio of 3 has 2.25 times the pixels of 2.

## Detail by distance

- **LOD.** Simplify when the change is about a pixel on screen. That is Godot's default, chosen so that nobody notices [57].
- **Merge far things.** Many meshes near, one simple mesh far [57].
- **Cheapen materials** in the distance: drop the normal map, drop shadows [57]. Saints Row 2 dropped features at 30, 60 and 90 metres; the normal map was missed least [73].
- **Match the outline.** Its low-detail city popped because the far silhouettes differed from the near ones [73]. Simplify inside the outline, never the outline.
- **Margins.** Leave a gap between the switch-in and switch-out distances, or objects flicker at the border [57].
- Triangles smaller than a pixel cost a lot and add nothing [56].

Nanite in Unreal removes most hand-made LOD work for solid objects. Thin and masked foliage is still its weak point, and support has changed with each version [62]. Read the notes for the exact version in use, then profile. Do not carry over rules from an old article.

## Layout as optimisation

The strongest tool belongs to the artist and the level designer together. Occlusion culling only helps if something big blocks the view [57].

- Break long views with walls, bends, hills and buildings at regular intervals.
- Use offset doorways between rooms.
- Prefer large simple blockers.
- In open land, a hill in the middle of the view hides more than any setting.
- Use fog or a designed skyline to end the view honestly.

Do this in the blockout. After final art it is expensive.

## Memory

- A full set of mip levels adds about a third [60].
- File size is not memory. A PNG or JPEG is unpacked to 4 bytes a pixel unless the format stays compressed on the graphics chip [60].
- Use GPU-compressed textures for 3D in the browser. Keep pixel art uncompressed, since compression ruins it [56].
- WebGL cannot tell you how much memory is free. Set your own budget and handle a lost context [60].
- Keep textures to 4,096 on phones, 8,192 on older desktops [58].

Quick sum: width x height x 4, plus a third with mip levels.

| Image | Raw | With mips |
|---|---|---|
| 1024 x 1024 | 4.2 MB | 5.6 MB |
| 2048 x 2048 | 16.8 MB | 22.4 MB |
| 4096 x 4096 | 67.1 MB | 89.5 MB |

## Light

- Baked light is cheapest at run time and best looking for static places. Indirect light is soft, so its map can be coarse [48].
- Bake at low resolution while the design moves, and once properly at the end.
- Fake where it is fair: a soft blob under objects, a second dim light for bounce [48].
- Fewer, larger lights. One badly set-up scene in Rift Apart spent 25.6 ms on light against a budget of about 8 [77].
- Decals cost by the screen area they cover. Keep them small and few [50].

## Foliage

The worst case: thin, transparent, moving and numerous.

- Clump the grass. Fewer and wider clusters, more ground colour showing through.
- Tint grass to the ground below it, stronger towards the base and with distance. The Witcher 3 did this from one colour map [76]. Thin coverage then still looks full.
- Fade density with distance, not height.
- Drop shadows from far plants first.
- Keep wind in the vertex stage and fade it with distance. Three levels are enough: whole tree by height, branch by distance from the trunk, leaf by distance from the branch [74].
- Leaf cards thin out as mip levels shrink. Adjust the alpha so that coverage stays the same [74]. Firewatch lowered the cutoff with distance, for a fuller, more stylised tree [67].
- Not every trunk needs a canopy. Use dead trees and bare trunks inside a dense wood [84].
- Look straight down and along the ground when testing. The low view stacks the most layers.

Triangles per detail level in shipped games, near to far, for scale only:

| Game | Asset | Steps |
|---|---|---|
| Horizon Zero Dawn [74] | Tree | about 10,000, 2,600, 1,200, 200, 12 |
| Horizon Zero Dawn [74] | Plant | about 2,000, 800, 140, 8 |
| Firewatch [67] | Pine | 2,484, 1,461, 1,117, 739, 4 |

Lines without a number are common practice.

## Canvas 2D

No draw call counter here, so think in pixels copied per frame.

- Prerender static layers to offscreen canvases and copy them [61].
- Whole-number positions. No resizing in the copy. No live blur or shadow [61].
- Skip whatever is outside the view.
- Create gradients and patterns once, not each frame.
- Create no new objects inside the loop; the resulting clean-up pauses are visible.
- Put the fixed sky on its own canvas or in CSS [61].

Quick estimate: add up the areas of everything copied, divide by the screen area. Five layers over a full screen is about 5x. Compare builds by this figure before you can profile.

## Failing gracefully

Decide what goes first when a device is weak: post effects, then ambient particles, then far detail, then resolution. Never the things that make the route or hazards clear. Build those switches in early and name them.

## Checks

- Budgets written with device and resolution.
- Numbers measured at the worst camera, not the average.
- Memory total listed per scene.
- Before and after recorded for each optimisation, one change at a time.
- Readability re-checked after every cut.
