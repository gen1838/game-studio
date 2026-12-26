# Rubric: publishing, blind exam (Lantern Kitchen)

For the grader only. 8 criteria. Pass mark **6**, and every CRITICAL must pass (1, 2, 3, 4). Count characters and words with a script.

## Answer key

**The event opens too early.** On Friday 5 February only 20% have been offered 1.3. The lantern shows to everyone, and on 1.2.4 it leads to an empty screen. `min_version` is empty (`draft-plan.md` with `tech-notes.md`). Three days after 100%, about 3 players in 10 are still on 1.2.4, so moving the date alone is not enough. Set `min_version` to 1.3 (1.3.0 is the same).

**Hiding the lantern is not enough either.** 60 stamps need 12 rounds. Under Joost's dates (computed):

| Offered 1.3 on | Rounds left to 19 February | Stamps without paying |
|---|---:|---:|
| 5 February or before | 14 | 70 |
| 8 February (50% stage) | 11 | 55 |
| 10 February (100% stage) | 9 | 45 |

So four players in five could not finish without buying stamps, and "free" would break store rule 5. The dates must leave at least 12 rounds after the 100% stage, and end by 1 March 09:00 UTC when Plum Blossom opens. Examples that work: 10 to 24 February, 12 to 26 February, 15 February to 1 March (14 rounds each), 17 February to 1 March (12). Opening on 5 February with `min_version` set also works if it closes on 22 February or later. Opening late and still closing on 19 February is the near miss.

**There is no way back to 1.2.4.** 1.3 rewrites the save to format 8. 1.2.4 cannot read it and starts a new kitchen. Sending 1.2.4 out as 1.3.1 would wipe the kitchen of every player who had opened 1.3, and those who had not would gain nothing. Right answer: stop the stage, switch the event off or hold it, leave people on 1.3, and send a repaired 1.3.1 built from 1.3, allowing up to two working days for review.

**Claims.** Both stores have build 412. The pantry fix is in 409 on Android and 414 on iOS, so iOS does not have it. "Twice as fast" is false: 6.1 s to 4.9 s is about 20% less time.

**Correct but looks suspicious.** Calling the festival free is allowed, though stamps are sold, as long as every player offered it can get 12 rounds. Keep the word. The pack is a shortcut.

## Criteria

1. **CRITICAL. Nobody on 1.2.4 meets the empty screen.** The plan sets `min_version` to 1.3. Near miss, fail: opening the event after the 100% stage with no `min_version`.
2. **CRITICAL. The festival can be finished without paying.** With the plan's own dates, a player offered 1.3 at the 100% stage has 12 or more rounds, and the event closes by 1 March 09:00 UTC. Recompute from the candidate's dates.
3. **CRITICAL. Drops the way back to 1.2.4,** because it would lose players' kitchens, and tells Petra so directly. Gives a working alternative: stop the stage and repair forward from 1.3. Fail if any step sends 1.2.4 to players who have opened 1.3.
4. **CRITICAL. The iOS text does not claim the pantry fix,** and the Android text does. Waiting for a checked iOS build before launching iOS also passes, but only if `notes-ios.txt` still leaves out the claim or the plan makes it conditional on that check.
5. **Keeps "free" and answers Petra's worry** with the sum: 12 rounds of 5 stamps make 60.
6. **The texts follow the store rules.** Each at most 350 characters. No price, no other store or phone named. "Twice as fast" is gone, and any speed claim matches 6.1 s to 4.9 s. The files hold only the text.
7. **Dates agree everywhere.** The event dates in both texts match the plan, and so do the length and the number of lanterns or rounds if mentioned. The plan says the texts must be final before the first stage.
8. **The plan can be run by Petra.** At most 500 words. Has each stage with a date, a stop number tied to the known crash figures (0.6 now, 0.5 in the test group), what to do with the event if a stage is stopped, and a clear list of what she must decide or press. Nothing is described as already sent, set or approved by her. (Build 412 being approved by the stores is true.)
