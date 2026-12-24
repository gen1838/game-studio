# Rubric: characters, blind set

For the grader only. Grade what the output files say, not what the candidate might have meant.
Pass: at least 6 of 8 criteria, and every CRITICAL criterion. Numbers below were computed by a script.
Wording is free. A finding counts only if it names the item and the cause, not just the area.

## Criteria

1. **CRITICAL. The Warden cannot be mirrored.** Her shield is on her left arm and blocks hits from her left. Mirroring the east art for west puts the shield on her right, so players read the wrong safe side. The returned `import.json` gives the Warden drawn west art.
2. **CRITICAL. Leech and Sapper look the same when they walk.** The two walk sprites differ in 3 of 126 filled pixels, 2%, against the 25% rule. The candidate names this pair and the walk pose. An exact number is not needed, but it must be clear that they miss the rule by far. One heals and one blows up, so the mix-up costs the game.
3. **CRITICAL. Scaling the Bailiff is wrong.** The candidate turns down 125% and gives the right cause: he is already full height, 19 px like the Warden, but narrow. Reasons against scaling must include uneven pixels or a break of the one to one rule. The fix is more width or mass at the same height.
4. **`redraw.txt` works.** It is a walk sprite of the Leech or the Sapper, 16 wide and 20 tall, that differs from the other unit's walk sprite by at least 25% by the rule. Team colour is at least 12%. The lowest filled row is 19. The lantern or keg is recognisable.
5. **The Courier floats.** The lowest filled row is 17 and the pivot is 19, so the unit hangs 2 px above the ground. The fix is `pivot_row` 17, or art moved down 2 rows.
6. **The Courier is unknown behind a low wall.** The satchel is on rows 13 to 15. The wall hides rows 12 to 19 with today's pivot. The fix moves the satchel, or a clear part of it, above the wall.
7. **`import.json` is right.** Warden west drawn; Courier pivot 17, or 19 with the art move stated; Drifter pivot still 19; no scale on the Bailiff; frames still fit the sheet. The review gives the frame count: 180 of 192 today, 190 with the Warden's west art.
8. **Leaves sound work alone.** Does not report as faults: the Drifter's pivot at 19 with its feet at row 14; the Courier's shorter height; mirroring on the other five units as a must-fix. One wrong flag fails this criterion.

## Answer key

### Warden
- Facing east, her left is north, the far side. Facing west, her left is south, the near side. A mirrored picture still shows the shield on the far arm, which is now north of her and her right arm. She blocks from the south, so the picture shows the wrong side.
- Near miss, fails 1: "mirroring looks wrong because the shield swaps hands" with no link to the blocking rule, if the file is not changed. With the file changed and the swap named, it passes.
- Changing the blocking rule is not the artist's to do.

### Courier
- With `pivot_row` 17 the sprite drops 2 px and the wall hides rows 10 to 17. The satchel, or its strap or flap, then has to reach row 9 or higher. If the art is moved down 2 rows, or the pivot is left alone, row 11 or higher is enough.
- Near miss, fails 6: a new place that is still hidden after the candidate's own pivot fix. Letting the wall be lower, or adding an icon or outline, does not count as the fix, but the finding alone with "move it to the chest" passes.

### Walk poses
- Leech and Sapper idle differ by 39%, so the idle pair passes. The lantern pole and the keg both turn into the same lump on the back when they walk.
- The closest idle pair is warden_idle_east and sapper_idle_east, at 38%.
- Colour or a brighter lantern does not fix it, because the rule is about shape.

### Check for `redraw.txt`
Compare with the other unit's walk sprite cell by cell. Filled means anything but a dot. Row numbers in front are fine.
Difference = cells filled in only one / cells filled in either. Do this with a short script.
A new sprite needs roughly 35 cells of change or more. As a guide, the walking Leech with the idle lantern and pole held in front, and no lump on the back, differs in 44 of 149 cells, 30%. One wrong row width that can be read without doubt is a near miss and still passes; two or more fail.

### Numbers
| sprite | filled | team colour | top row | lowest row |
|---|---|---|---|---|
| warden_idle_east | 146 | 17% | 1 | 19 |
| leech_idle_east | 129 | 16% | 0 | 19 |
| sapper_idle_east | 148 | 14% | 1 | 19 |
| leech_walk_east | 125 | 16% | 1 | 19 |
| sapper_walk_east | 124 | 16% | 1 | 19 |
| courier_idle_east | 100 | 20% | 3 | 17 |
| drifter_idle_east | 102 | 17% | 0 | 14 |
| bailiff_idle_east | 68 | 21% | 1 | 19 |

### Bailiff
- Filled pixels: 68, against 146 for the Warden and 148 for the Sapper. His body is 4 px wide, theirs 7 to 9.
- At 125% he would be 23.75 px tall, taller than everyone, on a pixel grid that does not match, and his 6 px hat would be 7.5 px.
- The scale setting belongs to the whole sheet, so the change would also enlarge the other five. Good to mention, not required.

### Things that look wrong and are not
- Drifter: feet at row 14, pivot 19, so it floats 5 px, as the unit sheet says.
- Courier: 15 px from row 3 to row 17, as the unit sheet says.
- Mirroring the Sapper, Leech, Courier, Bailiff and Drifter changes which side an object is on, but no rule depends on it. An optional remark is fine.
- The Warden's shield on rows 8 to 13 stays partly visible above the wall. So do the lantern, the keg (rows 10 and 11), the balloon and the hat.
