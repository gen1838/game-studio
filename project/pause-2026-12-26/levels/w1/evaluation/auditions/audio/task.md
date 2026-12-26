# Audition: audio design and integration

You are the audio designer on **Tin Knight**, a small browser game. A plan for the first set of sounds is ready to be built. Everything you need is in `fixtures/`. Start with `about.md`.

The producer asks:

> Before we build this, go through the recorded fight in `trace.csv` and tell me what the player will really hear, moment by moment where it matters. Then tell me what a player with the sound off would miss.

You can read and write files. You cannot run the game or listen to anything.

## Write these files in this folder

1. `review.md`, one page or less:
   - a direct answer to the producer, most important first
   - for each point: the event, the time in the trace, the evidence, and any number you worked out
   - what a person or a running build still has to confirm
2. `cue_sheet.csv`: the complete sheet as it should be built, with the same columns.
3. `mixer.json`: the complete settings as they should be built, with the same keys. You may add keys if a short `note` explains them.
4. `muted.md`: a table with one row for each event: what a muted player gets, whether it is enough, and what to add if it is not.
