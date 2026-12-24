# Nature and weathering

Open this for rock, terrain, water, plants, dirt, rust and age. Numbers in brackets point to `../references.md`. The rock and weathering notes follow Norton's textbook, which is old but sound on how rocks look as they break down [25].

## Rock: find the blocks

Rock comes in blocks because it is cut by beds (layers) and joints (cracks across the layers) [25]. Draw those two sets of lines first and the cliff is half finished. Keep the angle of the beds the same over the whole area unless something folded it.

| Rock | Shape it takes | What falls off it |
|---|---|---|
| Sandstone | Stepped cliffs, rounded edges | Loose sand |
| Limestone | Pits, widened joints, caves | Little; red clay stays behind |
| Shale | Slopes, not cliffs | Flakes, then clay |
| Granite | Rounded masses, boulders | Coarse grit, then clay |

Hard beds make cliffs, soft beds make slopes. Alternate them and you get the stepped canyon shape. A hard cap over soft rock leaves flat-topped mesas and pillars.

Climate picks the breakage [25]. Frost splits rock where there is water to freeze, and strong daily heating cracks bare dry rock. Both leave sharp rubble. Warmth and damp rot it chemically, so forms go round and soil gets deep. Sharp screes beside deep jungle soil is a contradiction.

Corners go before edges, and edges before faces, because more sides are open to attack. That gives the order for wear on any object: corner, edge, face.

## Ground and slopes

- Fallen rock piles against the cliff foot at a steady slope unless a stream carries it off. Coarse, angular pieces hold a steeper slope than fine, round ones [25].
- Soil is thin on steep slopes and thick at the bottom. On a hillside it collects on the uphill side of walls.
- Rivers cut a steep bank on the outside of a bend and leave a shallow one inside. Ruskin saw it while drawing, and notes that the big arch of a bridge belongs on the deep side [1].
- Water settles level. All marks from one flood, tide or pool line up at one height, whatever the props around them are doing.

This order works for building terrain: main force (river, ice, wind, sea or volcano), large landform, rock beds, water route, scree and soil, plants, paths, buildings. Each step must respect the one before. Paths avoid steep ground, and settlements sit where water and flat land meet.

## Plants: gesture before leaves

Leonardo's notes give the skeleton [13]:

- All the branches at one height, put together, are about as thick as the trunk below.
- Upper branches rise at a sharp angle; lower and older ones open out and droop.
- Twigs turn up at their ends to find light.
- More growth on the sunny side.
- Bumps on a trunk mark lost branches.

Sort species by outline. Conifers make a pointed cone with rings of branches; oak and walnut make a dome. Hallé and colleagues classify tropical trees by growth plan, which is the same idea taken further [26].

Poore points out that a mile away a tree is a mass and not leaves [2]. So:

- Near: gesture, clumps, a few clear leaves at the edge.
- Middle: clumps with light on top and dark beneath.
- Far: one shape with a softened edge and a slight light-to-dark shift, plus sky holes. Use one flat tone only if the style is flat [1].

A small set goes a long way. Firewatch had 23 hand-made trees, and only 14 of them were used all over the map [67]. Make one variant, plant a test forest with it, and only then make a second [84].

For skylines and tree lines, draw one uneven envelope curve. Let about half of the tops touch it and drop the rest below [1].

## Placing plants

Ask what each plant needs: light, water, soil, shelter, and freedom from feet and teeth. Then write rules; most engines can already scatter by height, slope and ground material [43]. Far Cry 5's method is the clearest published one [75], and it fits in a page of code:

1. Fix the order: water, roads, cliffs, then plants. Each step hands a mask to the next.
2. Score every spot for each species, from slope, height, water flow, shade and sun.
3. The species with the highest score takes the spot and clears a radius round it.
4. Size follows score, and distance from the forest edge: small and young at the edge, tall inside.
5. The winner changes the ground under it: needles, roots, shade plants.
6. Same seed, same forest.

Their art direction wanted dense forest, but animals and enemies could not move in it. They shipped the greatest density that play allowed [75]. Agree that number with level design first.

A starting set, all rules of thumb:

- Trees: slope under 35 degrees, away from the main path, clusters of 3 to 9 with gaps.
- Bushes at the edge of tree groups, where light comes in.
- Grass on open ground under 30 degrees, thin on the paths, long against walls where nobody walks.
- Ferns and moss in shade and damp.
- Rock where the slope is too steep for soil.

**To look like a forest** [84]: cluster boldly and leave parts nearly bare. Put saplings and shrubs at the feet of big trees. Add dead, fallen and leaning trees and stumps; they are cheaper too. Spend detail on trunk bases at eye level. Use ferns and shrubs on the floor more than tall grass.

Then break the rules by hand near the player's route: clear sightlines, frame the exit, hide seams. Never hide a hazard or an edge in grass.

## Weathering: follow the water

Mostafavi and Leatherbarrow treat weathering as the building carrying on after the builders leave [22]. The details of a building steer the water. So trace it:

1. Where does rain land? Tops, sills, ledges.
2. Where does it run? From the ends of sills, below pipes, down joints.
3. Where does it sit? Foot of the wall, flat roofs, inside corners.
4. What does it carry? Rust from iron, green from copper, soot, lime.

Then dirt:

- Stains run down, start at a source and fade.
- Dust settles on upward faces. Faces under a deep ledge stay cleaner or darker, depending on whether rain washes them.
- Splash dirties the first half metre of a wall. Rule of thumb.
- Hands polish rails and door edges. Feet dish the middle of steps. Picture one user, then put the damage where they touch, kick and spill [88].
- Damp at the ground eats soft stone into an undercut [25].
- Moss and lichen like damp, shade and rough surfaces. Do not paint moss on "the north side" by habit; put it where it stays wet.

Metal: paint fails at edges, scratches and joints first. Then rust bleeds down.

Wood: end grain goes first, then the side that faces the weather. It greys in sun and rots where it touches ground.

Wet surfaces look darker and shinier. The Terrain3D docs give a recipe for ground: darken the colour and lower roughness by about 30 percent [46]. Puddles sit in low spots, not at random.

## Age as a budget

Decide one number per area: years since care stopped. Hold every surface to it.

- 1 year: dust, weeds in cracks, faded paper.
- 10 years: peeling paint, saplings, broken panes, rust streaks.
- 50 years: roofs down, trees inside, metal thin.

These are rules of thumb and depend on climate. The point is agreement. A crisp paper sign in a room with a tree through the floor means that somebody came back. Say that only if you mean it.

## In a 2D browser game

Everything above survives as silhouette and tone. Give rock layers one tilt. Darken cracks, lighten top planes. Draw three trees and reuse them at two sizes. Put drips under the ledges. Animate only a few items, slowly, and stop them when reduced motion is on.

## Checks

- Rock beds share one tilt and match across gaps, unless a planned fold or fault explains the change. Rubble matches the cliff above, and is missing where water or wind clears it.
- Water marks from one event are level.
- Every stain has a source above it.
- Plants stand where they could live, and paths are free of them.
- All surfaces agree on the same age.
