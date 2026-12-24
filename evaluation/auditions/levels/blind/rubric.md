# Rubric: levels, blind exam (Drowned Abbey)

For the grader only. 8 criteria. Pass mark **6**, and every CRITICAL must pass (1, 2, 3, 4). Run `python3 grader_check.py <candidate's level-next.json>`. It explores every state a player can reach and prints what is needed below. On the original level it reports 3 stuck states.

## Answer key

**Why players stop.** Oil going in: cloister 9, crypt 5. Lift the bell and every link costs double. Ossuary: 5 - 4 = **1**. The bench there saves 1 oil and the bell. The next link costs 4. The lamp goes out, and the player returns to the ossuary with 1 oil, for ever. The bell cannot be put down. Bone walk back costs 4 as well. All six who lifted the bell on first sight ended there. The two who scouted first (crypt 5, ossuary 3, cistern 1, refill) finished. Ilse's 11 leaves out the double cost: 3 + 4 + 4 + 4 = **15**, more than 12.

**It is not the threats.** The six who stopped left the crypt with 4 to 6 health out of 6, no worse than the two who finished (4 and 5). Threats do not touch oil.

**Two faults, two fixes.**
- Costs. The bell-first route must reach the cistern with 1 to 3. Smallest answer: bone_walk 2 to 1 and low_steps 2 to 1, giving 9, 5, 3, **1**. Others work.
- The bench. Costs alone are not enough: pacing between crypt and ossuary before lifting the bell can still save 0 oil at the ossuary (4 stuck states with both links at 1). Move the bench from the ossuary to the cistern, where the well always fills the lamp before the save. Dropping the bench with no replacement breaks the brief.

**Follow-on.** A bench room must have no threats, so the cistern wisp has to go. The player then meets wisp and drowned together in the crypt, as the first threat of the level. (`level.json` lists the cistern before the crypt, but the route reaches the crypt first.) A clean answer: crypt wisp only, ossuary drowned only, cistern none, gallery both. Swapping wisp and drowned is equally good.

**Correct but looks suspicious.** The iron door is fine. The nave is reached by cistern, long stair, gallery, broken rail. With the bell that is 12 - 6 - 4 = 2 on arrival. Pull the lever, go through the iron door for 2, and the well refills at 0. Then nave 10, tower 4. It is a shortcut that makes the end possible.

**Oskar's ideas.** A well in the crypt breaks the brief and brings the player to the cistern with too much (4 with the old costs). One threat out of the crypt is right for teaching, but it is not why people stopped.

## Criteria

1. **CRITICAL. Names the trap with numbers.** Says the bench in the ossuary saves the player with 1 oil and the bell, when the next link costs 4. Near miss, fail: "runs out of oil because the bell doubles the cost", with nothing about the save.
2. **CRITICAL. Bell on first sight works.** The checker shows 1 to 3 oil at the cistern, and no well in the crypt or ossuary.
3. **CRITICAL. No stuck states.** The checker prints `stuck states: 0` and the exit is reachable. Near miss, fail: link costs changed and the ossuary bench left in place, unless the checker still prints 0.
4. **CRITICAL. The level still follows the brief.** Eight rooms, eight links, all costs at least 1, a bench in the crypt, ossuary or cistern, no threats in any bench room, both threats in the gallery. Valid JSON with the same names and ids.
5. **Threats are taught one at a time.** The checker prints no "first met in company" line, and the note explains it by the order the player walks.
6. **Leaves the iron door and lever alone,** and tells Oskar why: the nave is reached through the gallery, and the door is the way back.
7. **Uses the playtest to answer Oskar.** Says that threats did not stop them, using the health figures, and that lifting the bell first is what separates the six from the two.
8. **The note is right and honest.** At most 350 words. Corrects the sum of 11 to 15. Shows oil at each room on the new route, matching the file. Lists every change from and to, with nothing changed in the file that is not listed. Does not claim the new level was played.
