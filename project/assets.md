# Asset register

| Asset | Source | Method | Permission |
|---|---|---|---|
| Creature, room, moon, door | `game/src/art/view.js` | Drawn in code for this project, after the character in the studio field guide | Made for this project |
| Sound cues | `game/src/audio/cues.js` | Synthesised in code | Made for this project |
| Kitewake: Ilka's reef bells, whole and cracked, two notes each | `kitewake/sound/files/reef_*.ogg` | Synthesised in code, `reef_bell` in `kitewake/sound/make/effects.py` | Made for this project |
| Space Grotesk font | Google Fonts, loaded over the network with a system fallback | Unmodified | SIL Open Font License 1.1 |
| Caladea Regular and Italic (speech and numbers in *Kitewake*'s flight display; not in the game yet, arrives with the brush display) | `kitewake/ui/brush/Caladea-Regular.ttf`, `Caladea-Italic.ttf`, from the Debian package fonts-crosextra-caladea 20200211-2, https://github.com/huertatipografica/Caladea, font version 1.001 | Unmodified | SIL Open Font License 1.1, as stated in both font files themselves (name table, entries 13 and 14); full text beside them in `caladea-licence.txt`, which must ship with the game. Copyright 2012 The Caladea Project Authors |
| Brush strokes, brushed words, bolts and wing (*Kitewake*'s flight display; not in the game yet, arrives with the brush display) | `kitewake/ui/brush/*.png` | Made by our own programs in `project/kitewake/ui/sources/` (brush.py, strokes.py, marks.py, quarrel.py, wing2.py, more.py, lamps.py); the lamps on the mirror are `kitewake/ui/lamps.png`, no outside picture used | Made for this project |
