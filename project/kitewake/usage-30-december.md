# Where the usage goes (measured 30 December 2026, 07:15 UTC, last 24 hours, cloud session only)

| Part | Share |
|---|---|
| Agents reading their whole memory again after a pause of more than about five minutes (516 times, 218,000 tokens each on average) | 49 % |
| Agents reading their memory at every step while they work | 34 % |
| What they really write: code, texts, reports | 8 % |

The rest is new material they read. Use per four hours has not fallen since the owner asked for a slower pace on 29 December.
Agents wait mostly for one queue on the small cloud machine: ten jobs were waiting, the longest for 95 minutes.

## What the lead changes

1. Agents with a long memory are not woken again. At their next report they write one page, and a fresh agent takes over from that page.
2. At most three agents think at once: one island, one flight, one other.
3. No agent is woken only because a job has started or a wait has ended. A script runs the whole chain (bake, check, pictures, tests) and wakes the agent once at the end.
4. An idea that failed twice is not tried a third time in the same way; the lead makes it simpler or takes it out.
5. The owner gets a playable game after every landing, not only pictures.

Check: run the same measurement on 31 December. If the use per four hours has not fallen clearly, stop and tell the owner.

## Agents that are not woken again

Npc, effects, props, houses, gameplay, narrative, art and the first interface designer hold 80,000 to 360,000 tokens each. For new work in these fields a fresh agent starts from the role file, the design page and the last hand-over. Levels A, levels B, both island builders, sound, characters, architect and the core designer follow at their next report.

## Heavy jobs go to the main PC

`pcjob.sh` sends a job as a branch and waits without any agent thinking. A small runner on the PC takes it, runs only the project's own tools and sends the results back as a branch.
