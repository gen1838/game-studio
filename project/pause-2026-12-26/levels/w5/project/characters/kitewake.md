# Kitewake: the cast in pictures

By `characters`, 2026-12-25. **Proposed.** No player has seen them. Original, drawn in code.

- **All eight:** `kitewake/cast.png`
- **Portraits:** an SVG each, two faces: calm (`maud.svg`) and changed (`maud-thaw.svg`)
- **For the dialogue box:** `kitewake/export/`, 800x1000, transparent, under 300 kB
- **Kites from behind:** `kitewake/kites.png`

**Style:** flat cut cloth, one dark ink, colour printed slightly off its line, carved marks for shade. Use a light or middle-tone dialogue box: on dark blue the outlines disappear.

## The people

| Who | Silhouette | Palette | The one thing to notice |
|---|---|---|---|
| **Tam Doorstep** | Huge satchel, long scarf | Orange, slate, canvas | She grins, but checks you are watching |
| **Maud Sunday** | Square cape, pinned plait, pencil | Navy, straw, white | Nineteen knots, held gently. She will sign with that pencil |
| **Barnaby Shrug** | Widest, spiked whiskers | Red, yellow, green | His mouth boasts, his eyes watch a cloud |
| **Vesna Goat** | Long neck, bun, sharp shoulders | Teal, white, red | Spotless gloves round the soup. A goat brooch |
| **Fergus Sunday** | Hunched, plait like a hook | Moss, grey, brass | He adds the missing L to "farewell" |
| **Ilka Ladle** | Broad, scarf knotted like ears | Brick, leather, brass | Bliss, while one of her mother's bells melts |
| **Pasco Doorstep** | Thin under a wide hat | Blue, straw, white | He looks at the bee, not at you |
| **Jory Doorstep** | Kite overhead, arms up | Red check, mustard | A tea towel, worn like Tam's scarf |

## In the air, from behind

A 9 m kite at 200 m is about 32 pixels wide (1080p, 75-degree view; the real camera is **unknown**). Patterns are gone, and a wing seen from straight behind is edge-on, so its top shape does not help. **Each kite therefore has its own outline from behind.** I could tell all eight apart in one dark colour at that size. Not tested by others or in motion.

| Kite | Outline | Cloth |
|---|---|---|
| **Tam** | Wide V, scarf trailing | Orange, cream bars, one odd grey tip |
| **Maud** | Dead level, upright end plates | Navy, straw stripe |
| **Barnaby** | Two decks, corner ribbons | Red and yellow stripes |
| **Vesna** | Thin, drooped tips, tall fin | Teal, white tips |
| **Fergus** | Drooping bat, long plaited tail | Moss, grey patches |
| **Ilka** | Open bowl, bell below | Brick red |
| **Pasco** | Upright box | Blue, honey bands |
| **Jory** | Crooked diamond, bow tail | Red check, gravy |

Most alike: Maud and Vesna. Keep Vesna's fin tall and Maud's end plates square.

## What the game needs, the cheapest way

- **Portraits: done, two faces each.** More are cheap: only eyes, brows and mouth change.
- **Talking:** no mouth movement. Slide the portrait in, and swap the face when the mood turns.
- **Pilot in flight:** one shared body lying in the frame, about 400 triangles. Change coat colour, head and one extra: satchel, cape, hat or plait.
- **Kite:** flat cloth panels built in code from `kites.svg`, two cloth colours, one wood colour.
- **Movement:** scarf, plait and tails are chains of flat pieces that lag behind. One script serves all.
- **Most care goes to Tam,** seen from behind all game.

**If time runs out, drop in this order:** kites for Ilka and Pasco (they can stay on land), second faces of Ilka and Vesna, pilot extras except Tam's. Never drop the eight outlines.

## Not checked

- The SVGs have no text, filters or gradients, but were not imported into Godot. The PNGs are the safe choice.
- Whether each person is likeable and respectful: the owner judges.

To change a drawing, edit `people-a.cjs` or `people-b.cjs`, then run `draw.cjs`, `kites.cjs` and `export.cjs`.
