# New look, flight 1: kite-02552afcb6cf

Checked 28 December 2026 by qa. Compared with the owner's build kite-ed9416344001 (1512f07).

## Verdict: YES, the owner can get it

Flight 1 can be played from start to landing, F2 worked at every moment tried, and nothing found stops him judging the look. Tell him about finding 1. The Windows program itself was not run (see NOT_RUN).

## Findings, heaviest first

1. **MEDIUM. The view jumps when leaving the small cloud before Doorstep.** Between one frame and the next (1/60 s) the whole cloud sea and the outline of Doorstep appear; before that there is only flat haze. Place: about (-17, 209, 451). The owner's build has the same step, but it is faint there. In the new look it is plain, because the cloud sea has more contrast. Average change of the picture in that frame 3.2, median frame 0.3; in the owner's build the same frame is not among the ten largest changes. It is on the ordinary way, at the first sight of the island he is to judge. Filmed once in each build on the same path, from a staged start at z 1050; seen again in a second film of the new look. Cause not established. Picture: `cloud_exit_pop_new_above_owner_below.jpg`.
2. **LOW to MEDIUM. Barnaby is a little harder to see far away.** The dark lines on his wing are thinner, so at 150 m the wing is a pale band with dark dots instead of one dark stroke, and there are now white clouds behind him. Contrast at 300 m, F2 new against old in the same build, 8 directions: 0.15 to 0.26 against 0.20 to 0.30, lower in all 8. He covers more pixels (54 to 58 against 24 to 35), so he does not vanish. At 60 m there is no clear loss against the sky, some in front of islands. His name and bell rings read as well as before. Picture: `rival_150m_enlarged_new_left_old_right.jpg`.
3. **LOW, a matter of taste for the owner. Rock close up is soft and smeared, above all in shade.** From a distance it looks good; within about 20 m it looks blurred beside the sharp people and houses. On steep ledges the grass ends in hard-edged patches. Picture: `walls.jpg`.
4. **LOW. Visible rock and solid rock differ in a few more places than in the old look.** Rays at Doorstep: 4 spots from above and 23 of 7200 from outside are worse by more than 2 m, 4 and 12 are better. Largest: about (-39, 150, -33), near the deck, where the solid part stands up to 37 m in front of the visible one, and (-122, 165, -65), where the visible rock stands 11 m in front of the solid one. I did not fly to these two exact spots. This compares the two looks inside the new build, not with the owner's build.

## What passed

| Check | Result |
|---|---|
| Build ID of the source and of the Windows file | PASS, both kite-02552afcb6cf |
| Whole flight 1, new look | PASS, 4 of 4 won and landed: good mouse 136.2 s, clumsy mouse 141.2 s, very clumsy mouse 151.7 s, keyboard 148.6 s |
| Same good mouse hand in the owner's build | 136.4 s, so play is the same (1 run each) |
| Loss in the cloud sea, then restart with R | PASS, 1 run, lessons begin again |
| F2 there and back | PASS at title, start, cloud sea, down, after the loss, after the restart, pause, settings, race, warm air, small cloud, Doorstep ahead, final approach, landed, talk, harbour. The game never changed state through it |
| Kite against rock and roofs | PASS, 4 of 4 touches stopped the kite, took hull and let it fly on; no passing through |
| Holes | None seen in the pictures from outside. From inside the rock, a place I was put in and did not fly into, one sees through it in both looks |
| Flicker | PASS, less than in the old look (270 against 437 flickering pixels a frame at 480x270) |
| Words, plates, lessons, seeds of the warm air | PASS, as readable as before |
| Loading cover at 10 frames a second | PASS, covers everything, bar moves |
| Data of the owner's Windows file in the Linux engine, real mouse and keys | PASS: title, flight, F2, pause, harbour, second start; "Leave the game" and closing the window in flight both end with code 0 |
| Errors in the logs I searched | None |

## Load

| | New look | Owner's build |
|---|---|---|
| Most draws in a whole flight | 276 (293 over four flights) | 366 |
| Most triangles in a whole flight | 1,311,822 | 2,255,664 |
| Most draws round Doorstep, 36 staged views | 249 | 330 |
| Most triangles round Doorstep, 36 staged views | 1,349,815 | 1,474,235 |

Lighter than the owner's build everywhere measured. This says nothing about the cost of the new shaders and the full-screen pass on a graphics card.

## NOT_RUN

- The Windows program on Windows, and any real graphics card: smoothness, and a possible stutter at the first F2.
- Real hands, and sound (only a silent sound driver here).
- Gamepad, largest text, other window shapes, full screen.
- Losing by Barnaby landing first; "Start this flight again" from the pause menu.
- The two spots in finding 4, and the ray check against the owner's build.
- Barnaby at 60 m in three directions: my meter gave no value.
- Other flights and islands, as agreed.

Everything ran in software drawing. Scripts: `sessions/60` to `66`. Pictures: `evidence/new-look/`.
Lessons used: qa-001 (kept playing after the list was done; finding 1 came from that), qa-002 (build ID matched, number of runs stated).
