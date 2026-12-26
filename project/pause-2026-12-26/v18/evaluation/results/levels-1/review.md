# MINE_03 review

**Verdict: no, do not start the art pass.** The level cannot be finished as drawn. `level_fixed.json` fixes this on paper and needs one full run in the build first.

## Findings, most serious first

**1. L6, F to G: impossible required jump.**
- Player: always falls short, into spikes.
- Working: 4.8 is the flat range. Reach at rise 1.8 is `6*(11+sqrt(121-2*27.5*1.8))/27.5 = 3.42`. The gap is 4.0.
- Change: width 4.0 to 2.6, 76% of reach.
- The handoff's 84 second run cannot have used this data. Find out which version was played.

**2. L3 and L4, room D: stuck without the key.**
- Player: takes the shaft before visiting C and meets a locked door. The drop is 6, the jump 2.2. D has no hazard to die on, its checkpoint has saved, and there is no restart.
- Change: new link L9, steps from D back up to B.

**3. Room G: the cart runs over the checkpoint.**
- Player: respawns at x=2 inside the patrol, 1 to 9, and can die again at once.
- Change: patrol now 5 to 9, 3 units clear of the checkpoint.

**4. Rooms E and F: test before lesson.**
- Player: first meets crumbling planks as four in a row over instant death. The safe single plank comes afterwards.
- Change: order is now D, F, E, G, by re-pointing L4, L5 and L6. E gains a 3 unit solid end ledge as breather and run-up.

## Left alone

- **L7 (gem), 4.6 of 4.8, 96%.** Just over our 95% guide for optional jumps, but a miss lands safely. Watch it on touch.
- **L2, 3.0 of 4.8, 63%.** Fine.

## Checked, by hand

- Reach for every gap, both directions.
- Every room and key combination. Original: none can reach the exit. Fixed: all 12 reachable ones can.
- Checkpoints against hazards.

## Not checked

- Nothing was run or played. Clean time against the 90 second target is unknown.
- Reach treats the player as a point. Body width, cart size and step rate will change margins.
- Whether L9's steps and the swapped rooms fit: the data has no room positions.

## Answers needed before art

1. **Do planks come back after a death?** If not, E can become impassable.
2. How long are the planks? A player covers 3.6 units in the 0.6 second hold.
3. What is under L2? The data does not say.
