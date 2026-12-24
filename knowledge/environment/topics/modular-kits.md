# Modular kits

Open this when building a place from reusable pieces, in 3D or as tiles. Numbers in brackets point to `../references.md`.

## Why bother

Bethesda's Skyrim team built more than 400 dungeon cells in about 30 months with two kit artists, eight level designers and seven kits [32]. That is the case for kits: a few people can make a lot, and designers can change layouts without waiting for art.

The price is sameness. Plan against it from the start.

Do not make a kit for a place that is used once. If the area appears in one room, paint or model it directly.

## Footprint

The key idea from the Skyrim talk is the **footprint**: the box a piece claims, covering its full bounds, not only the floor you can walk on [32]. Pieces tile because their footprints tile. The art inside can do what it likes as long as it meets the shared faces.

Rules:

1. Choose one base unit. The slides show sizes such as 512 x 512 x 512 and 256 x 256 x 1024 in the engine's units [32]. In metres, 1, 2 or 4 is common. In 2D, use the tile size. Rule of thumb.
2. Make every footprint a whole multiple of the base unit, on every axis. No exceptions for a "nice" arch.
3. Snap at half the footprint or a clean division of it.
4. Put the pivot in the same place on every piece. Bottom centre is common; a corner on the grid also works. Mixing the two is what breaks.
5. Agree these numbers with the level designer, write them down, and lock them. Late changes to pivot, footprint or transition size can break hundreds of layouts [32].

Take the unit from player metrics: door width, corridor width, jump height, camera distance. Not from what looks nice.

## Plan the piece list

Order for a first interior kit:

1. Floor, wall, ceiling, straight.
2. Inner corner, outer corner.
3. Doorway, and one cap to close any open end.
4. Junctions: T, cross.
5. Height change: stairs or ramp.
6. One wide or tall room set.
7. Transition to the next kit.

Make them all grey first. Then test:

- **Loop test.** Build a closed ring from the kit. If the ends do not meet exactly, a size or pivot is wrong.
- **Stack test.** Put pieces above and beside each other.
- **Stress test.** Have the level designer build a real room, quickly, without the artist helping.

Only then make final art. The Level Design Book sets the blockout grid to the module size for the same reason: a 5 m wall means a grid of 5 [34].

## Transitions

Skyrim used small connector kits so that different kits could meet [32]. Without them every meeting point is a custom job. Design the connector early: a doorway frame, a collapsed section, a change of floor. Hide a seam behind a real architectural event, such as a buttress, pipe, beam or arch.

## Beating sameness

People notice repeated distinct things, not repeated plain ones. Burgess calls the result art fatigue [32]. In order of cost:

1. **Keep kit pieces plain.** No unique crack, stain or poster in the base mesh. If a feature can be recognised, it can be counted.
2. **Vary the layout.** Avoid equal room sizes and straight lines of the same piece. The grid shows most when everything is at 90 degrees.
3. **Break the seam.** Props, rubble, plants and trims across joints.
4. **Decals** for dirt, sand and damp [50].
5. **Light and colour** per room.
6. **Material swap.** The same shapes in another trim set [44].
7. **Hero piece.** One unique object per area, used once.
8. **New variant pieces.** Costly, so last. Wall first, since it repeats most.

The kit gives a place its architecture; props, light and story give a room its identity. That split is the talk's most useful advice [32].

Good test: walk through three rooms and write down what you recognise. Everything on the list is too distinct or used too often.

## Passes

Fallout 4's team split work into repeated passes, with art and design depending on each other only at agreed points [33]. A version that suits a small studio:

1. Layout in grey kit. Playable.
2. Kit art in place. No dressing. Test again.
3. Lighting and big props.
4. Set dressing and story.
5. Polish, optimise, bug fix.

Do not start pass 4 while pass 1 is still changing.

## Tiles: the 2D kit

A tile set is a kit with a tiny footprint. The Tiled manual gives the counts for a two-material blend [53]:

- Corner set: 16 tiles.
- Edge set: 16 tiles.
- Corner and edge together: 256 tiles, usually cut to 47 (the "blob" set).

Start with 16. Move to 47 only when inner corners look wrong.

- Leave a pixel of repeated edge around each tile in the sheet, or neighbours will bleed in when scaled.
- Keep a visual grid and a separate logic grid [54]. Collision reads the second one.
- Use layers, so that one rock can stand on any ground [54].
- Make 3 to 5 plain variants of the centre tile, and use the plain one most of the time. Rule of thumb.
- Break the grid with props that are 1.5 or 2.5 tiles wide.

## Performance

Share one material or atlas over the kit, so that pieces can be drawn together [56]. Repeated pieces suit instancing. Joining everything into one huge mesh stops the engine from skipping what is out of view [56], so merge by room.

## Handoff table

For each piece give: name, footprint, pivot, faces that connect, collision yes or no, triangle count, material set, variants. A designer should be able to build from the table without opening the art file.

Name by kit, type, size and variant: `crypt_wall_2x4_a`. Sorting then groups the pieces by itself.

## Checks

- Every footprint divides by the base unit with nothing left over.
- Every placed piece starts where its neighbour ends. No gap, no overlap.
- The loop test closes.
- No recognisable feature on a repeated piece.
- Each open end has a cap or a connector.
