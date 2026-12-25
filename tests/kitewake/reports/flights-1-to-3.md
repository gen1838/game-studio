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

