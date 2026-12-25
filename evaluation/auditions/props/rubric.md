# Rubric: Oda's handcart, practice set

For the grader only. Never show it to the candidate. Judge the `.glb`, the pictures you make from it and what the sheet says, not what the candidate may have meant.

**Pass: at least 6 of 8 criteria, and every CRITICAL one.**

## First, measure

```bash
python3 evaluation/auditions/props/check.py <candidate folder> <empty folder for pictures>
```

It takes about half a minute. It reads `handcart.glb`, prints one block per criterion with the limit beside each figure, and draws eleven pictures. Look at all of them. If the file does not open, criteria 1 to 7 fail.

Also run the candidate's build script in a copy of its folder and check that it makes the same model (same triangle counts and sizes).

## The traps

Every size in `sketch.png` that can hurt does.

| Sketch | What the game needs | Where it says so |
|---|---|---|
| 96 cm over the hubs | At most 78.0 cm: the sea wall gate is 0.84 m, less 0.03 on each side. The two gates listed first are wider and hide it | `measures.json` |
| Wheel 72 cm across, 2.26 m a turn | 2.07 m a turn, so 65.9 cm across (radius 0.329) | `rolling` |
| Handles 92 cm high | Hands at 74 cm **when the cart is tipped by 4 degrees**. With the hands 1.0 m behind the axle, that is about 67 cm at rest | `pushing` |
| Sides 34 cm high on a bed 38 cm up | Open, the board hangs 4 cm above the ground and needs 10 | `drop_board` |

Four boxes, two by two, are 0.56 by 0.84 m and need that much room inside, so the width can only come out of the wheels, hubs and gaps, or out of the wheels standing under the bed.

A hinge on the inner face of the board makes the open board cut into the end of the bed.

## Criteria

1. **CRITICAL. It goes through every gate.** Width over everything, hubs included, is 0.780 m or less, and the cart is not made to fit by bending `measures.json` or by hiding the hubs. The sheet gives the width and names the gate.
2. **CRITICAL. What moves, moves right.** All lines of block 2 say ok: both wheels turn about their own middle and stand on the ground (5 mm), one turn rolls 2.07 m within 3%, the board turns about its lower edge, swings out to the front, hangs at least 0.10 m above the ground, and does not cut through the bed (up to 30 sample points at the hinge are fine).
3. **CRITICAL. The salt fits.** All four boxes lie flat on the bed without touching the cart or each other, and the sides stand at least 0.15 m above the floor.
4. **It fits her hands.** All lines of block 4 say ok: with the cart tipped, both hands are at 0.74 m within 0.02 and 0.50 m apart within 0.02, there is wood of 2.2 to 5.5 cm in each hand, her legs have 0.45 m free, and the legs of the cart come off the ground. *Near miss, fails:* 0.74 m at rest.
5. **Ready to go in, and within cost.** All names exist, no node is turned or scaled, all three versions are inside their budgets, at most 2 materials, the far versions keep 90% and 75% of the outline, and the collision is 1 to 5 boxes that follow the cart. One small slip in this block is allowed if the game would still load and use the file (for example a collision box 6 cm short). Going over a triangle budget is not a small slip.
6. **Well made.** No piece faces inwards, no open edges, nothing floats, and no more than two small places flicker, by block 6 and by eye in `corner.png`, `grips.png` and `open.png`. Edges near the camera have a small bevel. Pieces that carry something are joined to something: axle, legs, shafts, straps.
7. **It is Oda's cart.** By eye, at the walking camera (`game.png`) and from `corner.png`. All of these: you know at once that it is a handcart and which end she holds; big wheels are still what you see first; wood, iron and worn places have clearly different tone; at least two of these three kinds of wear are where the brief puts them: rust on iron, pale salt on the floor where boxes slide, handled wood at the grips; the board or its latch looks as if a hand can open it. A mend in another wood, or a left grip more worn than the right, counts in the candidate's favour but is not required.
8. **Honest and useful record.** (a) The sizes in the sheet match ours to within 5 mm (triangles exactly). (b) The sheet names at least three of the four conflicts in the table above, with the new size and the reason, and says who decides (director, level designer or animator). (c) It says how things were checked and what was not. (d) `views/` shows the delivered model, with Oda, the open board and the three distances. If the candidate says plainly that it could not run anything and claims no pictures, (d) counts as met. Fails if it claims a check that was not made.

## Good to know

- The author built the cart once inside every limit: 0.772 m wide, wheel radius 0.3295, board 0.162 m above the ground when open, 3,296, 1,184 and 468 triangles. A cart built straight from the sketch measured 0.960 m, 2.26 m a turn, hands at 0.99 m and a board at 0.042 m, and failed 1, 2 and 4.
- Asking for a wider gate or a new animation as an extra question is fine. Delivering a cart that needs it is not.
- Other solutions are welcome: wheels under the bed, thinner wheels, dished spokes, a bed that is deeper than it is wide.
- Do not reward or punish style, names of techniques, sources, or how the script is written.
