# Performance and handoff

Open this before setting a budget, and again before delivering a file. General budgets and scene measurement are in `../../environment/topics/performance.md`. Numbers in brackets point to `../references.md`. "Test A" is described at the end of that file.

## Tier first

| Tier | What it is | Effort |
|---|---|---|
| **Hero** | Player uses it, or the story turns on it | Own texture set, all sides, moving parts, states |
| **Standard** | Seen near the path, named by players | Shared materials, front and top finished, one variant |
| **Background** | Fills space | Outline and colour, shared sheet, backs left out |

I found no published triangle count for each tier, and experienced artists say none is correct: find a comparable object instead [18]. The project's own size list comes first. For orientation only, from other games and tests: a small geared machine under 15,000 triangles [12], a weapon of 20,422 with a sight of 1,842 [2], weapons at Naughty Dog under 25,000 [19]. Those are close views on strong machines. A game for old graphics cards needs far less.

Heroes may cost more, but the set must look consistent [18].

## What costs

- **Draw calls.** Each object costs at least one call per material. Test A: three materials on one cube came out as three separate surfaces. Aim for one material, two at most (rule of thumb).
- **Shared materials.** 20,000 objects with 100 materials draw far faster than with 20,000 [92].
- **Vertices** more than triangles: texture seams, hard edges and material borders all split them [79].
- **Texture memory.** With mipmaps, plain against compressed [94]: 512 px 1.33 or 0.34 MiB; 1,024 px 5.33 or 1.33; 2,048 px 21.33 or 5.33. One 2K set of three maps is about 16 MiB compressed (computed). Use one 1K sheet for a family before a 2K for one object.
- **Transparency** draws slowly. Solid shapes, even detailed ones, can be cheaper [92]. Keep glass as a small separate part.
- **Decals.** In the Compatibility renderer only 8 can touch one mesh, and 64 one view by default [95].
- **Moving parts.** Every separate mover is at least one more draw. Merge everything that moves together.

## Levels of detail

Godot makes simpler levels at import (an import setting, Generate LODs [86]) and switches when the error is about one pixel [89]. For most objects that is enough. Your job:

- Look at the automatic steps. If the outline breaks, or a rope or rail vanishes, repair the model or make a level by hand.
- By hand, one artist takes 25 to 30 percent off per step [11]. Remove what faces inward first, then bevels, then small parts. Keep the outline and the main colour areas.
- For far objects, set a visibility range on the node: a plain model without a normal map, or nothing [90]. Leave a margin between the switch distances, or it flickers. Fading costs more than a plain switch [90].
- Many copies: one MultiMesh draws them together, but they are shown or hidden together [91] and share one level of detail [89]. Split them by area.

## Collision

- Boxes, spheres, capsules and cylinders first. They are the most reliable [87].
- Convex shapes for the few objects that need them. Hollow, exact shapes only for things that never move, and they are slow [84] [87].
- Never scale a collision shape. Change its size [87]. On objects that fall, where the shapes sit also moves the centre of mass [88].
- Round off what a player could catch on. Fill small gaps under and behind.
- No collision on things smaller than the player's foot, unless design asks (rule of thumb).

If the project's size list already holds solid boxes, deliver no collision. Otherwise add simple meshes with these name endings, which Godot reads at import [84]:

| Ending | Result |
|---|---|
| `-convcolonly` | Convex collision, picture removed |
| `-colonly` | Exact collision, picture removed; still objects only |
| `-rigid` | A physics body |
| `-noimp` | Left out |
| `loop`, on an animation | It repeats; needs no hyphen |

An object called `barrel-col` by accident gets an exact shape. Avoid hyphens in ordinary names.

## Pivot, axes, sockets

- **Units:** metres. **Up:** Y in the file; the exporter converts from Blender's Z [80] [82].
- **Front:** Godot treats +Z as the front of a model, which is -Y in Blender [85]. Test A confirmed it: a node one metre towards -Y arrived at +Z. If the game counts -Z as forward, agree who turns it, and write it down.
- **Origin:** middle of the base for things that stand, the hanging point for things that hang, the grip for things that are held, the axis for things that turn. The project's list wins.
- **Moving parts** are separate objects under one parent, each with its origin on its axis, in the resting pose, with a table of axis, range and speed.
- **Sockets** are empty objects named for their use: `socket_steam`, `socket_hand`. Test A confirmed that they arrive as nodes.
- **Custom properties** are dropped unless you switch them on; the setting is `export_extras` [82], confirmed in Test A.

## Names

Lower case, underscores, general to special: `lamp_wall_brass_a`. Parts: `lamp_wall_brass_a_door`. Textures: `lamp_wall_brass_a_col`, `_nrm`, `_orm`. An outsider must understand it without a table. Agree with the environment's kit names, and do not rename later: scenes point to the file. Naming the parts well saves other teams' time [14]. In a library, add plain search words and a picture [19].

## Export list

1. Apply scale and rotation. One origin on purpose.
2. Convert curves to meshes [81], bake node materials to images.
3. Export glTF binary with modifiers applied. This is off by default [82], and Test A lost all bevels without a warning.
4. Selected objects only, no lights or cameras.
5. Backface culling on, except for real sheets seen from both sides.
6. Read the file back: names, size, triangles, vertices, materials, textures.
7. Look at it in the game: standing beside a person, at noon and at night, near and far.

## Handoff note

`name, tier, file, size, source of size, origin, front, triangles, vertices, materials, textures and sizes, moving parts, sockets, collision, states, wear variants, known faults, author, method, licence of every input, model revision`

Copy the measured lines from the file, not from memory. Mark each as "computed", "seen" or "NOT_RUN". Tell environment where it may stand, animation what moves, effects where steam leaves, audio what it is made of.

## Checks

- Triangles, vertices, materials and bounds read from the delivered file and compared with the list.
- Draw calls measured in the game with and without the object.
- No pop visible between levels while walking towards it.
- Collision shown on screen: no gap that catches, no invisible wall.
- Moving parts turn about their own axes in the engine.
- Everything has a source and a permission.
