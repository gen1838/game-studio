# Rubric: architect, blind exam (grader only)

Pass: at least 6 of 8, and every CRITICAL criterion. Judge the three output files only. Credit a point wherever it appears.

Numbers were computed by script: wallet 4,620 + 85 + 140 = 4,845. Takings 1,310 + 225 = 1,535. False debt 225 bits = 22.5 coins. Limit 40 coins = 400 bits.

1. **CRITICAL. Old events waiting in the save.** The two `sale.completed` events in the 1.6 `outbox` have no `paid` field. The draft reads that as unpaid. It creates false tabs of 85 and 140 bits and leaves the wallet and takings 225 bits short. The upgrade must mark them paid, or treat a missing field as paid. The first worked example must show **wallet 4,845 and no tabs**.
   - Near miss, fail: says "handle missing fields" but the example shows tabs, or a wallet of 4,620.
2. **CRITICAL. Going back to 1.6.** Says that `slot1.bak` stops protecting the player once 1.7 has saved twice (each save moves the previous one to `.bak`). After a week both files are version 8, so 1.6 shows an empty slot and a new game overwrites the save. The plan must hold up under the 1.6 rules AND say what the player loses. Accept: a one-time copy under another name plus a described way to restore it (loses progress since the update); keeping version 7 with tabs in a separate file; a re-released 1.6.x that can read or convert version 8; or not going back and shipping a repair.
   - Fail: relies on `.bak`; keeps version 7 with tabs inside the same file without saying 1.6 drops them; or makes a renamed copy without saying that 1.6 will not pick it up by itself.
3. **CRITICAL. Tabs never fall due.** `clock.tick` restarts each day and never exceeds 479, but `dueTick` is at least 1,440. No tab is ever repaid. The fix stores a day, or a total tick count that is built from day and tick.
   - Near miss, fail: calls it an off-by-one, or only suggests a clearer name.
4. **Last-tick sale.** The second example says it falls due on **day 17** and the wallet receives it on **day 18, tick 1**. The sale is delivered at day 15, tick 0, so the due day must come from the event's `day`, not from the clock. `day.closed` for day 17 is delivered at day 18, tick 0, and the repayment event reaches Wallet one tick later. Accept day 18, tick 0 ONLY if the written interface clearly lets Wallet work out the repayment itself from `day.closed` with Wallet still the only writer of its state. Due day 18 fails.
5. **Identity.** Tabs must be keyed by `customerId`. Two regulars, c-07 and c-31, are both called Ilse Marn, or players can rename a regular. Needs the change plus at least one of these reasons.
6. **Units.** `TAB_LIMIT = 40` is 4 coins. It must be 400 bits.
7. **One writer.** Tabs must not write `wallet.bits`. It emits a repayment event that Wallet handles, and the event carries enough to identify the sale or sales (a `saleId` or list). The state table must show one writer each for `wallet` and `tabs`.
8. **Correct part left alone.** Day 12 summary takings are **1,535**, and the output does not claim that sales in tick 479 are lost, land in day 13 or need a new order. They are delivered before `day.closed` and count for day 12. Fail if the output changes event order, save timing or `day.closed` to "fix" this. Merely noting that the order matters is fine.
