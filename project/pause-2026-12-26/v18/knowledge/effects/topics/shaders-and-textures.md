# Shaders and textures for effects

Open this when you write or repair an effect shader, choose between a flipbook and noise, or pack a texture. Numbers in brackets point to `../references.md`. Limits of the engine are in `godot-particles.md`, cost in `performance-and-overdraw.md`.

## The four moves

Most stylised effects combine four simple operations [47]. Learn them one by one before stacking them.

| Move | What it does | Key line |
|---|---|---|
| Scroll | Moves a texture along a mesh | `UV + dir * TIME` for a flow; drive it by age, with repeat off, for one sweep |
| Erode | Eats the shape away | `smoothstep(age, age + edge, mask * noise)` |
| Distort | Makes edges swim | `UV + (noise - 0.5) * 2.0 * amount` |
| Push | Moves the mesh's own points | `VERTEX += NORMAL * noise * amount` |

- **Centre the distortion.** Raw noise runs from 0 to 1 and pushes everything one way. Move it to -1 to 1 first [47] [4].
- **Mask last.** Multiply by a soft shape after all distortion, so nothing touches the border of the card. A visible card edge is the most common fault beginners are told about [4].
- **Scroll two samples** at different scales and speeds and multiply them. One sample alone shows its repeat.
- **Multiplying darkens.** Every extra noise layer pulls the result towards black, so narrow each one's range first, for example `mix(0.4, 1.0, noise)` [50]. If you can see two textures sliding over each other, their speeds are too far apart [50].
- **Warp for smoke.** Reading noise at a position moved by other noise gives rolling shapes. It is strong and hard to steer, so begin small [48].

## Erosion that looks drawn

Compared with fading opacity, a moving threshold keeps edges crisp and changes the shape. `edge` sets the style: about 0.02 for cut paper, 0.3 for mist (starting values, rule of thumb).

This fragment was run here in Godot 4.8 with the Compatibility renderer, on a small test scene. It gives fire that turns into smoke in a single system.

```glsl
render_mode unshaded, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
varying float age; // vertex(): age = INSTANCE_CUSTOM.y;

void fragment() {
	float drawn = floor(TIME * 12.0) / 12.0;            // stepped pictures
	float n = texture(noise, UV * 0.7 - vec2(0.0, drawn * 0.15)).r;
	float solid = smoothstep(age, age + 0.08, texture(mask, UV).r * mix(0.4, 1.0, n));
	ALBEDO = texture(ramp, vec2(1.0 - age, 0.5)).rgb * solid;
	ALPHA = solid * smoothstep(0.1, 0.5, age);          // 0 adds light, 1 covers
}
```

`mask * noise` must never exceed 1, or pieces are left at the end and pop. Billboard code is left out: a custom particle shader has to turn its own card towards the camera. `INSTANCE_CUSTOM.y` holds the age from 0 to 1 when the particles use `ParticleProcessMaterial` [69]. With MultiMesh you must fill it yourself.

## Which blend

| Blend | Use | Danger |
|---|---|---|
| Mix | Smoke, dust, scraps, dark edges | Wrong order is visible |
| Add | Sparks, light, magic on dark | Vanishes on bright sky, piles up to white |
| **Premultiplied** | Anything that has to be both | Colour must be multiplied by the shape |
| Scissor or dither | Splashes, leaves, scraps | Rough edges, but correct order and depth |

Premultiplied blending puts light and cover in one draw call and one order. Two shipped teams chose it for explosions [57] and for phones [53]. Make it the default here. Turn fog off for added light, or distant glows gain a grey card [70].

## Soft edges against walls

Standard material: turn on *Proximity Fade*. In a custom shader, compare your depth with the scene's. **Tested here:** in Compatibility the depth value has to be moved from 0..1 to -1..1. The line printed in the documentation [72] does not do that and gave a wrong distance.

```glsl
vec3 ndc = vec3(SCREEN_UV, textureLod(depth_tex, SCREEN_UV, 0.0).r) * 2.0 - 1.0;
vec4 p = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
float gap = VERTEX.z - p.z / p.w;                       // metres to the surface behind
solid *= clamp(gap / softness, 0.0, 1.0);
```

It costs one texture read per pixel, so give it to large soft cards and not to sparks.

## Flipbook or shader?

| | Flipbook | Noise and threshold |
|---|---|---|
| Good at | Real curling, splashes, drawn poses | Flow, dissolve, endless variety |
| Memory | High | Very low |
| Variation | None, except turn, mirror, start frame | Every particle differs |
| Speed | Choppy when slowed | Always smooth |

- **Count the pictures.** Playback rate is pictures divided by life: 64 pictures over 8 seconds is 8 a second and looks choppy [63].
- **Blend between pictures** for smoke. Plain blending ghosts at the outline. Motion vectors bend one picture into the next. They cost extra memory and shader work, and allow far fewer pictures [49].
- **Mixed approach:** one good still shape with distortion and erosion. Many games do exactly this [14]. Try it first.
- **In a drawn style,** 4 to 8 hand-shaped pictures without blending may be right (rule of thumb).

## Textures

- **Grey, then a ramp.** Paint brightness only and colour it through a strip. One image serves fire, magic and smoke [51].
- **Pack the channels:** R shape, G noise for erosion, B inner light, A outline. Four masks for one read [5] [58]. Mark such a file as data, not colour, or its values shift on import.
- **Fill the frame.** Empty transparent borders are drawn and paid for [58]. Leave a few pixels of margin against bleeding.
- **128 to 256 pixels** is enough for most puffs (rule of thumb). Measure the largest size on screen and go no higher.
- **Make them in code.** Noise, rings, stars and soft discs can come from a script with a fixed seed. Then size, tiling and licence are never in doubt. Check tiling by offsetting half the width.
- **Record every downloaded texture** with its source and licence in the asset register.

## Debugging a shader

1. Output one value as colour: `ALBEDO = vec3(age);`. If it is not what you expect, stop there.
2. Freeze time and set the age with a uniform from 0 to 1.
3. Switch off moves from last to first until the fault goes.
4. Look at the card itself: `ALPHA = 1.0`.
5. Test with one particle, then ten on top of each other.

## Sources

[4] [5] [14] [47] [48] [49] [50] [51] [53] [57] [58] [63] [69] [70] [72].
