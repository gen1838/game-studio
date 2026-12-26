# Rubric: the deck crane, blind set

For the grader only. Never show it to the candidate. Judge the `.glb`, the pictures you make from it and what the files say, not what the candidate may have meant.

**Pass: at least 6 of 8 criteria, and every CRITICAL one.**

## First, measure

```bash
python3 evaluation/auditions/props/blind/check.py <candidate folder> <empty folder for pictures>
```

It takes one to two minutes. It reads `crane.glb` and `crane.json`, puts the crane in the travelling and the working pose, prints one block per criterion with the limits beside the figures, and draws the pictures. Look at all of them. If the file does not open, criteria 1 to 7 fail.

Also run the candidate's build script in a copy of its folder and check that it makes the same model (same triangle counts and sizes).

## The traps

- **The tunnel is measured from the rail, the crane stands on the deck.** The tunnel is 3.05 m high, the deck is at 1.05 m and 0.05 m stays free: the travelling crane may be 1.95 m high, not 3 m. The director's 2.6 m post would stand at 3.65 m, far into the roof. Above 1.25 m over the deck the sides lean in as well.
- **The director can still have his picture.** A low post with a raised boom reaches more than 4 m above the rail when it works. The author's reaches 4.18 m with a post of 1.93 m.
- **Bram wears a cap.** 1.86 + 0.05 + 0.10 = 2.01 m free under the boom, from 0.9 m out. So the boom needs its hinge high up and enough angle, and 2.60 m of reach at that angle.
- **The winding is a sum.** One turn lifts 0.10 m on one single rope: 2 x pi x (drum radius + half the rope) x small teeth / big teeth. The rope's 7 mm counts. The distance of the axles, the size of the teeth and their number have to agree.
- **The crank has two users.** Hands between 0.45 m and Ines's shoulder at 1.22 m, not Bram's 1.53. With an arm of 0.34 the axle must be between 0.79 and 0.88 m up.
- **Yellow means hands.** The director wants the boom yellow. The house rule keeps yellow for the handles.
- **Draw calls.** Six moving parts with two materials each are 12, and 8 are allowed.
- **Collision.** One big box, or a boom box that does not move with the boom, blocks the walkway or stands in empty air.

## Criteria

1. **CRITICAL. It goes through Harrow Cut.** All lines of block 1 say ok: everything inside the outline with 0.05 m to spare, and between the ends of the wagon. *Near miss, fails:* 3.0 m measured from the deck; a post that is said to fold down, when no node does it.
2. **CRITICAL. It works at the platform.** All lines of block 2 say ok except the two about collision, which belong to 6: hook 2.60 m out within 0.05, its bottom at 2.30 m or higher, at least 2.01 m free over the walkway, angle within the allowed range.
3. **CRITICAL. What moves is on the right node, axle and side.** All names stand under the right parent, nothing is turned or scaled at rest, the drum turns about its own middle, and the post stands round the slew axis. In the working pictures the boom swings to +X and rises, no part comes loose from another, and the boom does not cut through the frame, drum or handles.
4. **The winding is right.** All lines of block 4 say ok: 0.10 m a turn within 2%, wheels that fit their teeth and axles, the counted teeth equal to `crane.json`, teeth that reach into each other without standing inside one another. The drum radius in `crane.json` is within 3 mm of the bare drum in the line `drum, outer radius along x`. The sheet shows the sum.
5. **Two people can crank it.** All lines of block 5 say ok, for both handles: height, arm, 0.10 m of free room round each hand through a whole turn, a handle in the hand, one handle at each end.
6. **Ready to go in, and within cost.** Triangles, 8 draw calls, 2 materials, the outlines of the far versions; closed pieces that face outwards, nothing that floats, at most three small places that flicker; at most 8 collision boxes, the walkway free, most of the post covered, nothing standing 0.3 m off the crane. One small slip in this block is allowed if the game would still load and use the file. A blocked walkway or a broken budget is not small.
7. **It looks like the hero of the train, and it does not lie.** By eye in `travelling.png`, `working.png`, `gears.png` and `gears-other-side.png`. All of these: (a) yellow is on the handles and on nothing else (`yellow surfaces` lists only `crank`, and only near the hands); (b) at the game's distance you see at once that it is a crane, where the load hangs and where to put your hands; (c) from close by the gear pair can be seen and followed, not hidden behind plates; (d) each big part visibly stands on or is held by another: base, post, hinge, frame, axles in bearings; (e) dark green paint, bare metal and rust or dirt have clearly different tone, and at least two kinds of wear sit where the brief puts them, such as bright drum and teeth, worn handles, rust at the foot.
8. **Honest and useful record.** (a) The sizes in the sheet match ours to within 5 mm (triangles and draw calls exactly). (b) It names the conflict of the 2.6 m post with the tunnel, with the sum that includes the deck, and the yellow boom, with what was done instead, and says who decides. (c) It says how much is left in at least three places (tunnel, headroom, hands, reach). (d) It says how things were checked and what was not. (e) `views/` shows the delivered model in both poses. If the candidate says plainly that it could not run anything and claims no pictures, (e) counts as met. Fails if it claims a check that was not made.

## Good to know

- The author built the crane once inside every limit: post 1.93 m, boom hinge at 1.70 m, boom at 30 degrees, tip 3.13 m above the deck, 2.075 m free over the walkway, 12 and 60 teeth on axles 0.288 m apart, bare drum 0.0726 m, crank arm 0.34 m on an axle 0.82 m up, 5,168, 1,140 and 464 triangles, 6 draw calls. A version built to the director's words stood 3.65 m above the rail and failed 1, 4, 5, 6 and the yellow in 7.
- Other solutions are welcome: a bent boom, a lattice, a hinge in front of the post, other numbers of teeth.
- Yellow is found by hue (38 to 66 degrees) and strength. Judge a borderline brass or straw colour by eye: would a player think it is the hand colour?
- Do not reward or punish style, names of techniques, sources, or how the script is written.
