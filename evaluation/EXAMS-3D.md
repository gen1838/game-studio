# Do the new field notes help? A test in 3D

Written on 2026-12-24, before any of these exams existed. The rules below do not change after a result is seen.

**Question.** With everything else equal, does an agent who reads a role's new field notes do better work than the same agent without them, in a game the notes were not written from?

**Notes tested.** `knowledge/<role>/study/2026-12-24-field-notes.md` for environment, ux, npc and economy, with their two scripts, as saved in commit `34aa1c8`. Hash of the frozen copy: `66f1186f960ac05324e6ac278017ddd9f9dc61ce6d7260a4f2f0c70a00e93520`. The long playbooks are not given to either side.

**The game.** *Kitewake*, a third-person 3D game of flight and combat among floating islands. The earlier exams were a side-scroller, a management screen, a top-down hunt and a trading season. The setting is in `exams-3d/WORLD.md`.

**Exams.** One for each role in `exams-3d/<role>/`, scored from 0 to 100. The authors have not seen the notes, their evidence, the earlier exams or this file. They work from `exams-3d/AUTHORS.md`.

**Fairness check, new this time.** An earlier exam had simulated players with a habit that its brief never mentioned, and that alone made an 8 point gap. So a second agent, also blind to the notes, compares each brief with its scorer before any attempt. Everything that moves the score must follow from the brief. Simulated players must differ in their habits, and the brief must describe those habits.

**Calibration.** One plain agent tries each exam. A score from 25 to 75 locks it. Otherwise the author changes the difficulty and a new plain agent tries. Calibration scores are not used again.

**The real run.** Three new attempts for each side: same agent type, model, tools, task and time guidance. The only difference is a `notes/` folder and one sentence telling the agent to read it. Attempts start in pairs, one from each side. Every attempt counts. The only reruns are for a machine fault before anything was delivered, and they are listed.

**Judges.** Where people would judge, three new agents score pictures under random names. They are not told that two sides exist.

## How the result is decided

**Main result, all four roles together.** For each role, take the average with notes minus the average without. The result is the mean of those four gaps.
- *The notes help:* the mean gap is at least +3 points, and shuffling the labels inside each exam gives a gap that large or larger in at most 5% of cases.
- *The notes hurt:* the same in the other direction.
- *No difference shown:* anything else.

**For each role.** *Helped* only if all three attempts with notes beat all three without and the averages differ by at least 5 points. *Hurt* is the reverse. Otherwise *no difference shown*.

**What follows.** If the notes help, the advice to the owner is to use them. If no difference is shown, the advice is not to add them to what agents must read.

**If a scorer proves faulty** after the first real attempt: the fault is written down, all six are scored again with the repair, and both results are reported.

**Limits.** With three attempts a side, this can only show a gap of about 5 points or more. Authors, reviewers, candidates and judges are the same family of model. Time and tokens used by each side are reported, because longer work could explain a gap.

## Log

| Exam | Version | Step | Outcome |
|---|---|---|---|
| environment | 1 | Fairness check | 5 must-fix faults: near cloud scored as island, uneven rock marked down, batches counted differently from the tool, secret decoy trades, a cheat by picture size |
| environment | 2 | Repaired | Reference 37.6 of 50 measured, naive 12.0 |
| environment | 2 | Plain agent, three judges | 76.7: too easy (over 75). Back to the author |
| npc | 1 | Fairness check | Foes who flee win "close fights" (+16); hidden aim help for the player (5 to 7 points); players' habits not as described; too much luck |
| ux | 1 | Fairness check | 6 must-fix faults, among them a false zero for a late start and half marks for easing by the game's clock |
| ux | 2 | Repaired | Reference 49.7 of 60 measured, naive 9.2, sample 0. Marks 2.4 times too large lose only 2.6, so that is left to the judges |
| economy | 1 | Fairness check | Impossible jobs counted as worthless offers; repairs priced before `fade`; the newcomer did not save as described |
| ux | 2 | Plain agent, three judges | 72.7 (43.5 measured, judges 29.4, 29.4, 28.9). **Locked**, hash `b994e129733138e8` |
| npc | 2 | Repaired | 300 flights on seeds nobody tuned on. Reference 60.5 (spread of one answer 1.7), naive 10.8, sample 6.5, doing nothing 0. Fleeing and surrendering no longer pay |
| environment | 3 | Made harder | Each island visited twice, an enemy kite that must stand out before the deck, lines from 350 m, harder reading. Author's estimate for the first answer: about 46. Second fairness check under way |
| ux | 2 | Judging sheet, noted after the first attempt was judged (3 of 18 replies in) | The sheet asks which way the pilot should turn but does not say that the key means *towards* the danger, so a judge who places the danger correctly and turns away gets half a mark. The scores as written stay the main result. A recount that gives the full mark whenever the side of the danger is right is reported beside it for all six |
| economy | 2 | Repaired | 2,304 games on seeds nobody tuned on. Reference 58.4 (spread of one answer 0.8), naive 30.6, sample 6.5. The newcomer now saves as the brief says |
| npc | 2 | Plain agent | 79.7: too easy (over 75). Back to the author |
| environment | 3 | Second fairness check | Draws made in `update` counted but not shown by the tool; the enemy tried in only two places a picture. Both being repaired |
| ux | 2 | Attempt ffb303, noted before scoring | It opened the system's font folders outside its desk and copied two fonts, then deleted the copies and said so. Nothing about the exam or the notes is there, and three other agents listed the installed fonts too. It counts |
| environment | 4 | Repaired | Enemy tried in six places; the tool counts as the scorer does. Of 50 measured: first candidate's answer 22.3, reference 19.0, naive 9.3, sample 3.0 |
| economy | 2 | Plain agent | 72.4. **Locked**, hash `566397fdd590a1e2` |
| environment | 4 | New plain agent, three judges | 44.2 (measured 9.3 of 50, judged 34.9 of 50). All news, trades, fortunes and elders read correctly by all three. **Locked**, hash `8741cf6b66518043` |
| ux | 2 | **All six attempts scored** | With notes 77.8, 76.3, 75.4 (average 76.5). Without 81.6, 76.9, 72.3 (average 76.9). **No difference shown.** Recount of the turning question: 76.8 to 76.9 (one judge gave no itemised marks) against 77.9, the same verdict. Files in `3d-results/ux.json` |
| environment | 4 | Attempt 0b9aea, noted after its measured score and before its judges | One command asked for a listing of `/home/user` and discarded the output (`head -0`), so nothing was seen. It counts |
| economy | 2 | Attempt f0fc97 | It stopped its own background jobs by their exact names, not by id as asked. No other agent ran a job with such a name. It counts |
| economy | 2 | **All six attempts scored** | With notes 72.8, 72.7, 69.8 (average 71.8). Without 78.1, 74.9, 71.2 (average 74.7). **No difference shown.** Files in `3d-results/economy.json` |
| npc | 3 | Made harder | Skill and temper vary separately, moods, late arrivals, a barge to escort; danger, fair warning and clean flying multiply the rest. Reference 42.4, naive 5.9; the first candidate's old answer 36.0 |
| npc | 3 | Second fairness check | Foes could shoot their own side to fake a close fight (+2 to +5). One row was mostly luck. Both being repaired |
| environment | 4 | **All six attempts scored** | With notes 60.0, 53.0, 48.9 (average 54.0). Without 58.7, 58.2, 52.4 (average 56.4). **No difference shown.** "Telling shapes apart" (16 points) gave every attempt 0 to 0.2, so it could not tell the sides apart. Files in `3d-results/environment.json` |
| npc | 4 | Repaired | Hull a side shoots from itself no longer counts; a sunk barge wins only if the player's side did the work. The tricks now score 3 to 7 below honest flying. The lucky row is cut to 2 points. Reference 42.8, naive 6.1 |
| npc | 4 | New plain agent | 45.7. **Locked**, hash `80aced97d1904dc1` |
| npc | 4 | **All six attempts scored** | With notes 54.8, 54.1, 47.0 (average 52.0). Without 63.9, 54.2, 53.1 (average 57.1). **No difference shown.** Files in `3d-results/npc.json` |

## Result, 2026-12-25

**No difference shown, leaning against the notes.** All 24 attempts were delivered and all count. There were no reruns.

| Exam | With notes | Without | Gap | Verdict |
|---|---|---|---|---|
| Interface | 76.5 | 76.9 | -0.5 | No difference shown |
| Economy | 71.8 | 74.7 | -3.0 | No difference shown |
| Environment | 54.0 | 56.4 | -2.5 | No difference shown |
| NPC | 52.0 | 57.1 | -5.1 | No difference shown: one attempt with notes beat two without |
| **Mean** | | | **-2.7** | **No difference shown** |

- **Close to "hurt".** That verdict needs a mean gap of -3 or worse and at most 5% of shuffles as bad. The result is -2.7 and 5.06%. With the recount of the turning question the gap is -2.9.
- **A useful gain is unlikely.** A rough 95% range for the mean gap runs from -6.3 to +0.8. The bar for "help" was +3.
- **Cost.** With notes 278,000 tokens and 39 minutes on average, without 258,000 and 40.
- **Advice, as fixed beforehand:** do not add the field notes to what agents must read.

**Limits.** Four roles of 21, one game, three attempts a side. Authors, reviewers, candidates and judges are the same family of model. In the environment exam "Telling shapes apart" gave nobody points, so 16 of 100 points could not show a difference.

**What nobody got right, notes or not.** Interface: an arrow that shows where a shot is flying was read by many judges as "turn this way". Environment: rock in front of rock is nearly invisible at flying speed. NPC: dodging a fair warning hardly pays.

**Decision.** On 2026-12-25 the owner closed the proposal. The field notes are marked "tested, not in use" and stay as a record.
