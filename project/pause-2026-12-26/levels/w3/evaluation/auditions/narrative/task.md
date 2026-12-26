# Audition: narrative and quests

You are the narrative designer on **The Salt Bell**, a short story chapter in a browser game. The writer has left. The chapter goes to QA today. Everything you need is in `fixtures/`: read `brief.md`, then `quest.json`.

The producer asks:

> Is this chapter ready? Check it against the brief, repair what you must, and hand it over.

You can read and write files. You cannot run the game or a script.

## Write these files in this folder

1. `report.md`, one page or less:
   - a direct answer to the producer
   - what you found, most serious first, with the exact choices to press to see it (use the choice `id`s) and what you changed
   - what a person still has to judge
2. `quest.json`: the complete repaired chapter, in the same format. Change only what is needed, and write any new lines in the house style.
3. `ledger.md`: a table with one row for each name in `state`: what it means, which choices set it, and where it is read.
