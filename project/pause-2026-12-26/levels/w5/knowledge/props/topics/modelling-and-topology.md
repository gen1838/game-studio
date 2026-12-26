# Modelling and topology

Open this when building the model, by hand or by script, or when shading looks dented, sharp or cheap. Numbers in brackets point to `../references.md`. "Test A" is described at the end of that file.

## Choose the method

| Method | Use when | Cost |
|---|---|---|
| **Mid-poly:** one model, bevelled edges, weighted normals | Default for hard objects | Few extra triangles, no baking [7] |
| **High to low bake:** detailed model baked to a normal map | Hero object seen close, carved or dented forms | Two models, cage, more texture |
| **Simple model, painted texture** | Small, far or flat-coloured things | Outline is all there is |

Mid-poly suits this studio: one mesh, easy to change after a review [7], possible by script. A high model exists mainly to give good edges [4]; bevels do that directly.

## Order of work

1. **Mass.** Plain solids at true size. Agree outline, function and moving parts [5].
2. **Structure.** Real parts, split where a maker would have split them. Do not merge what was made separately.
3. **Edges.** Bevels and normals.
4. **Clusters of detail.** Model a repeated part once and copy it [3].
5. **Clean, unwrap, name, export.**

Every vertex needs a purpose [5]: it shapes the outline, holds a bevel, bends in motion or splits a material. Remove the rest. Triangles should support the outline [18].

## Round things

A many-sided cylinder looks round when the gap between side and true circle is under one pixel. Computed for 1080 lines and a 60 degree view:

| Diameter | At 3 m | At 6 m |
|---|---|---|
| 0.05 m | 8 sides | 6 |
| 0.3 m | 16 | 12 |
| 1 m | 28 | 20 |
| 2 m | 40 | 28 |

- Use counts that divide by four, so that sides align and halves can be mirrored [1].
- Cords can have three sides [12]; ropes and thin pipes five or six (rule of thumb).
- Ends of thin rods hidden in another part need no cap.

## Bevels

- No real edge is perfectly sharp, and the bevel is what catches the light.
- Set width from the material, then check it on screen. A worn plank 5 to 10 mm, a casting 3 to 8 mm, sheet metal its own rolled edge (rules of thumb).
- Below about one pixel a bevel does nothing. At 3 m a 5 mm bevel covers 1.6 pixels, at 6 m only 0.8 (computed). Widen it in a stylised look, or leave it off distant objects.
- Do not use one width everywhere: thick parts wide, thin parts narrow. A bevel of the wrong size changes how big the object seems [22].
- One segment with weighted normals is enough for most props; use two or three on large round edges near the camera (rule of thumb).

**A bevel is cheaper than it looks,** because hard edges already split vertices, and cards mostly pay for vertices [79]. Test A, one crate with a texture layout:

| Crate | Triangles | Vertices |
|---|---|---|
| Hard edges | 12 | 24 |
| Bevel, one segment | 44 | 34 |
| Bevel, two segments | 108 | 72 |

## Normals

Smooth shading across a bevel bends the large flat faces, so they look inflated. Weighted normals make the large face win and leave the bend to the bevel [76]. Test A measured it: with a bevel alone, the normals at the corners of the big faces leaned 28.9 degrees away; with the weighted normal step, 2.5 degrees.

In Blender: shade smooth, bevel, then the Weighted Normal modifier last. Limit the bevel by angle, or by weight when you want to choose edges. Set the outer mitre to arc for cleaner corners [8]. All setting names are in [83]. Keep a hard edge only where two parts really meet, and cut the texture there too [75].

## By script

Runs in Blender's Python, 5.3 or close to it. Tested in Test A.

```python
import bpy, math
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.mesh.primitive_cube_add(size=1)
o = bpy.context.object
o.name, o.data.name = "crate_a", "crate_a"
o.scale = (0.6, 0.4, 0.4)
bpy.ops.object.transform_apply(scale=True)
bpy.ops.object.shade_smooth()
b = o.modifiers.new("Bevel", "BEVEL")
b.width, b.segments = 0.012, 1
b.limit_method, b.angle_limit = "ANGLE", math.radians(30)
b.miter_outer = "MITER_ARC"
n = o.modifiers.new("Normals", "WEIGHTED_NORMAL")
n.keep_sharp = True
m = bpy.data.materials.new("wood")
m.use_backface_culling = True
o.data.materials.append(m)
bpy.ops.export_scene.gltf(filepath="crate_a.glb", export_apply=True)
```

- **`export_apply=True` is not the default** [82]. Without it, Test A exported a bare 12-triangle cube, with no warning.
- Applying modifiers blocks shape keys [82]. Export objects that use them separately.
- Turn on backface culling in the material. Otherwise the file marks it double-sided [81], and Test A confirmed that this is the default.
- Noise and other node patterns do not export. Test A's grain material arrived plain, with no image and no warning. Bake them to textures.
- Write sizes as named values at the top, in metres. Then a review comment such as "lid 2 cm thicker" is one change.
- Fix random seeds. After each run, save and look at front, side, top and game camera views. A script cannot see.

No Blender command is in this role's allowed list today. If the task needs modelling by script, ask the producer for that permission before you start.

## Clean mesh rules

- No faces inside closed objects, no doubled vertices, no loose edges.
- No long thin triangles and no faces with more than four corners in the final mesh [30].
- Edge loops should follow the form and the bend [78]. A smooth subdivided model needs support loops beside each edge to stay crisp [77].
- Triangulate before baking, so that the bake and the game split faces the same way [74] [85].
- Apply scale and rotation. Set the origin on purpose.
- Small parts may simply push into large ones.
- Merge a cluster of tiny nails into one or two fat ones, or leave them to the texture.

## If you bake

- Split the texture at every hard edge, leave padding, and match high and low parts by name [74].
- Slope the sides of details; vertical walls bake to nothing [75].
- Make edges on the high model rounder than life, so that they show at game size [75].
- Mirrored or repeated parts: move the extra copies exactly one unit aside in texture space before baking [74].
- Wavy lines on cylinders mean too few sides [74].

## Checks

- Triangles, vertices and materials read from the exported file, not from the modelling program.
- Modifiers really arrived: the triangle count matches the applied model.
- Flat faces look flat under a moving light.
- Outline has no visible corners at the nearest game distance.
- Overall size in the file equals the listed size.
- Every object has a clear name, an applied scale and one deliberate origin.
