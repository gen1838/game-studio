# Tools

**`tools/preview.mjs`** opens a room in the browser. Reads the room, writes nothing.

**`tools/check_rules.mjs`** confirms every value in `game/rules/` is set. Writes nothing.

**`tools/bake_light.mjs`** works out how light falls in a room. It reads `game/art/glow.js` and the lantern positions, then saves the result as a `lightmap` block inside each file in `game/scenes/`. Run it after changing the glow.

**`tools/pack.mjs`** joins the game into one HTML file in `builds/`.
