# How a prop enters Low Tide Road

**File.** One glTF 2.0 binary (`.glb`). Metres, Y up. The end that goes first points to -Z, so Oda stands at +Z. Left is her left, -X.

**Nodes.** No rotation and no scale on any node.

| Name | What it is |
|---|---|
| `handcart` | The root: on the ground, straight below the axle. The cart stands on its wheels and legs, floor level, board closed |
| `wheel_L`, `wheel_R` | The game turns these around their own X |
| `drop_board` | The game turns this around its own X by -180 degrees, so that it swings out over the front and hangs down |
| `grip_L`, `grip_R` | Empty nodes in the middle of each hand |
| `box_1` to `box_4` | Empty nodes in the middle of each salt box, length along Z. The game puts the boxes there |
| `col_1` to `col_5` | Up to five plain boxes, for collision. Together they reach as far out as the cart does, to within 5 cm |

Put the meshes under the node they move with. Each mesh node has a name that ends in `_LOD0`, `_LOD1` or `_LOD2`.

**Budget.** All parts together, triangles: LOD0 3,500, LOD1 1,200 (from 12 m), LOD2 500 (from 30 m). Seen from the side, the front and the walking camera, LOD1 keeps at least 90% of the near outline and LOD2 at least 75%. At most 2 materials. Colour by vertex, or one picture of 1024 by 1024 at most.

**Shape.** Every piece is closed, faces point outwards, and nothing floats or flickers.
