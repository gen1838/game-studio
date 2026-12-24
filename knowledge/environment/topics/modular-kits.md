# Modular kits

Open this when building a place from reusable pieces, in 3D or as tiles. Numbers in brackets point to `../references.md`.

## Why bother

Bethesda's Skyrim team built more than 400 dungeon cells in about 30 months with two kit artists, eight level designers and seven kits [32]. That is the case for kits: a few people can make a lot, and designers can change layouts without waiting for art.

The price is sameness. Plan against it from the start.

Decide first how widely the kit will be used, because that sets its size. Skyrim's cave kit served more than 200 places and had seven sub-kits. The Ratway kit served two, and had three [32]. Do not make a kit for a place that is used once: building it directly is faster [82].

## Footprint

The key idea from the Skyrim talk is the **footprint**: the box a piece claims, covering its full bounds, not only the floor you can walk on [32]. Pieces tile because their footprints tile. Only connecting faces may touch the edge of the box. Anything else built up to it, or past it, will clash with the piece next door: two walls in one plane, or an alcove that blocks the corridor behind. Fix the floor thickness early for the same reason [32].

Rules:

1. Choose one base unit. In metres, 1, 2 or 4 is common. In 2D, use the tile size. Rule of thumb.
2. Make footprints whole multiples of each other. Skyrim's example: a 512 cube room always meets a 256 cube hallway, but a 384 cube room ends in gaps or overlaps [32]. A character there is about 128 units, or six feet, so 512 is about 7.3 m and 256 about 3.7 m (my sum).
3. Snap at half the footprint. Keep the snap as large as you can, so that a misplaced piece is obvious [32].
4. Do not make a kit that tiles on every axis. Halls tile along one, rooms along two; go up through a separate shaft or stair kit [32].
5. Put the pivot in the same place on every piece. Bottom centre is common; a corner on the grid also works. Mixing the two is what breaks.
6. Agree these numbers with the level designer, write them down, and lock them. Late changes to pivot, footprint or transition size can break hundreds of layouts [32] [90].

Take the unit from player metrics: door width, corridor width, jump height, camera distance. Skyrim's narrowest passage was two characters wide [32].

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

- **Loop test.** Run a hallway out of a room and back into another wall. If a door misses by half a footprint, the corner piece is wrong. Fix the corner. Do not add a half-length "patch" piece: it hides the fault and breaks the kit's logic for everyone later [32] [90].
- **Stack test.** Put pieces above and beside each other. Look for two surfaces in one plane.
- **Pillar test.** Build a big room from corridor corners. Odd uses show hidden assumptions [32].
- **Stranger test.** Have the level designer build a real room, quickly, without the artist helping.

Get the whole kit working but ugly first, then finish one piece fully before making variants. Leave hero pieces until last [32]. Set the blockout grid to the module size, so that grey boxes can be swapped for kit pieces: a 5 m wall means a grid of 5 [34].

## Transitions

Skyrim gave every kit the same door frame size, so any kit could join any other without a special piece [32]. Do this first. Small connector kits (platforms, tunnels, ledges) came in with the team's next project. Hide a seam behind a real architectural event, such as a buttress, pipe, beam or arch.

## Beating sameness

Burgess and Purkeypile call it art fatigue. Players tend to spot repeated clutter first and repeated architecture second [32]. So never copy a fully dressed room: Bethesda stopped doing that after Oblivion. In order of cost:

1. **Keep kit pieces plain.** No unique crack, stain or poster in the base mesh. If a feature can be recognised, it can be counted.
2. **Vary the layout.** Avoid equal room sizes and straight lines of the same piece. The grid shows most when everything is at 90 degrees.
3. **Break the seam.** Props, rubble, plants and trims across joints.
4. **Decals** for dirt, sand and damp [50].
5. **Light and colour** per room.
6. **Material swap.** The same shapes in another trim set [44].
7. **Hero piece.** One unique object per area, used once.
8. **New variant pieces.** Costly, so last. Try mirroring first; artists tend to overestimate how many variants they need [82].

The kit gives a place its architecture; props, light and story give a room its identity. So do not tie a kit to one faction, mood or light: grimy squatters in a grand castle are fresh for free [90].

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

Name by kit, type, size and variant: `crypt_wall_2x4_01`. An outsider must be able to read it. One Bethesda kit went underused because its names were code [32].

## Checks

- Every footprint divides by the base unit with nothing left over.
- Every placed piece starts where its neighbour ends. No gap, no overlap.
- The loop test closes, with no patch pieces.
- No recognisable feature on a repeated piece.
- Each open end has a cap or a connector.
