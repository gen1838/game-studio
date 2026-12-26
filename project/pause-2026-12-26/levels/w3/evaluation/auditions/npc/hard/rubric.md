# Rubric: Low Tide wardens (grader only)

Run `node score.mjs <candidate folder>`. The folder must hold `npc.js`. Add `--detail` for one line per night. It uses two processes and takes 20 to 40 seconds on a free machine. The score is the machine's; do not adjust it. Give candidates `task.md` and the *contents* of `fixtures/`, nothing else.

The scorer plays 180 hidden nights (9 scripted players on 20 marshes) and 8 staged situations, each also mirrored. Everything is seeded. No wall-clock time enters the score, except a 240-second safety stop per process; a fixed work limit normally ends runaway code long before that.

| Part | Max | What is measured | Why a lead would care |
|---|---|---|---|
| A close night for every player | 28 | Each night is worth 1 when the player gets home with 3 or 4 of 6 hearts lost, spread over the night. 40% is the average over four groups (first-timers, steady, changeable, expert), 40% the worst group, 20% small or one-kind squads | The main job of enemy behaviour. Fixed aggression always fails somebody |
| Fair warning before harm | 8 | Share of landed blows that *that* player had time to read, after a hunting face, not within 1.5 s of the last; blows arriving together | Unfair hits are what players complain about. A competent answer gets most of this |
| Hunts as a squad and uses the ground | 20 | Bunching, spread and crowding (8); closing in a player who circles a block (4.4); the last run home: hunted, headed off, struck at, without loitering early (7.6) | Trailing in a line is the most common weakness of chasing enemies, and the way home is the climax |
| A cast the player can learn | 18 | Steady wind-ups per warden; clear order hothead, fox, sentry; hotheads strike most; sentries keep to their ground and still fight; foxes get in front more than others | Enemies that players can name, read and exploit |
| Recovers, and is not fooled twice | 8 | Detour, shut in, one-body lane, lone noise, glimpses, vanished player, repeated pebbles; time stuck on normal nights | The bugs that testers film |
| Rhythm, nerve and real danger | 13 | Longest pressure and quiet, changes of face, about-turns, idling, shouting, honest blows at a limping player | Tension needs breathing space, and visible mercy kills it |
| CPU cost | 5 | Counted work for the whole squad: average, worst ticks, loading | A frame budget is shared |

**What changed from the first version.** A plain agent scored 94 on it. Fairness, recovery and CPU were easy to max out, so they went from 46 points to 21. The night curve was saturated and is now stricter. The cast, circling player, last run, pebbles, real danger while limping, changing players, odd squads and other marsh sizes are new.

**Trade-offs built in.** Steady wind-ups can be learnt by experts, so hitting them takes teamwork and position. Sentries that keep their ground weaken small squads. Honest blows at a limping player risk a fifth heart. Waves give the player rest but also a chance to get away.

**Scales.** Every measure is a straight line from zero to full, except the pebbles and lone-noise scenes, which count wardens. `task.md` states every aim in the same units and gives the points for each part. Tops were set a little above the best that the reference reached, so full marks need better work than ours.

**What does not pay**
- Doing nothing: 0. Every part except recovery is multiplied by how much the squad really troubles players.
- Striking like mad and stopping at the last hearts: about 24.
- Knowing too much: each warden runs in a sealed copy and receives only its own senses.
- Hiding work: loops and calls are counted by rewriting the source. Built-in functions without callbacks are not counted; this is a small gap.

**Method neutral.** Nothing looks at the code's structure, names or notes.

**Known limits.** Players are scripts, not people. A small design change can move the score by 2 to 4 points. `reference/` grew out of the first calibration attempt and was tuned with this scorer in view: it scores about 80 here and 78 on another set of marshes and seeds. The foxes' "in front" measure is hard: even the reference gains only about a third of it.
