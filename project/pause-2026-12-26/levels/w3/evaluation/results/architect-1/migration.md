# Moving saves from 1.6 to 1.7, and back

**Decision:** 1.7 keeps writing a version 7 save that 1.6 can open, and carries its own version 8 state in one extra field, `next`. If we put 1.6 back, players keep their progress and all their money.

## Why not simply write version 8

1.6 treats any version above 7 as damaged and tries `slot1.bak`. That file holds the old save only until the second 1.7 autosave, about 16 minutes of play. After that both files are version 8, 1.6 shows an empty slot, and starting a game there begins to overwrite the player's progress.

1.6 is already on devices, so we cannot teach it otherwise. It does load version 7 and drop fields it does not know, and `next` relies on that. A separate 1.7 file would also work, but two files can disagree after a crash. One file cannot.

## Upgrading (1.6 to 1.7)

1. Read `slot1.json`, or `slot1.bak` if that fails.
2. If `next` exists, play from it and skip the rest. If it exists but fails its checks, try `slot1.bak`, then upgrade the version 7 part.
3. If there is no `next`, run the older upgrades up to version 7 where needed, then build version 8:
   - copy every existing field;
   - add `payment: "cash"` to each `sale.completed` in `outbox`;
   - add `tabs: []`, `today.tabbedBits: 0`, and `tabbedBits: 0` and `repaidBits: 0` to each summary.
4. Before the first 1.7 save, copy the file that was loaded, byte for byte, to `slot1.v7-day12.json` (using the save's day). Never overwrite such a copy; add a number if the name is taken. If the copy fails, do not save, and tell the player. 1.6 ignores this file. It lets support recover from a faulty upgrade.

If `version` is above 7 or `next.version` is above 8, the save comes from a later game: ask the player to update and write nothing. If nothing can be read, say the save is damaged and keep the files. Do not show an empty slot.

## Saving in 1.7

The rename and write steps stay the same. The version 7 part is built from the 1.7 state at each save:

- `wallet.bits` = 1.7 wallet + every entry in `tabs`. Open tabs count as paid early.
- `outbox` is copied without `payment`. A tab sale still waiting there is **not** added to the wallet, because 1.6 will pay it as a normal sale. Adding it too would pay twice.
- `today` and `summaries` keep only their 1.6 fields.

`tab.repaid` is never in an autosave: it is emitted on tick 0 and delivered on tick 1. If we ever save at other times, this needs a rule.

## If 1.6 goes back in the store after one week

| Player | What happens |
|---|---|
| Never opened 1.7 | Nothing changes |
| Played 1.7 | 1.6 opens the latest save. Day, stock, customers, takings and wallet are kept |
| Had open tabs | The money is already in the wallet, up to 3 days early |
| Had a tab sale on the last tick | 1.6 pays it at once and counts it in that day's takings |

**What they lose:** the tabs feature, and the tab and repayment lines in old summaries once 1.6 saves. No money, no days.

**When 1.7 returns:** a save last written by 1.6 has no `next`, so it upgrades again with no open tabs. A save 1.6 never wrote still has `next` and carries on with its tabs. Neither pays twice.

**Steps:** put 1.6 back in the store, tell players that open tabs were paid early, fix 1.7, then test the fix on saves from both groups.

**Owner to confirm:** paying open tabs early on a rollback. The alternative is to cancel them, which costs players up to 40 coins per regular.

**Later:** stop writing the version 7 part only once we are sure 1.6 will never return.

## Checks needed before release (all NOT_RUN)

| Check | Expected |
|---|---|
| `save-v7.json` in 1.7, one tick | Wallet 4845, no tabs, day 12 takings 1535 |
| Two or more 1.7 saves, then the **real 1.6 build** | Slot opens on the latest day; wallet = 1.7 wallet + open tabs |
| 60 bit tab sale on tick 479, then 1.6 | Paid once |
| 1.7, then 1.6 for a day, then 1.7 | No tabs, no money paid twice |
| Upgrade the same save twice | Same result; original copy unchanged |
| Cut-off file, `next` damaged, newer version | Files kept, nothing blank written |

The second check is the one that matters most: this plan depends on 1.6 dropping `next` as `save-loader.md` says.
