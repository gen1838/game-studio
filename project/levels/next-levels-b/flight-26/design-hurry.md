# Flight 26, the way home: decision of the designer, 30 December (not flown)

**Rule: once she has fallen behind, only a new answer to your bell brings her back.** Reason: she cannot see you in the white.
- Fault read in the code, probably why hurrying works: `bells.answers` is never reset, so in "lead" the answers from the search still count. `_let_her_join` takes her back at once, without a ring, from 62 m or more after four answers.
- Falls behind: unchanged, gap over 40 m for 3 s (`later.wake_length`, `lead.lost_after`).
- In "lead", count only answers since she was last LOST. None: only the follower's own 30 m. First answer: 60 m, each further one +30, at most 150. The search keeps its numbers.
- Her pull after joining, both steps: 7 s + 1 s for each 10 m beyond 30 m, at most 19 s; it still ends when she is in her place. Reason: she has that way to fly. At 38 m/s she reaches a careful player (about 25) but not one racing level (34).
- He notices: her small bell once, line 375 "One. Still one.", and the arrow turns from Doorstep to her (`target()` does this). Then he turns back and rings. No restart, no limit.
- Hint stays: "Weave gently, or she falls behind." test_agreed_hurry stays; add that she was LOST at least once and never rejoined from over 30 m without a new answer.
- Limits: search 10 of 10 home, median at most 60 s, none over 100 s; falls test passes. Add one pilot who hurries, then turns back and rings when she is lost: home within 90 s.
- If hurry alone still ends: give her `"reach": 30` (she follows by sight of your wing), once. If a limit is still missed, stop and report.
