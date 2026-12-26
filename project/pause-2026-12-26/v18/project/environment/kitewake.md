# Kitewake: the world and how it looks

By `environment`, 2026-12-25. **Decided:** new buildings and kites come from approved pictures, then Blender. Those in these pictures are stand-ins. **Proposed:** everything else.

**Painted rocks with crooked villages, standing in wind and sun above a bright sea of cloud.**

1. **Pale edge, dark foot, haze behind.** People limewash the rim, so you see where an island ends.
2. **One outline and one colour each.** All seven must differ in plain black.
3. **Warm means people, cold means cloud.** Orange light and moving cloth say somebody is home.

## Light

| When | Light | Feeling |
|---|---|---|
| Morning | Low gold from the side, long shadows | Setting out |
| Noon | Clear blue, short shadows | Speed, fights |
| Late day | Copper on lilac cloud | Secrets |
| Dusk, night | Dark blue, orange lamps | Lonely, hiding |
| Inside cloud | One dim colour; lamps make halos | Fear |

The cloud's top climbs from 0 to 40, 80 and 120 m. Each step also adds grey: Act 1 is blue, Act 2 hazy, Act 3 has snow. The ending returns to blue.

## The islands

| Island | Outline | Rock, plants | Sound | Flying round it |
|---|---|---|---|---|
| **Doorstep:** honey, wax | One steep hill, zigzag stair | Tan stone, purple heather | Bees, small bell | A tight spiral |
| **Shrug:** clay, pumpkins | Two shoulders over an arch | Red clay, green tops | Potters' wheels | Over, or through |
| **Sunday:** dye, once | Flat table, bare poles, stepped keel | Violet slate, weeds | Loose rope tapping | Long and low |
| **Ladle:** bells | Bowl with a long handle | Grey granite, rainwater | Hammer, deep hum | Down into the bowl |
| **Halfloaf:** grain, market | Round loaf with a bite taken out | Brown crust, golden field | Crowd, mill | In and out of the bay |
| **Long Breath:** timber, high lamp | Needle, the highest | Dark columns, bent pines | Wind in needles | Climbing past it |
| **Mind the Goat:** wool, cheese | Two horns | Rust-red layers, thin grass | Goat bells | Between the horns |

![Map](kitewake/map.png)

The lane comes from the levels role's `map.json`. The places of Ladle, Halfloaf and Mind the Goat, Long Breath's height and the wind are proposed here.

**Thriving:** bell, washing, flags, people, lamps. **Closed:** empty frame, none of those, weeds. **Under cloud:** rock fades into white from below; only high things stay visible.

## Reading the air without interface

- **Wind:** flags, scarves and bent trees all lean the same way.
- **Warm air:** pale seeds climb in a spiral, with a small flat-bottomed cloud on top.
- **Sinking air:** brown leaves tumble on the sheltered side.
- **Cloud:** you see 25 m past your own kite, then only outlines against a lamp.
- **Landing:** every deck is pale at the end and sides.
- **Danger:** strong red is only for warnings.

## Pictures

Godot 4.8, no paint-over. Shadows are extra work.

| Picture | Triangles | Draw calls | Shadow triangles |
|---|---|---|---|
| `doorstep.png`, morning | 331,000 | 20 | 621,000 |
| `flight.png`, what you see most | 779,000 | 46 | 567,000 |
| `mind-the-goat.png`, closed, late day | 263,000 | 17 | 423,000 |
| `bell-in-cloud.png`, dusk | 119,000 | 22 | 18,000 |
| `sky-and-weather.png`, one place, six skies | 453,000 | 21 | 185,000 |

`seven-black.png` tests the outlines.

## What it costs

One script builds any island from a small text file. The seven rough islands here took under an hour. **Unknown:** time in Blender.

**Shared:** twelve built pieces, sizes in `source/pieces.json`. A model replaces its stand-in once its file exists; hall and tower are not connected yet. Tested with one house.

**Own pieces, the costly part:** Doorstep's stair; Shrug's kilns; Sunday's poles; Ladle's great bell; Halfloaf's mill, hall and towers; Long Breath's lamp; Mind the Goat's stilt houses and bridge.

**Cut in this order:** rain; Halfloaf's upper streets; hanging plants; goats; Ladle's handle bells; one of the two cloud shapes. **Never:** pale edges, outlines, seeds, leaves.

## Budget, **unmeasured** until the owner's PC runs it

- 60 pictures a second at 1920x1080, Compatibility renderer: it runs on older PCs, and this look uses nothing that needs Forward+.
- At most 800,000 triangles, 600,000 more for shadows, 150 draw calls.
- Beyond 1 km, islands use a far version with a third of the triangles.
- Shaping a rock took up to 17 seconds here. Do it once and ship the result.

## Not settled

- **Scale.** `map.json` makes Doorstep almost twice as wide as mine, with the deck along the rim. Levels decides; mine must follow.
- **Nothing drowns.** The story says the cloud swallows islands, but at 120 m it stays below every village. Lower one, or climb higher.
- **Third climb.** Before flight 23 in the design, 24 in levels and my map.
- **Red on red.** The red pennant is weak against Shrug and Mind the Goat. Fight there against the sky, or give the pennant a white edge.
- Whether edges read at speed: a guess from stills.
