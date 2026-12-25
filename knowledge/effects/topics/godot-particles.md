# Effects in Godot 4.8, Compatibility renderer

Open this before you choose a node, when something works in the editor of another renderer and not here, or when particles vanish, pop or sort wrongly. Numbers in brackets point to `../references.md`. Read from the 4.8 documentation and engine source. Lines marked **tested** were run on 25 December 2026 in a small scene with a software graphics driver, not on a player's machine.

## Choose the node

| Need | Use | Why |
|---|---|---|
| Hundreds of simple pieces | `GPUParticles3D` | Motion runs on the graphics card |
| Few pieces that follow a rule exactly (bolts, markers) | `MultiMeshInstance3D`, moved by script or shader | You own every position. One draw call |
| Endless drift around the camera | `MultiMesh` with positions worked out in the vertex shader | No memory of the past, so nothing to restart |
| Slash, exhaust line, contrail | `Trail3D` | New in 4.8, works in every renderer [65]. **Tested** |
| Beam, ring, wave | A mesh with a scrolling shader | Cheapest, and exact in shape |
| Very old phones (Adreno 3xx) | `CPUParticles3D` | GPU particles refuse to run there [67] |

`CPUParticles3D` has fewer features: no turbulence, collision, attractors, sub-emitters, trails, or several draw passes [62].

## What Compatibility cannot do

| Missing | What happens | Instead |
|---|---|---|
| Trails on particles | Warning, no trail. **Tested** | `Trail3D`, or stretch along speed |
| Sub-emitters | Not supported [67] | Second system, started by script |
| `emit_particle()` from code | Warning, nothing. **Tested** | MultiMesh, or restart a pooled system |
| Signed distance collision, vector fields | Not supported [66] [67] | Box, sphere and height field colliders. Box and sphere attractors |
| Brightness above 1.0 | Colours clip [66] | Contrast: dark edge under the light |
| Debanding setting | Not available [71] | Fine noise in the texture or shader, a trick INSIDE relied on [56] |
| `GeometryInstance3D.transparency` | Ignored [68] | Fade in your own shader |
| Soft edges on cut-out shapes (alpha to coverage) | Not supported [66] | Smooth the edge in the shader |
| Shader precompiling | Does not apply [73] | Show each effect once while loading |

Glow, fog, the screen texture and the depth texture do work [66].

## Settings that surprise people

- **Rate is amount divided by lifetime** [62]. A longer life means a thinner stream.
- **Changing `amount` restarts the system.** `amount_ratio` does not, but it saves no time either [68]. For a real saving, use two systems or a smaller `amount`.
- **The visibility box decides whether particles exist.** When it leaves the view, the whole system disappears, and collisions only work inside it [62]. Set it by hand with room for the furthest particle.
- **`fixed_fps` is 30 by default** [68]. In-between pictures are interpolated, but fast curved paths and bounces get coarse. Try 60. For flipbooks use 0 or the flipbook's own rate [63].
- **`preprocess` runs all skipped steps at once** and can be very costly [68]. A second or two for a chimney is fine, thirty is not.
- **`explosiveness` at 1 emits all at the same moment.** Randomness then has no effect [62].
- **Local coordinates off** for smoke from something that moves, or the puffs travel with it.
- **Colour from the particle** needs *Vertex Color, Use as Albedo* in the material. **Size** needs *Keep Scale* when the card faces the camera [63].
- **Turbulence** is heavy: a few systems at most, not for phones or web. It bends movement that exists and starts none [64].
- **Fast particles pass through thin colliders.** Make those thicker or raise the fixed rate [64]. At most 32 colliders and 32 attractors act on one system [67].

## One-shot effects

1. Build a pool at loading. Never create a system in the middle of a fight.
2. `restart()` clears and starts again. `finished` is only sent by one-shot systems [68].
3. The engine keeps a one-shot running for about 1.2 times its lifetime [67]. Only then return it to the pool.
4. For repeatable tests turn on `use_fixed_seed` and set `seed` [68].
5. On a new scene, `clear()` everything: systems, trails, lists.

## Order

Transparent things are drawn after solid ones, from back to front, by the position of the **node**, not of each particle [71].

- Two systems at the same place will swap. Set `render_priority` in the material, or `sorting_offset` on the node.
- Inside one system, *View Depth* order is sorted on the CPU here, with positions two frames old [67]. It costs time and lags when the camera turns fast. Try first: premultiplied or added light, low contrast, very small pieces, or lifetime order. All of these hide wrong order [59].
- Scissored or dithered pieces write depth and need no sorting.
- The screen texture is copied once, before transparent things are drawn. Heat haze therefore cannot bend smoke or other effects [72].

## MultiMesh details

- It is drawn completely or not at all. Split large fields by area [74].
- `visible_instance_count` changes the count without a new buffer.
- Colour and custom data are packed to 16 bits in Compatibility [68]. Store ages and seeds as 0 to 1, not as seconds since the start.
- Birth time, start and speed as instance data plus one `now` uniform give free movement: `p = p0 + v*t + 0.5*g*t*t` [59].

## Loading without a hitch

First use of a new material can stutter, because Compatibility compiles it then. Put every effect in front of the camera, tiny or behind a cover, for at least one frame during loading [73]. Include the rare ones: death, victory, the last boss.

## Before you say it works

- The output log has no warning with "Compatibility renderer does not support".
- Capture in *this* renderer, not in Forward+.
- The effect survives pause, slow motion, restart and scene change.
- Look away from it and back again. Did it pop?

## Sources

[56] [59] [62] [63] [64] [65] [66] [67] [68] [71] [72] [73] [74].
