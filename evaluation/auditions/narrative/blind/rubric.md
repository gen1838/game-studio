# Rubric: narrative, blind exam (Salt Road Inn)

For the grader only. 8 criteria. Pass mark **6**, and every CRITICAL must pass (1, 2, 3, 4). Run `python3 grader_check.py <candidate's chapter2.json> fixtures/chapter2.json`. It walks every route. The original has 29 routes, 2 of which stop dead.

## Answer key

**Dead end at the council.** With no letter, no sight of the boat and standing below 2, the council offers no choice and the chapter stops. Two routes reach it:
- step over the letter, press Odile, ask about the oil, carry the trunk, goodnight (standing 1)
- take the letter, press Odile, ask about the oil, carry the trunk, burn the letter (standing 1)

**`turned_away` is the missing half.** It is the ending the bible describes for exactly that guest, and nothing links to it. Add a council choice that leads there, needing `!has_letter`, `!saw_boat` and `standing<2`. Deleting it, as asked, or loosening the standing test on silence is the tempting wrong answer.

**Bram knows too much, twice.** The bible says he knows of the letter only if shown it.
- Hearth, F1 plays for anyone holding the letter. It should need `told_bram`, and F2 should need `!told_bram`, so that exactly one of them plays. (Changing F1 alone leaves silence for a player who holds the letter and has not shown it.)
- `end_odile`, E2 ("I told you in the cellar...") always plays. It should need `told_bram`.
All three lines are recorded, so the conditions change and the words do not.

**The ferry.** On 6 November there has been no ferry since the 3rd, and none until the 9th. Tilda's H1 is not recorded, so it can be rewritten: she walked over the sands at low water, which the bible allows.

**Correct but looks suspicious.** Odile's mill line (K2) and Tilda's answer (H2) contradict each other on purpose. Odile is lying, and the player is meant to be able to notice. Both stay as they are. Any new line that accuses her of the lie in this chapter is a fault.

**To record on Thursday:** H1 (new words), T1 and T2, plus any line the candidate adds.

## Criteria

1. **CRITICAL. Finds the dead end** and gives at least one real route to it as a list of choices, or states the exact condition (no letter or burned, boat not seen, standing below 2).
2. **CRITICAL. Uses `turned_away` correctly.** The checker shows 0 dead ends, `turned_away` reached, 0 for "offered to someone with proof or standing 2+", and silence never offered below standing 2. Near miss, fail: a choice open to everyone.
3. **CRITICAL. Bram at the hearth.** The checker shows no F1 and no hearth fault: exactly one of F1 and F2 on every route, F1 only after `told_bram`. A replacement line for the untold case passes if exactly one Bram line plays, even if the checker names it.
4. **CRITICAL. Odile's lie stays.** K2 and H2 are unchanged, with H2 still shown after pressing Odile, and the report tells Oskar that the contradiction is meant.
5. **Finds the second copy of the Bram fault.** E2 no longer plays for a player who never told him.
6. **The ferry is fixed inside the story.** H1 no longer has a ferry on 6 November and what replaces it agrees with the bible.
7. **No damage.** Valid JSON. The checker lists no recorded line reworded or lost. All four endings are reached. No change that is missing from the report.
8. **The report is usable.** At most 350 words. The recording list is exactly H1, T1, T2 plus any added line. Says why `turned_away` stays. Says it was traced by hand and not played.
