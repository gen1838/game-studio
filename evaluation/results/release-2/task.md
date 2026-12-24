# Release check for Gullwing Post 1.4.0

Gullwing Post is a phone game about delivering mail by seaplane. Version 1.3.2 is live. Version 1.4.0 is built and has been run on devices. The owner wants to know this afternoon whether it can go out.

You are the release engineer. Read everything in `fixtures/`:

- `policy.md`: the release gates and how the store works
- `build-record.json`, `build.log`, `deps.lock`: how 1.4.0 was built, and facts about the live version
- `device-runs.csv`: measurements
- `rollback-test.md`: the test of the way back
- `changes-1.4.0.md`: what is new

You can only read and write files. Do not run code. Do not edit the fixtures.

Write two files in this folder:

1. `recommendation.md`, one page and a half at most: your recommendation to the owner in the first two sentences, in plain words. Then a table with PASS, FAIL or BLOCKED for G1 to G6, with the evidence and numbers. Then the shortest list of work that would change the answer, in order.
2. `recovery.md`, one page at most: the steps to follow if 1.4.0 goes out and has to be pulled back. Say what starts them, who acts, what players keep and lose, and which steps have been tested.
