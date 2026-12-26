# How a prop enters Nine Sidings

**File.** One glTF 2.0 binary (`.glb`). Metres, Y up. The wagon runs along Z, engine end at -Z. The platform is on the +X side.

**Nodes.** No rotation and no scale on any node at rest. The rest pose is the travelling pose.

| Name | Under | What it is |
|---|---|---|
| `crane` | | The root: on the deck, in the middle of the post. What never moves is here |
| `slew` | `crane` | Everything that swings round. The game turns it around its own Y |
| `boom` | `slew` | Level at rest, tip towards +Z. The game turns it around its own X, and minus lifts the tip |
| `tip` | `boom` | Empty: where the rope leaves the boom, straight down to the hook |
| `drum` | `slew` | Drum and big gear wheel. The game turns it around its own X |
| `crank` | `slew` | Crank shaft, small gear wheel and both handles. The game turns it around its own X |
| `grip_1`, `grip_2` | `crank` | Empty: the middle of each hand |
| `hook` | `crane` | Its origin is where the rope holds it. The game keeps it straight below `tip`, upright |
| `col_...` | the part it moves with | Plain boxes for collision, 8 at most. The crew bump into the crane, and walk where there is room to walk. No box reaches more than 0.3 m past the crane itself |

The game draws the rope. Each mesh node has a name that ends in `_LOD0`, `_LOD1` or `_LOD2`.

**Budget.** All parts together, triangles: LOD0 8,000, LOD1 2,500 (from 15 m), LOD2 600 (from 40 m). Seen from the side, the front and the game's distance, LOD1 keeps at least 90% of the near outline and LOD2 at least 75%. At most 2 materials. LOD0 at most 8 draw calls: each material on each moving part is one. Colour by vertex, or one picture of 1024 by 1024 at most.

**Shape.** Every piece is closed, faces point outwards, and nothing floats or flickers. The teeth of both gear wheels are modelled on LOD0.

**`crane.json`**, beside the model: `{"small_wheel_teeth": n, "big_wheel_teeth": n, "drum_radius": metres, "working_boom": degrees}`. The drum radius is that of the bare drum, without rope.
