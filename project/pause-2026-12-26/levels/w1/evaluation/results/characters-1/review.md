# Brinefall units: not ready to sign off

I can't sign the set off tonight. When they walk, the healer and the bomber are the same shape, and the Warden's shield
is on the wrong side when she faces west. You are right that the Bailiff looks weak, but he needs a wider drawing, not
125% (point 5).

## What to change, most important first

**1. The walking Leech looks like the walking Sapper.** A player could move a friend next to a bomb expecting a heal.
- Evidence: `leech_walk_east` and `sapper_walk_east` differ in 3 pixels of 126, or 2%. The rule is 25%. The only
  differences are in rows 5 and 10. The Leech has lost its pole, and its lantern has become a pack on its back.
- Change: use `redraw.txt`. The pole and lantern are back in front, as in the idle, and the legs are untouched. The pair
  now differs in 42 pixels of 150, or 28%. Team colour is 21 of 134, or 16%. The other Leech walk frames need the same
  change.

**2. The Warden's shield is on the wrong side when she faces west.** She blocks hits from her left. Facing west, that is
the south side, nearest the player. The mirrored east art puts the shield on the north side, so players would attack or
defend the wrong tile.
- Change: draw her west frames, with the whole shield in front of her body on the near arm. `import.json` now expects
  them. **Those 10 frames do not exist yet, so the file can't go in before they do.**
- Room: the sheet holds 192 frames. We use 180 now and 190 with these. No other unit can have its own west art, and
  none needs it.

**3. Behind a low wall, the Sapper and the Courier lose what they are known by.** The wall hides the ground line and
7 rows above it.
- Sapper idle: the wall hides rows 12 to 19. Only 8 of the keg's 46 pixels show. Change: carry the keg on the back, as
  in the walk. Use rows 1 to 10 of `sapper_walk_east`, then idle rows 11 to 19 moved 1 px right. The whole keg shows,
  and the nearest idle shape, the Warden, still differs by 31%.
- Courier: with the feet placed correctly (point 4), the wall hides rows 10 to 17. The satchel is in rows 13 to 15, so
  none of it shows. Change: hold it against the chest, columns 11 to 14, rows 6 to 9, and fill the hip back in as body.
  **Your decision:** the unit sheet says "at the hip", so this changes the sheet.

**4. The Courier hovers.** The feet are in row 17, but row 19 is placed on the ground, which leaves a 2 px gap.
- Change: `pivot_row` 17. Done in `import.json`.

**5. The Bailiff is thin, not short.** He is 19 px tall, the same as the Warden, Leech and Sapper. His body is only 4 px
wide and he fills 68 pixels. The others fill 100 to 148.
- Why not 125%: he would be 23.75 px tall, with pixels of a different size from everyone else's, which breaks drawing
  rule 4. He would still be the thinnest. I left the scale at 1.
- Change: redraw him at the same height, with a wide brim under the crown, broad shoulders and a long flared coat:

| rows | columns filled | part |
|---|---|---|
| 1-2 | 5-10 | crown |
| 3 | 1-14 | brim |
| 4-5 | 6-9 | head |
| 6 | 4-11 | shoulders, team colour |
| 7-8 | 2-13 | shoulders, team colour |
| 9-11 | 5-10 | waist, team colour in 6-9 |
| 12 | 4-11 | coat |
| 13-14 | 3-12 | coat |
| 15-17 | 2-13 | coat |
| 18 | 5-6, 9-10 | legs |
| 19 | 4-6, 9-11 | feet |

That fills 158 pixels. His nearest idle shape is the Warden, at 34% different.

## What I would leave alone

- **The Courier's size.** 15 px is right for the youngest.
- **The Drifter's `pivot_row` of 19.** Its feet are in row 14, which gives the 5 px float on the sheet.
- **Mirrored west art for the other five.** No rule depends on which hand they use.
- **The idle shapes as a set.** All 15 pairs pass. The closest, Warden and Sapper, differ by 38%.
- **Team colour.** Every sprite passes. The lowest is the Sapper idle at 14%.

## Before sign-off

- Still to draw: the other Leech walk frames, 10 Warden west frames, and the Sapper, Courier and Bailiff changes in
  every direction.
- I was given eight sprites, all facing east. I have not seen any north or south art, or a walk for the other four units.
- I read the sprites as text and counted by hand. Nothing has been run in the game. Someone should look at the set at
  play size, including behind a wall.
