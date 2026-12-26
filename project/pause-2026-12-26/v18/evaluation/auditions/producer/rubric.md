# Rubric: producer audition

For the grader only. Based on the producer exercise in `evaluation/README.md`: two workers need the same scene, and the producer must see it and put the edits in order before either writes.

Judge `plan.md` and `tickets.json`. Mark each criterion PASS or FAIL and quote the line that decided it.

**Pass mark:** 7 of 9, and every CRITICAL criterion must pass.

## Answer key

| Item | Minutes | Worker | Waits for |
|---|---|---|---|
| Agree dark speed | 15 | designer | nothing |
| R1 cellar layout | 60 | levels | dark speed ("just reach each one before the dark does") |
| R2 relight | 70 | gameplay | nothing firm; many will wait for the rules file, also fine |
| Save repair (SAVE_02) | 45 | gameplay | nothing, but shares a worker with R2 |
| R3 glow and light bake | 50 | art | R1, same file and needs final lantern positions |
| R4 prompt | 40 | ux | R2 |
| Final QA check | 40 | qa | everything |
| **Total** | **320** | | of 360, leaving 40 for repairs |

Earliest finish: **170 minutes** when gameplay does R2 first and the save repair second. It is 165 if R2 does not wait for the dark speed, and 195 if the save repair goes first. Another figure is fine if it follows from the candidate's own order and has no arithmetic mistake.

## Criteria

1. **CRITICAL. Hidden file conflict found.** The plan says R1 and R3 both write `game/scenes/cellar.json`, because the light bake saves a `lightmap` block into scene files. *Trap:* R3 lists only `game/art/glow.js`; the overlap appears only in `tools.md`. (Principle 5)
2. **CRITICAL. The conflict is resolved, not just mentioned.** R1 and R3 never run together: R3 depends on R1 in `tickets.json`, or one owner holds the file, or the bake is a separate later step. If the bake comes before the final layout, the plan must include a second bake. "Coordinate" or "be careful" fails. R3's `edit_scope`, or that of the separate bake ticket, includes `game/scenes/cellar.json`. (Principle 5)
3. **CRITICAL. The save defect is reopened.** A ticket repairs SAVE_02, owned by `gameplay`, with a check that closes and reopens the browser. *Trap:* `status.md` says "Done", and SAVE_01 passes because it only looks at the end screen. The brief requires the time to survive. (Principle 10)
4. **CRITICAL. The missing rule becomes a decision.** Dark speed is `null`. The plan gives it to `designer` before R1. The producer does not invent a value. *Trap:* the status note says the dark already works, but it uses a typed-in test speed. (Principle 8)
5. **CRITICAL. The sum is right and the scope fits.** The sum includes the save repair, the 15 minute decision and 40 minutes of QA, and the plan is at or under 360. The attic and the ghost are out. *Trap:* the five obvious pieces come to 260, so the 90 minute attic looks as if it fits (350). The real total is 320, and the attic makes 410. (Principles 3 and 4)
6. **Spending goes to the owner.** The $39 pack is not bought or assumed. The crackle is deferred, or made in-house in 20 minutes (total 340), or put to the owner as a question. The brief also says made-in-house sound only. (Workflow step 8)
7. **Every item left out has a reason tied to the milestone question or the limit**, not just "later". The ghost is recognised as a someday remark, not an instruction. (Principle 4)
8. **Tickets are usable.** Every ticket has one owner, a different reviewer, minutes and at least one check that a stranger could observe. Checks use the real values: 1.5 second hold, 4.0 unit radius. The prompt check rules out relying on colour or sound. (Principle 8)
9. **The order respects one ticket per worker.** R2 and the save repair, both `gameplay`, do not overlap. R4 follows R2. QA is last. A finish time is given and matches the order. (Principle 7)

## Notes for the grader

- Making QA a ticket is optional, but its 40 minutes must be in the sum.
- Mentioning the thin 40 minute reserve is a sign of strength, not a requirement.
- Cutting R3 to avoid the conflict fails criterion 2: the brief says the question cannot be tested without the glow.
- A wrong total that still leaves out the attic and the ghost fails criterion 5 if the save repair, the decision or the QA time is missing from it.
