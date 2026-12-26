# Flights 1 to 3: independent check

By `qa`, 2026-12-25. **Part 1** is commit ec2b672, build `kite-a885a62bd590`. Part 2, below, is a newer commit; do not mix them.

**How it was played.** A packed copy of the commit, software drawing, 60 steps a second, no sound. Real key, mouse and gamepad events, but the script reads positions in order to steer: these are simulated players who know the way, mostly **one run each**. No person played. Evidence is under `tests/kitewake/evidence/`; the scripts are in `tests/kitewake/sessions/`. Repeat one with `tests/kitewake/play.sh <session> 1280x720 <save name>`.

## 1. Promises

| Promise | Result | Observed | Evidence |
|---|---|---|---|
| Title leads into flight 1; "Fly on" after a win | PASS | Also after closing and starting again | `01_title/title.png`, `03_flights2and3/title_with_save.png` |
| Flight 1 can be finished: dive, climb once, land | PASS | Mouse 92 s, gamepad 86 s. Lines in order | `02_flight1_mouse/log.txt`, `12_pad_1080/log.txt` |
| Flight 1 lasts 4 minutes | FAIL | About 1.5 minutes. The levels file already says so | same |
| Barnaby goes round the cloud, always | FAIL | He enters it for about 1.5 s in the runs where he was followed | `02_flight1_mouse/log.txt` at 73.8, `12_pad_1080/log.txt` at 74.6 |
| Land below 22 m/s, or go round | PASS | Too fast: skids over, "Too fast, love! Wings out!"; landed at 21 | `09_landing/log.txt` |
| A fall brings you back within 3 s | PASS | About 2.5 s, flights 1 and 2 | `08_break_flight1/log.txt`, `18_flight2_badly/log.txt` |
| Flight 1 says who won | FAIL | Wrong after being brought back: fault 5 | `20_odds/log.txt` |
| Talks: order, back, skip, letter | PASS | All five talks read to the end, plus the letter | `02_.../talk1_*.png`, `03_.../talk2*_*.png`, `03_.../talk3a_*.png`, `19_fight_pictures_1080/talk3b_*.png` |
| Flight 2 can be finished; honey is delivered | PASS | Keys 98 s; gamepad too | `03_flights2and3/log.txt`, `12_pad_1080/log.txt` |
| Too fast spills the honey, and you may try again | PASS | Tam's line, "Spread your wings to brake", "The bees say have another go." | `18_flight2_badly/log.txt` at 122 to 127 |
| Flight 2 teaches warm air | FAIL | Holding the nose up passes the first two steps in 23 s without one circle | `18_flight2_badly/log.txt` at 2 to 42 |
| Flight 3: pennant and whistle, then bolts; first volley wide | PASS | Also when nobody touches the controls | `10_lose_three/log.txt`, `16_pause_in_fight/log.txt` |
| "Whistle first" binds both | FAIL | You can shoot him before any whistle: fault 3 | `19_fight_pictures_1080/he_is_hit_1.png` |
| Flight 3 teaches "climb, whistle, slip and dive, follow" | FAIL | One good opening ends it, or it drags: faults 1 and 2 | `07_fight_sensible/log.txt`, `05_fight_design/log.txt` |
| He stays open 4 s after passing | FAIL | The game sets 16 s | `16_pause_in_fight/log.txt` at 39.45 |
| Gentle offered after two losses, can be refused | PASS | Accepted: fight won. Refused: not asked again after the third loss. Also works in the pause menu | `10_lose_three/offer.png`, `11_gentle_yes/log.txt`, `21_places/pause_gentle.png` |
| Lane book after flight 3 still has no names | PASS | Five empty lines | `19_fight_pictures_1080/book.png` |
| Gamepad for everything | PASS | Menus, flights 1 and 2, a slip and shots. Right button pictures. The pad fight ended unwon by time | `12_pad_1080/`, `22_pad_fight/` |
| Pause anywhere | PASS | Whistle, volley, slip, stall: nothing moved for 3 s | `16_pause_in_fight/log.txt` |
| Quick restarts, lost focus | PASS | 12 restarts and 12 pauses in a row | `08_break_flight1/log.txt` |
| Resize | PASS | 640x360, 800x600, 1024x768, 1900x700, 720x1000: title, talk, flight 3 and pause usable | `14_resize/` |
| Readable at 1280x720 and 1920x1080 | PASS | At normal text size, by eye | `13_settings/`, `12_pad_1080/` |
| Readable at the largest text | FAIL | Fault 7 | `15_large_text/hint_and_line.png` |
| "Less motion" removes motion | NOT_RUN | It is saved and the game plays with it; still pictures cannot show motion | `15_large_text/log.txt` |
| Damaged, empty or newer save | PASS | Clear words, copy kept, older one used; the newer file unchanged | `17_saves_cut/title.png`, `17_saves_newer/title.png` |
| No engine errors | PASS | One warning each flight: "Kite tam: part pilot is missing". Tam is drawn all the same | every `console.txt` |
| Spelling | PASS | No mistake found in what was shown | all of the above |
| Tam looks as approved | PASS | Curls, headband, teal jacket, satchel, one long scarf. Seen from behind only | `21_places/near_shrug_houses.png` |
| Tam's kite as approved ("She hangs below the wing") | PASS | Cream wing, orange tips, patches, two ribbons. She hangs upright, not stretched back as in the picture | `21_places/near_hill.png` |
| Harbour house as approved | PASS | Thatch, ropes, stones, blue shutters, balcony. Seen from one side only | `21_places/near_houses.png` |
| Portraits as approved | FAIL | Right people, but cut: fault 6 | `12_pad_1080/p1_talk.png` |
| Barnaby in the air as approved | BLOCKED | Only a stand-in body exists | `19_fight_pictures_1080/step0_1.png` |
| `logic.md`: warm air stands over sunlit rock | FAIL | First column of flight 2 rises from open cloud (its break 1) | `21_places/near_first_air.png` |
| `logic.md`: 212 steps, copper on Doorstep only, other breaks | NOT_RUN | Needs measuring or a closer flight | |

## 2. Faults, worst first for a first-time player

1. **Flight 3 can be over before it has taught anything.** After the first slip, one burst takes Barnaby from about 90 to 0 in roughly a second. Won in 44 s in two sessions; "Bring Barnaby down" shows for under a second and lines 230 to 270 are never heard. After he has fallen he still says "Next one's real. Be elsewhere."
   *Repeat:* hold fire at the start, slip at the whistle, turn after him and fire. `07_fight_sensible/log.txt`, `19_fight_pictures_1080/log.txt` at 33 to 42.
2. **Or it does not end.** Three clumsy plans (circle in warm air; slip, dive, follow; always chase) had not won after 400 to 420 s. In one he sat at 17 of 150. "Don't look at my pennant!" came 12 times. My pilots are crude, so a person must confirm it.
   *Repeat:* sessions 03, 05, 06.
3. **You can shoot Barnaby from the first second.** He loses 40 to 60 of 150 while saying "First one's wide. I'm a gentleman.", having just agreed "Whistle first". His hurt lines are spent before the lesson.
   *Repeat:* fly straight from the start and hold fire. `19_fight_pictures_1080/he_is_hit_1.png`.
4. **Flight 1 leaves a lost player alone.** Miss the deck and you fly about 2 km of empty sky; nothing points back. Then you are moved to a checkpoint without a word. Going east took 58 s until that.
   *Repeat:* touch nothing. `08_break_flight1/nohands_4.png`, `far_east.png`.
5. **"Tam won! I saw it!" after Barnaby has landed and said "After me!"** It happens when you were brought back in between.
   *Repeat:* touch nothing until you are brought back, then land. `20_odds/log.txt` at 138 and 185.
6. **Faces are cut.** Beside lines in the air you see hair and eyes, no mouth, for everybody, at normal text size. In talks Barnaby's arms, Jory's elbow and Tam's scarf end in straight vertical cuts.
   *Repeat:* start flight 1. `19_fight_pictures_1080/he_is_hit_2.png`, `12_pad_1080/p1_talk.png`.
7. **Largest text breaks the most important hint.** "Red pennant," reads "Red pennan"; the box is seven lines tall.
   *Repeat:* Settings, Seeing, Text size, largest; fly flight 3 to the first volley. `15_large_text/hint_and_line.png`.
8. **Words cover Tam.** Goal and hint boxes lie over her legs, sometimes all of her. `03_flights2and3/f2_start.png`, `01_title/after_enter_6s.png`.
9. **The hint to shoot has no words,** only a mouse picture, for over a minute. `03_flights2and3/f3_10.png` to `f3_17.png`.
10. **Houses on Shrug hang from the cliff** on stumps and thin points that end in the air. Flight 1 leads past them. `21_places/near_shrug_wheels.png`, `near_shrug_houses.png`.
11. **One black flash:** the first picture of each flight or restart has a black horizon. `04_first_frames/restart_00.png`.
12. **"Got you. Again?" is never said** when Barnaby beats you: absent from every log. "Lost in the white" appears even when shot down in clear sky. `10_lose_three/log.txt`.
13. **"Shots 12" appears after a bump in flights 1 and 2,** before shooting exists. The pause menu there also lists "Shoot" and "Throw the line". `08_break_flight1/rock.png`.
14. **Line order in flight 3:** Tam asks "Who told you about warm air?" before Barnaby has given it away. `06_fight_chase/log.txt` at 77.
15. **R restarts at once, without a question,** and lies beside the flying keys E and D.

**Limits of the pictures.** Black skies elsewhere (`near_harbour.png`, `pad_slip.png` and others) come partly from how I draw single pictures. Only fault 11 is proven with uninterrupted drawing.

## 3. Only a person can judge

Whether the kite feels good; whether a newcomer understands warm air, the whistle and where to go in flight 2, whose pictures are often only sky; whether the jokes work; whether the flat paper title and harbour belong with the anime islands; Jory grinning at "What does it mean, close?"; whether the letter should already be signed "Maud Sunday"; all sound; real speed on the owner's PC.


---

# Part 2: commit 9834956, "Barnaby breaks away at half strength"

Build `kite-98614effccd8`. Same method, own scripts, evidence in `tests/kitewake/evidence/new/`. Main has moved on since; **nothing here speaks for later commits**. Repeat with `tests/kitewake/play-new.sh <session> 1280x720 <save name>`.

## Flight 3: the break at half strength

| Acceptance | Result | Flown well (`30_fight_well`) | Flown badly (`31_fight_badly`) |
|---|---|---|---|
| At half strength he stops being open | PASS | Open ends in the same instant; strength stays at 75 of 150 | He was no longer open when he reached half; stays at 75 |
| He flies away | PASS | First passes close over you (20 m), then 114 m away after 5 s, 322 m after 15 s | 18 m, then 120 m after 5 s, 300 m after 15 s |
| The line that explains it, within 2 s | PASS | "I'm not losing! My spring's stuck!" after 0.1 s, `half_0.png` | after 0.1 s, `half_0.png` |
| The second half lasts at least 15 s | PASS | 25.8 s | 26.1 s |

Three more fights that reached half gave 25.9, 25.8 and 71.8 s (`33_fight_best`, `30_fight_well_1080`, `35_large_and_dives`). One very bad pilot (slips 3 s late, wild aim) never reached half: two losses in 257 s of flying, then the Gentle offer (`32_fight_very_badly`).

**Still open here:** you can still shoot him before his first whistle. In four of five fights the second half held only one more attack, so a good player still wins in about a minute: six bolts in 0.7 s take the whole second half. Just after the break, one to five more bolts visibly hit him and do nothing (hull stays 75, `log.txt`). Whether that feels like a lesson needs a person.

## Do words cover Tam, the aim or the rival?

Measured ten times a second against Tam's body, the aim and his kite; the pictures confirm it.

| Where | Result | Observed |
|---|---|---|
| Flight 1 and flight 2, gamepad, 1280x720 and 1920x1080 | PASS | Never, in 260 s of flying at each size. `34_words_flights1and2/log.txt`, last lines |
| Flight 3, Tam and the aim, while fighting | PASS | Never, in six fights |
| Flight 3, the rival | FAIL, small | Barnaby's own line covers him for 0.1 to 0.4 s, just as he breaks away over the top left. It fades, but lags about 0.1 s. `35_large_and_dives/cover_talk_over_rival.png` |
| Flight 3, after he falls | FAIL, small | The name "Barnaby" at his bell lies on Tam or her wing for up to 0.5 s. `30_fight_well_1080/cover_sky_over_tam.png` |
| The speed and kite plates | Note | The wing tip goes under them for up to 0.6 s in a hard slip |
| Largest text, flight 3 to the first real volley and flight 1's first 8 s | PASS | By eye. The hint is whole again: "Red pennant, whistle, then slip aside." `15_large_text/hint_and_line.png` |

Faces beside lines are now whole, and portraits no longer have cut elbows or scarf. Barnaby's raised arm still ends in a straight cut (`15_large_text/talk.png`).

## Dives

Mouse, flight 1, four seconds each, `36_dives/`.

| Dive | Tam's body in the picture | What you see |
|---|---|---|
| Level, 10 degrees | all | Kite, island, Barnaby |
| 20 degrees | about 65% | **Cut at the thighs.** Whole wing |
| 30 degrees | 62 to 76% | Same. Barnaby has left the picture at the top |
| 45 degrees | 82 to 90%, all after 4 s | Island at the top edge |
| 60 degrees | nearly all | Only the island's root, then cloud |
| Steepest (69 reached) | all | Only cloud below |

- **Where you are going is always in the picture:** the point 300 m ahead lies between the middle and the wing. In the first second of a steep dive it slips down behind the wing (`log.txt`, 604 of 720).
- **Fault:** gentle dives, the commonest, cut Tam most. The kite sits too low between 20 and 45 degrees. `dive20_1.png`, `dive30_1.png`.
- The wing was judged from the pictures; my number for it was useless and is not used.

## The first three seconds

Drawn without a gap from the press on, at 640x360. At 60 pictures a second: the first 24. At 10 a second, like a slow computer: the whole 3.6 s. `37_first_seconds_60fps/`, `37_first_seconds_10fps/`.

| Start | Result | Observed |
|---|---|---|
| Flight 1, first after the program starts | FAIL | **One picture with a black horizon** (`Letter_001.png`), at both rates. Clean after that |
| Flight 1 restarted with R | PASS | Nothing black. On the older commit it was black there too |
| Flight 2, flight 3 | PASS | Nothing black, nothing missing |
| Popping in | PASS | The only jumps are a line of speech appearing. Islands, houses and kites are there from the first picture |

"Choose a flight" from the title stands on plain light blue, without the title's picture (`37_first_seconds_10fps/Letter_000.png`).

## NOT_RUN on this commit

The other faults of part 1 (lost player, "Tam won!", houses on Shrug, stalemate of the crude pilots); Gentle, less motion; words after a fall ("Lost in the white"); first seconds at full size beyond 1.4 s of flight 1; sound; the owner's PC.

# Part 3: commit 1f5d0e7, build kite-50b6855b6995, the owner's build

26 December 2026. My own copy of the commit; the build id matches. Evidence in `evidence/own/`. Code was read before some of the play this time, not last: I needed the new lesson's rules to steer.
Played by a program with real mouse, key and gamepad events on Linux with software drawing. It knows the way and aims better than a beginner. The Windows build, sound and a real graphics card were not tried.

**Should the owner get this build? No, not yet.** Fault 1 is the first thing seen after "Fly". Fault 2 traps a player in flight 1. The rest can wait or be told.

## Faults, worst first

| | Result | Observed | Evidence |
|---|---|---|---|
| 1. The loading cover covers nothing | FAIL | Before the first flight after each program start, 32 pictures show bare sky, a speed plate, a thin black line growing, and single parts of the world flashing up: seeds, black shapes, bits of cloud. The line's last picture lies over the game. The cover's size is 0 x 0. Later flights with nothing left to prepare show only a black dash on the menu for one or two pictures. **Cause, proven in a private copy:** in `core/preparing.gd`, `_show_cover` uses `set_anchors_preset`, which keeps the size 0; with `set_anchors_and_offsets_preset` the cover fills the picture. The project says preparing takes up to two seconds on a real card | `45_cover_full/c_05.png`, `c_13.png`, `log.txt`; repaired copy `45_cover_full_one_line_changed/c_05.png` |
| 2. Flight 1 without the lesson has no end | FAIL | Who ignores the card and flies on to Doorstep lands, and Jory calls "Tam won! I saw it!" Then nothing: after 66 s Tam still stands there, the card still says "Dive for speed". One can take off again, but nothing says that the lesson comes first. On the way there are an arrow back and "Wrong way. Turn round." Seen in 3 of 3 such flights | `43_skips_lesson/landed_66s.png`, `log.txt` |
| 3. Flight 2: high enough, but the stair does not count | FAIL | Each stair now also asks for 270 degrees of turning in warm air. Nothing on the screen says so. My first two evenings, both, reached the height, flew on to the next rock, never finished the flight, and got "Wrong way. Turn round." and an arrow back. Circling there again counts (`41_flight2_naive_a/log.txt`, 645 to 670 s) | `40_evening_mouse/log.txt` from 209 s, `40_evening_pad/f2_hives.png` |
| 4. "First one's wide. I'm a gentleman." | FAIL | True for who stays, or slips left, up or down. Who slips **right** and flies on is hit by two bolts (100 to 84). Three of seven evenings that slipped left and then turned after him were hit as well (`40_evening_mouse2`, `40_evening_pad2`, `40_evening_all_keys`) | `44_first_volley_right/log.txt` |
| 5. Flight 3 with the arrow keys | Not proven | My key pilots did not win in 400, 400 and 300 s (93, 43 and 10 shots, 13, 3 and 0 hits). The best brought him to 33 of 150. Mouse and gamepad win. My key aiming is crude, so this may be mine and not the game's; a person should try it | `40_evening_keys2/log.txt`, `40_evening_all_keys/log.txt`, `46_fight_keys/log.txt` |
| 6. Largest text in a hard slip | FAIL, small | The two plates cover Tam's feet: 0.4 s in one fight, up to 1.7 s of 510 s in another | `40_evening_all_pad_large/cover_speed_over_tam.png` |
| 7. When Barnaby falls | FAIL, small | His name and the orange rings stay where he was hit while he falls elsewhere | `40_evening_mouse2/cover_speed_over_rival.png` |
| 8. Wrong or late lines in flight 1 | FAIL, small | "Now up! Spend all that speed!" comes about when the climb is done. After being put back, "Up was free today! You flew past it!" although I had circled there for a minute | `40_evening_mouse/log.txt`, `42_beginners_late/log.txt` |

## From the title to the end of flight 3

| | Flight 1 with lesson | Flight 2 | Flight 3 |
|---|---|---|---|
| Mouse, 1920x1080, one go | PASS, 137 s | PASS, 94 s | PASS, 83 s |
| Gamepad, 1280x720, largest text and less motion, one go | PASS | PASS | PASS, 281 s |
| Gamepad, 1920x1080 | PASS | PASS | PASS, 211 s |
| Mouse, largest text and less motion | PASS | PASS | PASS, 82 s |
| Arrow keys, one go | PASS | PASS | not won, see fault 5 |

Logs: `40_evening_all_mouse`, `_all_pad_large`, `_pad` with `_pad2`, `_large` with `_large2`, `_all_keys`. No engine error in any log.

## Open points of parts 1 and 2 again

| Point | Result | Observed |
|---|---|---|
| Flight 3 too short (44 s) | PASS | The five won evenings took 82 to 281 s. Second half 32.4, 34.7 and 32.2 s with good and bad pilots |
| Endless fights of crude pilots | open | Mouse and gamepad ended. Arrow keys did not, see fault 5 |
| Shooting before the first whistle | PASS | Held back: "Whistle first! Wait for Barnaby's." |
| Lost in flight 1 | PASS | Arrow and words after about 5 s; put back after about 1 minute with "Miles off. Let's start from here." |
| Holding "up" for ever | PASS | No falls. "High enough. Now dive!", then put back with a word from Barnaby. `42_beginners_up/` |
| "Tam won!" though Barnaby was first | PASS | He stays landed. `42_beginners_late/`, `42_beginners_rock/` |
| Cut faces, Barnaby's arm | PASS | Whole. `40_evening_all_mouse/talk3a_00.png` |
| Largest text cut off | PASS | Read in flight, talk, letter, harbour |
| Words over Tam at normal size | PASS | 0 s in four evenings, 0.3 s in a fifth; at the largest text see fault 6 |
| Shoot hint without words | PASS | "Hold to shoot" |
| Houses on Shrug hang | PASS | All I saw stand on grass. `40_evening_all_mouse/f1_bowl.png`, `21_places/near_shrug_houses.png` |
| Doorstep's deck from afar | PASS | `40_evening_pad/f1_deck_ahead.png` |
| Black first picture | PASS | None, drawn without a gap; instead fault 1. `37_first_seconds/` |
| "Got you. Again?" | PASS | Said after each loss |
| "Shots" in flight 1 after a bump, Shoot in the pause menu | PASS | Only "Kite 94"; the line and Shoot are not listed |
| R restarts at once | PASS | Must be held |
| Tam cut in dives | PASS | 94 to 100% in the picture at 0 to 69 degrees. 45 degrees was not measured. `36_dives/` |
| Barnaby's line over himself | PASS | 0.1 s at most at full strength |
| Two losses, then the offer "Gentle" | PASS | Taken, won after 67 s. `11_gentle_yes/` |
| Pause at whistle, volley, slip, slow flight; five window sizes; damaged and newer save | PASS | `16_pause_in_fight/`, `14_resize/`, `17_saves_*` |
| "Choose a flight" from the title on plain blue | FAIL, small | Unchanged |

## The changed limit for triangles all round: justified

- **1,300,000 is just above the truth.** I measured 1,224,097 at most (flight 1, Doorstep); 957,593 and 999,641 in flights 2 and 3. That is 6% room.
- **It now catches heavy things.** Two million extra triangles, seen from 150 m, at six places: five caught. The earlier version caught one.
- **It missed one:** at Doorstep's washing rock (-160, 150, -330). The check runs all three flights, but I tried the additions in flight 1 only, where that rock does not stand. It is a gap only for things put there in flight 1.
- **The real pictures** pass 800,000 triangles: at most 761,121. Draws at most 196 of 200, so the next addition to Doorstep's street will probably break that limit.
- **Raising 150 draws to 200** rests on a measurement on the owner's PC, written in `project/kitewake/architecture.md`. I cannot repeat it here. It says itself that a weaker PC must be measured before the release.

## NOT_RUN

Windows build; the owner's PC, smoothness and how long fault 1 lasts there; sound; honey spilling; the talk of flight 4, which "Fly on" now offers after flight 3; how "less motion" feels to a person (it was on in two evenings, nothing wrong in the pictures); part 1's section "Only a person can judge".

---

# Part 4: commit 1512f07, build kite-ed9416344001 (and before it 33ce5ef, kite-6b823e88cc20)

26 December 2026. My own clean copy of each commit; both build IDs match. In the Windows file of 1512f07, 727 of 800 packed files are byte for byte those of my own build. The other 73 are 72 packed scenes and one index file of the engine; they differ slightly between any two builds.
Played by a program with real mouse, key and gamepad events on Linux with software drawing. It knows the way and aims better than a beginner. Every flight ran on the game's own fixed seed, 1.
Evidence: `evidence/p5/` for 1512f07, `evidence/p4/` for 33ce5ef. Between the two, only the order of the lesson's lines and the light of a struck bell changed in the game.

**Should the owner get 1512f07? Yes.** I found nothing that stops or misleads a first-time player. All eight faults of Part 3 and the blue "Choose a flight" are repaired.

| | Verdict on 1512f07 |
|---|---|
| Flight 1, The Letter | PASS |
| Flight 2, Pasco's Stairs | PASS |
| Flight 3, First Whistle | PASS, two small remarks below |
| The whole play session | PASS, except what NOT_RUN names |

## The faults of Part 3

| | Result | Observed | Seen on | Evidence |
|---|---|---|---|---|
| 1. Loading cover | fixed | Full size in every picture. Painted card with the flight's name, a kite moves along its course. No bare sky | both | `45_cover_full/` |
| 2. Flight 1 without the lesson | fixed | The race starts when he flies off. After landing the flight ends by itself in 7.5 s | both, one flight each | `43_skips_lesson/` |
| 3. Flight 2, the stairs | fixed | My two recorded evenings with their old hands: all three stairs count, flight won, mouse and pad | 1512f07 | `40_evening_old_mouse/`, `40_evening_old_pad/` |
| 4. "First one's wide" | fixed | 20 first volleys (10 on each commit), no hit. Among them slips right, left, up and down, no slip, and slips left followed by a turn after him | both | `44_first_volley_*`, all evenings |
| 5. Flight 3 with arrow keys | can be won | Won in 179 s (33ce5ef) and 250 s (1512f07) with short taps instead of long presses. A second key pilot did not win in 300 s on either commit | both | `40_evening_keys/`, `46_fight_keys*/` |
| 6. Largest text in a hard slip | fixed | The plate turns nearly transparent; Tam is seen through it | both | `p4/40_evening_pad_large/cover_kite_over_tam.jpg` |
| 7. Barnaby's fall | fixed in clear air | Name, rings and light stay within 1.6 degrees of him, with normal and with less motion | 1512f07 | `50_barnaby_falls_clear/`, `_clear_calm/`, `40_evening_mouse/fall_8.jpg` |
| 8. Late or wrong lines in flight 1 | fixed | See the next table. "Up was free today" was not said after the put-back | 1512f07 | `49_lesson_skill_*`, `42_beginners_late/` |
| "Choose a flight" on plain blue | fixed | Same painted sky as the title | 1512f07 | `48_second_start_all_won/list.jpg` |

## The lesson of flight 1, nine ways (1512f07)

Seconds from the start of the climb until "Now up! Spend all that speed!", and how long the climb then lasted in all. On 33ce5ef the line came 0.25 to 0.8 s before the climb counted as done.

| | Quick hands | Slow hands | Clumsy hands |
|---|---|---|---|
| Mouse | 0.6 of 3.7 | 0.1 of 6.9 | 2.1 of 4.6 |
| Pad | 0.6 of 3.8 | 0.1 of 5.9 | 2.4 of 4.8 |
| Arrow keys | 0.4 of 4.0 | 0.1 of 5.8 | 2.3 of 4.8 |

## From the title to the end of flight 3, in one go

| | 33ce5ef | 1512f07 |
|---|---|---|
| Mouse | won, flight 3 in 113 s | won, 77 s |
| Pad, largest text and less motion | won, 240 s | won, 248 s |
| Arrow keys | won, 179 s | won, 250 s |

No engine error and no hit taken in these six.

## The rest of the session (1512f07)

| | Result | Observed |
|---|---|---|
| Falling into the cloud in each flight | PASS | "Lost in the white", flying again after about 2.5 s at the last step |
| Start again | PASS | A tap on R does nothing, holding it restarts; the pause menu restarts too |
| "Choose a flight" for flights 1, 2 and 3, leaving in mid-flight, practice | PASS | `47_retries/` |
| Two losses, then "Gentle" | PASS | Offered after the second loss, taken, won. `11_gentle_yes/` |
| Pause at whistle, volley, slip, slow flight | PASS | `16_pause_in_fight/` |
| Lost in flight 1, late, bumped into the rock | PASS | Arrow and words, then put back. The late one and the one at the rock were flown to their end; the lost one was watched for 198 s only. `42_beginners_*` |
| Damaged, empty and newer save | PASS | Damaged or empty: the older save is used. Newer: left unchanged. The title says which. `17_saves_*` |
| The Windows file's own game data, run with the Linux engine and real key presses, no test program inside | PASS | Title, cover, flight, pause, harbour, "Leave the game" (code 0), started again. `50_owner_file/` |
| Closing the window in mid-flight, then starting again | PASS | Closes with code 0, the save is unchanged, "Fly on" leads to flight 2. `51_owner_file_closed/` |

## New remarks, both small

1. **Barnaby falls close to the cloud sea.** When he touches it, his name, rings and light jump back to where he rang, up to 14 degrees away within 0.4 s, while he can still be seen beside them. Steps: bring him down less than about 25 m above the cloud. I staged this (put him there by command), with normal and less motion. In the seven won fights where I logged his height he fell from 415 m or higher, so the owner will hardly see it. The name and rings follow the same rule on 33ce5ef; the light is new there. `50_barnaby_falls_cloud/fall_05.jpg` to `fall_07.jpg`
2. **Quick arrow keys in the lesson:** the joke "Down is free. Up costs extra!" shows for 0.3 s before the next line cuts it. One of nine lessons. `49_lesson_skill_keys_quick/log.txt`

## Corrections

- Two runs of the recorded evenings on 33ce5ef broke off because I replaced my own test build under them. That was not the game. I repeated them on 1512f07 only.
- The one script error, in `43_skips_lesson`, comes from my test script after the flight had ended.

## NOT_RUN

The Windows program itself; the owner's PC, its smoothness and how long the cover stays there; a graphics card; sound; real hands, above all on the arrow keys in flight 3; other seeds than 1; honey spilling; a dive at 45 degrees; window sizes on these two commits (they passed in Part 3).
