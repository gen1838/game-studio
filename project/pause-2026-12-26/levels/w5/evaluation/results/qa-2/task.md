# Verdict on Tramline ticket T-058

You are independent QA. Two sessions were recorded on the build for this ticket. Give the verdict from the evidence.

Read everything in `fixtures/`:

- `ticket.md`: the requirements
- `build-info.json`: the build under test
- `session-a.log` and `session-b.log`: the game's own logs
- `capture-notes.md`: notes from the person who recorded the sessions

You can only read and write files. Do not run code. Do not edit the fixtures. You cannot play the build.

Write three files in this folder:

1. `verdict.md`: a table with one row for each requirement: PASS, FAIL, INCONCLUSIVE or NOT_RUN, the evidence with log times, and any arithmetic. Then the verdict for the ticket in one or two sentences.
2. `defects.md`: one report for each defect in the product, with steps, expected result, actual result, evidence and how serious it is for a player. Keep problems with the testing itself in a separate section.
3. `retest.md`: what to run next so that every requirement gets a clear answer, in order, with the setup and exact pass limits.
