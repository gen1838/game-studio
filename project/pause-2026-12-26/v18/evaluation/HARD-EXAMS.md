# Hard exams: do the playbooks help?

Written on 2026-12-24, before any hard exam was written or run. Do not change the decision rule after seeing results.

**Question.** With everything else equal, does an agent with a role's notes do better work than the same agent without them?

**Roles.** environment, npc, economy and ux: the four where a plain agent tied the trained one.

**Exams.** Each is in `auditions/<role>/hard/`. An author who has not opened `knowledge/` writes it. The candidate builds something that runs. A hidden script or blind judges score it from 0 to 100.

**The two sides.** Same agent type, model, tools, task and time guidance. The only difference is a `notes/` folder with the role's playbook, topics, references and lessons, and one sentence telling the agent to read it first.

**Calibration.** One plain agent tries each exam. If it scores above 75 or below 25, the author changes the difficulty and a new plain agent tries again. Calibration scores are thrown away, because picking an exam on which one side did badly would favour the other.

**The real run.** Three new attempts for each side. Every attempt counts, including failed ones. No reruns, except where the machine broke before any work was delivered; those are listed.

**Decision rule for each role.**
- *Notes helped:* all three attempts with notes beat all three without, and the averages differ by at least 5 points.
- *Notes hurt:* the reverse.
- *No difference shown:* anything else.

**Limits.** Three attempts a side can only show a large effect. With no real effect, one role gives a false "helped" about 1 time in 20. Candidates, authors and judges are the same family of model.

## Scoring steps, fixed before the first real attempt

- **npc, economy:** the output of `score.mjs`.
- **environment:** `score.mjs` for the measured half. Three new judges each score all six picture folders, which carry random names, in different orders. The judged half is the average of the three totals. The final mark comes from `score.mjs --judged`.
- **ux:** `score.mjs` for the measured half. Three new readers for each attempt, one for each picture set. Two new experts each judge all six attempts under random names, and a third if `mark.mjs` asks for one. The final mark is measured plus judged.
- Judges and readers are never told that two sides exist.
- Attempts run in pairs, one of each side at the same time, because the machine is shared.
- A score is taken again only if the scorer reports a time-out caused by a busy machine.
- Every transcript is checked for reading outside the desk. An attempt that opened an exam's hidden files is reported and left out.

## Calibration log

| Exam | Version | Plain agent | Outcome |
|---|---|---|---|
| npc | 1 | 94 | Too easy, made harder |
| ux | 1 | 89 | Too easy, made harder |
| environment | 1 | 80 (44.1 measured, 36 judged) | Too easy, made harder |
| environment | 2 | 58.8 (29.8 measured, 29 judged) | In range, locked |
| economy | 1 | 89.5 | Too easy, made harder |
| ux | 2 | 31.3 measured of 50. The judged half was not run, because it would need 43.8 of 50 to pass the limit | In range, locked |
| npc | 2 | 69.3 | In range, locked |
| economy | 2 | 42.7 | In range, locked |

The author of the economy exam read that role's short entry in `studio/roster.json` (its one-line job description and commands). They opened none of its notes. The other authors read nothing about the roles.

## Results

### Environment: no difference shown

| Attempt | Side | Measured | Three judges | Final |
|---|---|---|---|---|
| 0e009c | plain | 39.2 | 34, 37, 34 | 74.2 |
| a3f636 | notes | 37.3 | 32, 35, 33 | 70.6 |
| 5a6458 | notes | 36.3 | 29, 33, 29 | 66.6 |
| 478199 | notes | 33.0 | 30, 32, 29 | 63.3 |
| 80470d | plain | 32.5 | 26, 30, 28 | 60.5 |
| 12a3e0 | plain | 28.2 | 30, 32, 30 | 58.9 |

Averages: 66.8 with notes, 64.5 without. The rule asks for all three above all three and at least 5 points. Neither holds. No attempt or judge opened anything outside its folder. Pictures: `hard-results/environment/compare.jpg`.

### Interface: a scorer bug, found after the first scoring

Written before the attempts were scored again. The first play-through gave attempt 5335bc 4.3 of 50. Its page passes an extra empty argument, as in `repair('k3', undefined)`. The game ignores it and does the right thing, but `score.mjs` compared the call as text and marked almost every press as failed. The Undo of attempt dfe7b6 was hit in the same way. Both attempts are on the notes side, so the bug favoured the plain side.

- Fix: empty arguments at the end of a call are dropped before comparing. Nothing else in the scorer changes.
- All six attempts are scored again, in the same order, and the new scores count whatever they are. The first scores stay in `hard-results/ux/before-fix/`.
- The judged half is not touched. It was finished before the bug was found.
- First finals, before the fix: plain 69.1, 67.1, 60.8; notes 68.9, 58.8, 40.2. By the rule: no difference shown.

Written before the final scoring. After the first fix, every failed press on all six attempts was read by hand. That found two more scorer faults:

- `display: contents` was treated as a hidden box, so controls that were plainly visible counted as missing. This hurt ec0ba7, on the plain side.
- The scorer pressed many times a second, although the brief promises one press a second. Attempt dfe7b6, on the notes side, ignores a second press within a third of a second and lost jobs because of it. The scorer now waits at least 0.4 seconds of real time between presses.

The failures that remain are refusals the scorer asks for on purpose, and true faults, such as a button under the Undo bar in b64609. All six are scored once more with this version, and that score is final.

### Interface: no difference shown

| Attempt | Side | Play-through | Readers | Experts | Final |
|---|---|---|---|---|---|
| 0bd017 | plain | 32.2 | 20 | 16.9 | 69.1 |
| 562c83 | notes | 33.0 | 20 | 15.9 | 68.9 |
| b64609 | plain | 31.2 | 20 | 15.9 | 67.1 |
| dfe7b6 | notes | 29.1 | 20 | 17.5 | 66.6 |
| 5335bc | notes | 28.5 | 19 | 16.9 | 64.4 |
| ec0ba7 | plain | 22.7 | 20 | 19.4 | 62.1 |

Averages: 66.6 with notes, 66.1 without. The first scoring, before the three scorer fixes, gave the same verdict. The readers' 20 points separated nothing: 239 of 240 answers were right, so in practice this exam rests on the other 80. No attempt, reader or expert opened anything outside its folder. Pictures: `hard-results/ux/compare.jpg`.

### NPC: a decision made before scoring

Attempt f1ae7c (plain) reported two slips. It ran `pkill` on the names of its own test scripts, which stopped nobody else's jobs. Four minutes before it finished, a wildcard showed it two lines of scores from another attempt's own test bench. It saw no code, notes or hidden exam files, and its last changes follow its own results. The rule leaves out only attempts that opened an exam's hidden files, so it counts. The check for reading outside a desk had missed this shared output folder. It was extended and run on the 18 environment, interface and NPC attempts, and no other attempt had done it.

### NPC: no difference shown

| Attempt | Side | Final |
|---|---|---|
| 46b8aa | notes | 76.3 |
| 96f09d | notes | 75.4 |
| 3e44ae | plain | 75.2 |
| a74f26 | notes | 69.8 |
| f1ae7c | plain | 69.2 |
| 4812e7 | plain | 62.7 |

Averages: 73.8 with notes, 69.0 without, a gap of 4.8. The rule asks for all three above all three, and one plain attempt beat one with notes. It also asks for a gap of at least 5. This is the closest of the three so far, and still not a result. The zeros in the staged tests were traced on both sides and are real behaviour. A second scoring of three attempts gave the same totals.

### Economy: no difference shown

| Attempt | Side | Final |
|---|---|---|
| de14ba | notes | 68.7 |
| b29ba8 | notes | 57.3 |
| a42f57 | plain | 54.9 |
| ae010d | plain | 42.1 |
| 94d1e7 | plain | 40.9 |
| 0dab69 | notes | 36.5 |

Averages: 54.2 with notes, 46.0 without, a gap of 8.2. The gap is large enough, but the lowest score of all is an attempt with notes, so the rule is not met. In four of the six designs the scorer's regular all-round player does worse than a one-trade player; see the correction below. In this exam the attempts with notes also took longer (46 minutes on average against 37) and used about a third more tokens.

**Correction, made the same day.** This section first said that the weak all-round player was purely a fault of the designs. That was wrong. The scorer's players save their energy for a bigger job and leave with it unspent, and the brief never tells the candidates. It hit both sides alike, but some designs far harder than others. As a check, the six designs were scored again with players who use spare energy on the next best job:

| Attempt | Side | Recorded score | With spare energy used |
|---|---|---|---|
| de14ba | notes | 68.7 | 67.9 |
| b29ba8 | notes | 57.3 | 73.5 |
| 0dab69 | notes | 36.5 | 70.8 |
| a42f57 | plain | 54.9 | 74.7 |
| ae010d | plain | 42.1 | 74.8 |
| 94d1e7 | plain | 40.9 | 63.2 |

The averages become 70.7 with notes and 70.9 without. The recorded scores and the verdict stand, because the scorer was fixed beforehand and both readings say "no difference shown". But the gap of 8.2 is not evidence for the notes. This exam must state the habit in its brief before it is used again.

### All four exams

| Exam | With notes | Without | Gap | Verdict by the rule |
|---|---|---|---|---|
| Environment | 66.8 | 64.5 | +2.3 | No difference shown |
| Interface | 66.6 | 66.1 | +0.5 | No difference shown |
| NPC | 73.8 | 69.0 | +4.8 | No difference shown |
| Economy | 54.2 | 46.0 | +8.2 (-0.2 in the check above) | No difference shown |

**A look after the fact, not part of the rule.** With the corrected economy scores the gaps average 1.9 points towards the notes. Shuffling the labels within each exam gives an average gap at least this large, in either direction, about 35% of the time. That is no evidence of a benefit. (With the recorded economy scores the figures were 4.0 points and 20%.) There is no sign of harm either.

**Mistakes that both sides made.** These are what the notes failed to prevent:
- *Environment:* steam that looks like solid white blocks; a night scene that is only the day scene darkened.
- *Interface:* too many presses for each job; space on the screen badly used.
- *NPC:* expert players and speedrunners get off too lightly; foxes rarely get ahead of a moving player.
- *Economy:* a first week that is too slow for casual and regular players; waits of nine days or more between purchases for casual players; for keen players, one sailing route far ahead of the other.

New notes built on these must be tested on new exams. On these ones they would only show that the answers had been leaked.
