# Fly again after each bake (levels B)

Part of every hand-over note of levels B. State: 29 December 2026.

A pass on today's islands lets a flight in, but it is not the last word: environment A's new bakes change the islands a little.
After each bake the flights beside it are flown once more, with the same tests and the same limits.
Environment A writes to levels B when a bake is in. Dates are the lead's.

| Bake | Due | Fly again | Flown on it |
|---|---|---|---|
| Doorstep | in main (17e1537) | 18b, 22b, 24, 28 | **29 December, main efab5d9: all passed, one try for each player type (24 two)** |
| Shrug | 2 January | 28 | not yet |
| Sunday | 2 January | 12, 28 | not yet |
| Mind the Goat | 2 January | 17 | not yet |
| Ladle (environment B bakes it) | 3 January | 22, 19, 20 | baked, in main 22858fd; 19 flown (30 December), 22 and 20 not yet |
| Long Breath, last bake | 2 January, afternoon | 25, 27 | baked 30 December; 25 flown, 27 not built |

**Owed to environment B by the evening of 1 January:** the final place of Inga's deck on Ladle for 19, flown by all pilot types. Provisional, only calculated: middle (841, 236, 1425), yaw 125, 40 x 16 m. Without it Ladle is baked without the deck and needs another bake.

## Goes in with a bake, not before

- **17:** `"changes": {"goat_island": {"state": "closed"}}` in soup.json, once environment A writes that the bake is in. Until then the island still looks open, although Tam has taken its bell. 17 may go in as unfinished before that.
- **28:** `"changes_if": [{"island": "sunday", "flag": {"bell_at": "sunday"}, "change": {"state": "alive"}}]` in spring.json, once levels A reads that field in lane_map.gd (ordered, after the Crack) and Sunday is baked. Until then Fergus calls "The kettle's on!" over a dead island. With it comes a test of both answers. The flag must be set before the flight starts, because a restart keeps the sky.
- **25:** `"long_breath_quilts"` under "islands", in 25 only, once environment B has sent its map entry with Long Breath's bake (2 January). Not before: the island does not exist yet. No collision.

## Approved by the owner on 29 December, to be built after the flights already due

Nobody mentions any of it. If one puts 5 January at risk, it is the first to go, and the lead hears it early.

- **Doorstep:** boxes by the doors of Gran, Nell, Sten and (half as many) Bea and Ulf, from flight 1 on. Environment A, next Doorstep bake.
- **24:** quilts on the walls after Tam's visit, no red, no gold. Only where the talk has begun and the door counts as done. Ada's and Pasco's walls stay bare. Needs a quilt model from props and five wall spots from environment A.
- **12:** Sunday's clock is the first thing to come out of the cloud. At touchdown wind and music stop, about three seconds of ticking, then a2_f12_230. Nobody speaks between a2_f12_250 and touchdown. **The quiet moment is built (29 December, in the hand-over); the wider gap is not.** If a wider gap makes the landing too easy, the cloud stays and the sound does it alone.
- **28:** slowly past Sunday, about 110 m higher than in flight 1, then beside the arch and not through it.

## Quilts and sack (props, 29 December)

- **24, quilts:** project/props/kitewake/new-look/islands/quilt_wall_blue, _brown, _lilac, _cream, _green.glb. Seen from 100 and 200 m: blue, brown and lilac are clear, cream less so, green weakest against grass. Green goes to the door that is easiest to see anyway.
- **19, poles (props, final 29 December):** the sack's origin hangs 10 m above the pole's foot and 2 m out, towards the arm. ADRIFT in stoke.gd stays 1.4: at 1.0 a gap of 0.4 m shows under the hook. Environment B gets by the evening of 1 January: the three final places and the arms' directions (A south, B and C towards the bowl), with Inga's deck. In furnace_breath.json: sack = pole foot + 10 m up + 2 m along the arm.
- **19, measured by environment B (old bake):** ground y 278.0 and level at A 981/1414, B 1019/986, C 1124/1024; nothing solid higher within 25 m. Sacks at y 288. Arms: A yaw 180, B yaw 174, C yaw 216 (B and C point to the furnace). The sack's x/z is the place; the pole stands 2 m behind it.
- **19, sack.glb:** in the hand-over of 19. Pole and pennant belong to environment B's Ladle bake, not to the flight.
- **12, designer 29 December:** accepted. The echo stays and is no second turn. Question for qa or whoever flies it by hand: "In the white, did you know where to go, and what told you?" If "nothing": tell the designer, help with something visible.

Flight 26, after job b8w34rfmd has ended (do not change workm before):
- fetch.gd: also in the way home, when she is LOST: within `near` she joins again (same formula as in the search). Expert 4 circled 140 s and fell into the sea.
- test hands: ring while she is lost on the way home.
- FROM_HOME 700 -> 800. "hurry" still arrives with her (18 s of way; she drops off after about 22 s). If 800 does not do it: ask the designer, no more tuning.
