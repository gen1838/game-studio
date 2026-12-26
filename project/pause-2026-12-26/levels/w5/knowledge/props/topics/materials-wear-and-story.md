# Materials, wear and story

Open this when surfacing an object or deciding how old and used it is. The environment files `materials-and-texturing.md` and `nature-and-weathering.md` hold colour ranges, texture density, trim sheets and weather. Follow them; this file covers what is special to objects. Numbers in brackets point to `../references.md`.

## Few materials, clear jobs

- Give each object one main material, one second and one accent [3]. More than three needs a reason (rule of thumb).
- Every material should be told apart in grey, by brightness and shine together. If wood and leather look alike without colour, change one.
- **Roughness carries the material** more than colour does [1]. Look at it alone [11].
- Two pieces of the same metal differ slightly when they were made or handled differently [3].
- It must look right with plain base materials before any wear goes on [8]. Wear hides weak design for a day, then makes it worse.
- Use the studio's shared wood, iron, copper and brass, so that objects from one town look made in one workshop [13].

## Metals to know

| Metal | Fresh | Handled | Neglected |
|---|---|---|---|
| Copper | Pink orange, mirror to satin | Brighter on raised parts | Brown, then dark; green where wet |
| Brass | Yellow | Pale gold on edges and knobs | Dull olive brown, green in corners |
| Bronze, bell metal | Pale gold brown | Lighter rubs | Dark brown to green |
| Wrought iron | Dark grey scale from the fire | Smooth, dark, slightly shiny | Orange brown rust |
| Steel edge | Bright | Bright, scratched one way | Rust first here |

The table is common knowledge, not measured; check it against a photo of the same metal at the same age. Two facts help. Collectors prize green and brown skins on old bronze and warn against scrubbing them, while kitchen copper was cleaned and polished again and again [70]. So **green says abandoned or outdoors, bright says somebody cares.** Never put both on one surface without a reason.

Lacquered brass stays bright until the coat breaks, then darkens in patches*.

## Wear in the right order

Keep one shared mask for wear and drive the layers from it, so that chips, dirt and shine agree [8].

1. **Making.** Hammer facets, saw marks, seams, punch marks, mould lines [9].
2. **Colour variation** in large, soft areas.
3. **Touch.** Hands polish metal and darken wood and leather. Put it on handles, latches, lid fronts, the rung a foot rests on.
4. **Contact.** Paint and finish go where something slides, knocks or rests: hinge arcs, feet, corners that get carried through doors.
5. **Weather and process.** Soot above a fire door, scale below a leaking joint, sun fade on one side [9].
6. **Dust and dirt** in corners no cloth reaches, and on tops nobody uses.
7. **Story.** One or two marks that belong to this object alone.

Rules:

- No mark without a cause. Naughty Dog's artists ask "How did this happen?" before they add damage [19]. If reference does not show it, delete it, even if it is pretty [1].
- Dents and bites that change the outline are modelled. Scratches and stains are texture [10].
- Break up generated masks by hand, or they show as an even outline on every edge [19] [38].
- Medium wear is the hardest to judge, since photographs show new things and ruins [1]. Find one picture of a well-used, cared-for example before you start.
- Fingerprints and fine smears stay barely visible [8].
- Stop when the next layer cannot be seen at game distance.

## Repair

Working places mend things. A repair tells more than damage does: someone needed this, had little money and knew how.

| Repair | What it looks like |
|---|---|
| Patch on copper | Overlapping plate, rivets round it, brighter or duller than its neighbour |
| Cracked wood | Iron strap or a rope binding; cleat across the back |
| New handle | Paler wood, sharper edges, less polish |
| Worn blade | Bright strip of new steel at the edge [63] |
| Broken casting | Bolted plate across the crack |
| Leaking pipe | Clamp, wrapped cord, crust below |

One repair for each object, two at most (rule of thumb). It must be functional: a patch where nothing could leak is a lie. Vary the kind across a street, because three identical patches look like a stamp.

## Story in three marks

Write one sentence about the owner. Then choose three marks:

- one about **habit**, such as a worn left side because she is left-handed;
- one about **an event**, such as a burn, a dent or a lost key;
- one about **care**, such as a fresh rope, a name scratched on, a cloth tied to a hot handle.

Every decoration needs a reason for the person who lives there [19]. If the object repeats in the world, leave the event mark off the model and add it as a decal or a separate small part, so that copies do not share one dent. Plan clean, worn and broken versions from the start; swap a panel or open a handle rather than build a new object [14].

Check facts with narrative and level design. An object must not reveal something before its time.

## Fitting the textures

- One texture set for a small object; combine several small objects that always appear together in one sheet.
- Shared texture space for repeated parts: gears, bolts, chain links, both halves of a mirror form [12] [4]. Keep unique marks off shared areas.
- Give more texture to the front, the text and the hand-held part, less to undersides [3] [12].
- Wood grain along each board's length [12].
- Fill about 70 to 80 percent of the sheet, and leave space between pieces so that colours do not bleed at a distance: 16 to 32 pixels at 4K [9], so 4 to 8 at 1K (my scaling).
- Pack for glTF: roughness in green, metalness in blue [80], occlusion in red [81]. Colour maps as colour; the others as data.

Import a first rough colour pass into the game early [12]. Look at it there at noon, at dusk and under a lamp. The engine's light decides, not the painting program's.

## Checks

- In greyscale, each material is still recognisable.
- Every wear mark has a named cause.
- Hands, feet and hinges are the most worn places; undersides and backs differ from fronts.
- At most two repairs, each doing a job.
- The one-sentence owner can be guessed by someone else from the picture.
- Seen in the game under three lights, with nothing brighter or shinier than the player needs to notice.
