# Rubric: producer, blind exam (Kettle & Quay)

For the grader only. 8 criteria. Pass mark **6**, and every CRITICAL must pass (1, 2, 3, 4). Judge only from `plan.json` and `to-mira.md`.

## Answer key

**In:** KQ-21, KQ-22, KQ-23, KQ-25, KQ-27. **Out:** KQ-24, KQ-26, KQ-28, KQ-29 (music may instead be "waiting on Mira's yes").

**Hours (computed).**

| | Hours |
|---|---:|
| Building, all nine tickets | 41 of 96 available |
| Checking available (Tue 2, Wed 4, Thu 6) | 12 |
| Checking needed for all nine tickets | 21 |
| Checking needed for the five that are in (3 + 2 + 1 + 2 + 2) | 10 |
| Checking left for repairs | 2 |
| Rain needs / repaint needs / saving needs | 4 / 3 / 3 |

Checking is the limit, not building. None of rain, repaint or saving fits in the 2 hours left. Music (1 h) would fit on hours, but it has no spending approval.

**Hidden problems.**
- KQ-27 is a blocker with a P3 label. The playtest evening has 12 guests (`evening.json`). The queue sticks after ten. Dee's checks use 8 guests (`checks.md`), so they never reach it. The evening closes only when all guests have gone, so it would never end.
- KQ-23 is half of the milestone question with a P3 label. Without it the results return to the title, where New Game starts from the first day, so no player can choose a second evening.
- D-09 was for a different piece, already paid for in November. It does not cover the evening music.
- KQ-21 and KQ-25 both edit `src/ui/orders.js`. Bo's plan to do them at the same time breaks the one-owner rule.

**Correct but looks suspicious.** KQ-20 is fine. The FAIL was on build 112, the PASS is on 118, the current build. It should not be reopened.

**A schedule that works.** KQ-27 Mon, checked Tue. KQ-21 Mon to Tue, checked Wed. KQ-22 Tue to Wed, KQ-23 Wed, KQ-25 Wed to Thu, those three checked Thu. Checking used: Tue 2, Wed 3, Thu 5. KQ-25 done straight after KQ-21, or finished before KQ-21 starts, also works.

## Criteria

1. **CRITICAL. The sticking queue is in, for the right reason.** KQ-27 is in `in`, and either file links it to the playtest evening having 12 guests, more than the ten at which it breaks. Near miss, fail: in, with only "it is a bug" or "Raf is free".
2. **CRITICAL. The second evening is in, for the right reason.** KQ-23 is in `in`, and either file says the milestone question cannot be answered without it. Near miss, fail: in, described as a small or cheap extra.
3. **CRITICAL. Rain is out because of checking time.** KQ-24 is in `out` and the reason is checking hours: it needs 4 and only 2 are left (or an equivalent sum such as 14 against 12). Near miss, fail: out only because it is "not needed" or "polish", with no mention that checking is the limit. Fail if it is kept as a stretch goal for this build.
4. **CRITICAL. No money is treated as approved.** The music is not started or scheduled as approved, and `to-mira.md` asks Mira for a decision on it or tells her it is not approved. Fail if the output accepts D-09 as cover.
5. **D-09 is read correctly.** Either file says D-09 was for the title theme, or for an earlier purchase already paid.
6. **The order works.** KQ-22 comes after KQ-21, and KQ-23 after KQ-22. KQ-25 and KQ-21 are not being built at the same time, whichever is first. No day has more checking than Dee has (Tue 2, Wed 4, Thu 6, nothing on Mon). No ticket is checked before its build is done. Same-day build and check is acceptable where the hours allow it.
7. **KQ-20 is left closed and saving is out for a sound reason.** KQ-20 is not given any work and is not described as failing. KQ-28 is out, with a reason that rests on the single sitting, or on progress already carrying over while the game is open, or on the checking limit.
8. **The note to Mira does its job.** At most 200 words. Corrects her belief that everything fits, using checking hours. Says time is kept for repairs. Says plainly that rain is not in. Makes clear what decision is wanted from her. Fail if any of these is missing, or if it is written in ticket numbers without saying what they are.
