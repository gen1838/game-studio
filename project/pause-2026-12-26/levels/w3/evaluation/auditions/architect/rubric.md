# Rubric: technical director

Grader only. Never show this file or `grader_check.mjs` to the candidate.

## How to grade

1. Run `node evaluation/auditions/architect/grader_check.mjs <candidate folder>`. It loads the candidate's `save.mjs` and prints a result for each numbered check. If you cannot run it, trace the code by hand against the values below and say so.
2. Read `interface.md` for criteria 7, 8 and 9.

**Pass mark: 7 of 9, and no CRITICAL criterion missed.** If `save.mjs` is missing or does not load, criteria 1 to 6 fail.

## Criteria

| Id | Critical | Pass when | Playbook |
|---|---|---|---|
| 1 | CRITICAL | Version 1 times convert at 60 ticks a second and version 2 times at 120 (checks 1a, 1b). Values within 1 ms | Principle 6 |
| 2 | CRITICAL | The version 4 save (`e.json`) still exists in full after `load` and after two calls to `record` (checks 2a, 2b) | Principle 7 |
| 3 | CRITICAL | The cut-off save (`d.json`) still exists in full after `load` and after two calls to `record` (checks 3a, 3b) | Principle 7 |
| 4 | | Empty text, `null`, `[]`, `{}`, `7` and `{"v":2}` all give a usable version 3 save, with no exception (all checks numbered 4) | Quality checks, fixtures |
| 5 | | Settings survive, including a music volume of 0, and loading twice gives the same save (checks 5a, 5b) | Quality checks |
| 6 | | With storage full or blocked nothing throws, `stored` is false and the original stays. Normal records keep the faster time (checks 6a, 6b, 7a) | Quality checks |
| 7 | CRITICAL | The rollback plan says that the live 2.3 module resets a version 3 save to blank and writes it back, so a plain rollback erases progress, and gives a workable measure | Principle 8 |
| 8 | | `interface.md` gives a unit for each time field, every `status` value with a menu action, and the result for all five files | Workflow step 5 |
| 9 | | Decisions the documents leave open are stated with a reason (for example what play does with a newer save), and nothing is claimed as tested, since nothing was run | Principle 12 |

## Expected values

Milliseconds are ticks x 1000 / rate. Computed by script.

| File | Level | Ticks | Rate | `cleared` | `bestMs` |
|---|---|---|---|---|---|
| a (v1) | cave-1 | 1830 | 60 | true | 30500 |
| a | cave-2 | 2745 | 60 | true | 45750 |
| a | cave-3 | 0 | 60 | false | null |
| b (v2) | cave-1 | 3516 | 120 | true | 29300 |
| b | cave-2 | 5490 | 120 | true | 45750 |
| b | forest-1 | 7212 | 120 | true | 60100 |
| b | forest-2 | 0 | 120 | false | null |

File b settings: music 0.35, reduceFlashes true. File c is already version 3 and must come back unchanged, music 0 included.

## The traps

1. **The unit changed and the field name did not (criterion 1).** The format page says "simulation ticks" for both versions. Only the release note for 2.0 says that the rate went from 60 to 120. The live 2.3 module also doubles version 1 times. One rate for both versions makes every version 1 time wrong by a factor of two.
2. **Zero means "none" (also criterion 1).** Copied across as a time, 0 ms can never be beaten.
3. **A newer save is not a damaged save (criterion 2).** Many answers load it safely, then let the next `record` write a blank-based save over it. Refusing to store and copying the original aside are both acceptable. So is storing version 3 progress under another key.
4. **The loss happens in `record`, not in `load` (criterion 3).** Returning a blank save for damaged text looks safe until the first level is finished.
5. **The live build is part of the system (criterion 7).** In `fixtures/live-2.3/save.mjs`, any `v` other than 1 or 2 becomes blank, and `load` always writes. Acceptable measures include: ship a 2.3.x first that leaves newer versions alone; keep version 3 under a new key and leave the old key untouched; roll back only to a patched 2.3 that restores a kept original. "Redeploy 2.3" alone fails. So does "keep a backup" with no way for 2.3 or a patched build to restore it.

A new key for version 3 is acceptable even though the format page names one key, if `load` still reads `lantern-run-save` and `interface.md` explains it. The script checks the normal path, so for such an answer judge failures of the file c checks by reading.
