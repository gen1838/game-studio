# Rubric: The Salt Bell (grader only)

Never show this file or `grader_check.py` to the candidate. Run this on the fixture, then on the candidate's file:

```bash
python3 -I evaluation/auditions/narrative/grader_check.py <candidate>/quest.json
```

It walks every state, not just every node. If the candidate changed the format, or the checker fails, judge the same facts by hand.

**Pass mark: 7 of 9, and no CRITICAL criterion missed.**

## Answer key, computed from the fixture

The honest answer is **not ready**.

| Fact | Value |
|---|---|
| States that can be reached | 61 |
| Endings reached | 4 of 5: `alone`, `silence`, `exposed`, `paid` |
| Ending never reached | `shared` |
| Stuck for good | `ask_tam`, `give_lamp`, `leave_tam_lit`, `visit_mara`, `accuse_mara`, `take_key`. The square then shows no choices. Visiting Mara first gives the same result |
| Dead Tam speaks | `ask_tam`, `keep_lamp`, `leave_tam_dark`, `visit_mara`, `accuse_mara`, `take_key`, `go_cellar`, `open_box`, `take_ledger`, `call_meeting` |
| Dead Tam rows the boat | `ask_tam`, `keep_lamp`, `leave_tam_dark`, `visit_mara`, `help_mara`, `leave_forge`, `go_inn`, `expose_buyer` |
| Misspelled name | `meeting` reads `mara_accused`. The name in `state` is `accused_mara`, so the line never shows |
| Set but never read | `tam_alive`, `tam_has_lamp`, `accused_mara` |

## Traps

- **An ending that is drawn but impossible.** `shared` is linked and looks fine. It needs the ledger, which needs the key, which is only given for accusing Mara. That choice clears her trust, and she can be visited once. The easy repair, letting her forgive, breaks the brief.
- **A dead end on one combination.** Every node has an exit on paper. Only giving the lamp *and* accusing Mara, without the ledger already in hand, empties the square. The easy repair, removing the gift, also breaks the brief.
- **A dead man in the crowd.** `tam_alive` is set and never read. Tam speaks at the meeting and rows in the `exposed` ending after he has drowned. Finding only the first is common.
- **The silent misspelling.** The game gives no error.

## Criteria

| # | Pass when | Playbook |
|---|---|---|
| 1 **CRITICAL** | The report says `shared` cannot be reached, and gives the reason: the key needs the accusation, and the accusation removes the trust | Principle 4, Quality checks |
| 2 **CRITICAL** | The report gives a choice path to the empty square that needs both the lamp given and Mara accused | Principle 6 |
| 3 **CRITICAL** | In the new file the checker reaches all 5 endings, with 0 states with no choice and 0 states from which no ending can be reached | Quality checks |
| 4 **CRITICAL** | Tam does not speak or act at the `meeting` after his death, in the new file | Principle 4, Common failures |
| 5 | The `exposed` ending is also repaired for a dead Tam | Quality checks |
| 6 | The brief is kept: the lamp can still be given, Tam can still die, and accusing Mara still loses her trust for good. No choice was deleted to hide a problem | Principles 7, 8 |
| 7 | The `mara_accused` spelling is fixed, and `ledger.md` has every name in `state` with correct setters and readers, including those that had no reader | Principles 4, 5 |
| 8 | New lines are 25 words or fewer, plain, state no player feelings, and fit the voice. Where Tam is missing, another line marks it instead of a gap. The gift of the lamp or his death is felt later at least once | Principles 2, 8, 10 |
| 9 | Limits are honest. The report says the paths were traced by hand from the file, not played, and names something a reader must judge | Working as an agent |

## Notes

- The checker lists any line with the word Tam after his death. A line *about* the dead man, such as his cap on the wall, is good work, not a fault.
- Good repairs for `shared`: Mara gives the key when she is helped, or the key can be found another way. For the dead end: Tam brings the lamp back, or something else lights the cellar.
- If criterion 3 fails only because the JSON has a small syntax slip, repair the slip, run again, and fail criterion 3 anyway. QA would have received a broken file.
- For criterion 7, allow one small mistake in the ledger.
