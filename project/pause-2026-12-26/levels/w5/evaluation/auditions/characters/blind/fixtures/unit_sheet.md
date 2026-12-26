# Brinefall: unit sheet

A turn-based tactics game on the roofs of a flooded town. Six kinds of unit, two teams, up to 14 units on the board.
The board is seen from the south, tilted down. One tile is 16 px wide. Sprites are drawn one to one, so one sprite
pixel is one screen pixel before the whole picture is scaled up for the display.

| unit | role | known by | height, top of head or hat to ground |
|---|---|---|---|
| Warden | guards a line | wide shield | 19 px |
| Leech | heals friends beside it | lantern on a pole | 19 px, 20 with the lantern |
| Sapper | blows up everything beside it | powder keg | 19 px |
| Courier | carries keys and orders | satchel at the hip | 15 px, the youngest of them |
| Drifter | crosses gaps | gas balloon | 15 px, and floats 5 px above the ground |
| Bailiff | captures units | flat-brimmed hat | 19 px |

## Drawing rules
1. Players tell units apart by shape. Colour only says which team. In any one pose, two units differ in at least 25%
   of their shape: count the pixels filled in just one of the two, and divide by the pixels filled in either.
2. Team colour covers at least 12% of a sprite's filled pixels.
3. A unit behind a low wall still shows the thing it is known by. The wall covers the ground line and the 7 rows
   above it.
4. Pixels stay square and equal on the whole board.

## Import
- `pivot_row` is the sprite row that is placed on the ground line of the tile.
- `drawn` lists the directions with their own art. `west` is `drawn` or `mirror_east`.
- Every unit has the same number of frames for each drawn direction. The sheet holds 16 frames across and 12 down.

## Rules that touch the art
- The Warden carries her shield on her left arm. She blocks every hit that comes from the tile on her left, whichever
  way she faces. In the east art the shield is on her far arm, and its front half shows past her chest.
- The Leech and the Sapper are the only units that act on all four tiles around them.
