# Audition: NPC behaviour

You own enemy behaviour for an arena fight. The producer wants it closed today. Read these files
in `fixtures/`:

- `brief.md`: what the fight must do, tester comments and the previous engineer's handoff
- `enemy_config.json`: the current numbers
- `fight_log.csv`: the event log of one wave
- `crowd_perf.csv`: one second of the crowd test

You may read and write files. You cannot run the game. You have about five minutes.

Write three files in your working folder:

1. `findings.md`, up to 500 words. Your review of the fight, most serious points first. For each: the
   evidence with times, frames or sums, the cause, and the change you made. Give your decision on the handoff's two changes.
2. `enemy_config_fixed.json`. Your corrected numbers in the same format. Add a field if you need
   one and explain it in `findings.md`.
3. `behaviour_spec.md`, up to 400 words. The decision rules for the grunt in priority order, what
   happens on entering and leaving each state, the rules for attack tokens, what the enemy does
   when a plan fails, and the tests that would prove the fight is fair and stays inside its budget.
