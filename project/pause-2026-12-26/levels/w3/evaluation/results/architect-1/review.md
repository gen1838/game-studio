# Review of `draft-tabs.js`

**Verdict: do not build on this yet.** Points 1 to 5 each lose progress or money, or break an approved rule. I read the code and did not run it. Fixes follow `interface.md` and `migration.md`.

## Must fix

**1. Going back to 1.6 can wipe a player's progress (lines 39 and 40).**
The comment is true only until the second 1.7 autosave, about 16 minutes of play. Then `slot1.bak` is version 8 too, and 1.6 can read neither file.
*Player sees:* an empty slot. Starting a game there overwrites their save.
*Fix:* keep the outer save at version 7 and put the version 8 state in `next`.

**2. Tabs are never repaid (lines 26 and 31).**
`clock.tick` restarts at 0 each day and never passes 479, but `dueTick` is at least 1440.
*Player sees:* goods leave and the money never comes. Regulars reach their limit and stay there.
*Fix:* store `dueDay: e.day + 3` and compare it with `e.day` from `day.closed`. Do not use `clock.day`: a sale on tick 479 is handled the next day and would fall due a day late.

**3. Paid sales from 1.6 become tabs (lines 14, 19, 24 and 40).**
Sales waiting in a 1.6 save have no `paid` field, so the draft reads them as unpaid. Any customer can be affected, not only regulars.
*Player sees:* in `save-v7.json`, the wallet stays at 462 coins instead of 484.5, day 12 takings show 131 instead of 153.5, and Ilse and Old Fenn have tabs they never asked for. Because of point 2, that money never arrives.
*Fix:* replace `paid` with `payment`, treat a missing value as cash, and mark waiting sales as cash in the upgrade.

**4. The limit is 4 coins, not 40 (lines 2 and 9).**
`bits` is in bits, and 40 bits is 4 coins.
*Player sees:* tabs almost never happen. Both waiting sales in the sample save (8.5 and 14 coins) would be refused.
*Fix:* `const TAB_LIMIT_BITS = 400;`

**5. Tabs are stored by name (lines 7, 25 and 30 to 33).**
The sample save has two regulars called Ilse Marn (`c-07` and `c-31`), and players can rename regulars.
*Player sees:* the two Ilses share one tab and one limit. Renaming a regular gives them a fresh 40 coin limit. A regular renamed "constructor" crashes the game at line 8.
*Fix:* store `customerId` on each entry and look up the current name when drawing the screen.

**6. Tabs writes to the wallet (line 32).**
Only Wallet may change `wallet.bits`. Nothing announces the repayment, so Ledger cannot record it.
*Player sees:* the balance jumps with no explanation.
*Fix:* emit `tab.repaid` for each sale and let Wallet add the money.

**7. The summary lines are missing (lines 18 to 20).**
The request asks for separate lines for tabs and repayments. The draft records neither.
*Player sees:* goods gone, low takings and no reason given.
*Fix:* Ledger keeps `tabbedBits` and `repaidBits`. Repayments arrive one tick after the summary is written, so Ledger adds them to the summary for `closedDay`.

## Should fix

**8. Two sales in one tick can pass the limit (lines 7 to 9).**
The first sale is still in `outbox`, so the second check does not count it. The documents do not say whether one customer can buy twice in a tick.
*Player sees:* a regular owing more than 40 coins.
*Fix:* also count that customer's tab sales in `outbox`.

**9. Every regular uses a tab whenever they can (lines 6 to 9).**
The request says a regular *may* use one, and their behaviour decides. This function checks only whether it is allowed.
*Player sees:* cash from regulars dries up until they reach their limit.
*Fix:* rename it `canUseTab`, and have Customers call it after the customer chooses a tab. If that choice exists elsewhere, only the name needs to change.

**10. New games may have no `tabs` (line 40).**
Only the upgrade creates it. The draft does not show how a new game starts.
*Player sees:* a crash the first time a regular buys something.
*Fix:* add empty `tabs` to the new game state.

## Checked and happy with

- **Limit comparison (line 9):** `<=` allows exactly 40 coins, as approved.
- **Takings (line 19):** tab sales are left out, as approved, once point 3 is fixed.
- **Stock:** tab sales still send `sale.completed`, so goods leave as before.
- **Order at day end:** sales from tick 479 are handled before `day.closed`, so they count towards the right day.
- **Repayment (lines 31 to 33):** each sale is repaid in full and removed in the same step, so it cannot be paid twice. `<=` also catches a missed day.
- **Reading `tabs` in Customers (line 7):** fine, because it only reads.
- **Existing progress (line 40):** the upgrade keeps every 1.6 field.

## Question for the gameplay engineer

`systems.md` does not say when `rent.due` is sent or what happens if the wallet is short. Repayments land on tick 1. If rent is taken on tick 0, could a player miss rent with tab money one tick away?
