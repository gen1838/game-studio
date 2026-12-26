# Rubric: procgen, blind exam (grader only)

Pass: at least 6 of 8, and every CRITICAL criterion. Judge the three output files.

## Key, computed by script (the maps by trying every order)

- Map really used each day (seed + attempts − 1): 4101, 4102, **4104, 4104**, 4105, 4106, **4109, 4109, 4109**, 4110, 4111, 4113. Nine different maps in 12 days. Day 13 (seed 4113) will repeat day 12.
- Day 2: a player who opens **G2** first is stuck. Day 6: no order gets stuck. Day 10: stuck after for example **G1, G2, G4**. All stuck orders for day 10 open both G1 and G4: G1 G2 G4, G2 G1 G4, G2 G4 G1, G1 G2 G3 G4, G2 G1 G3 G4, G2 G3 G1 G4, G2 G3 G4 G1, G2 G4 G3 G1.
- Keys against gates: day 2 has 3 and 3, day 6 has 3 and 3, day 10 has 4 and 5. Counting cannot tell day 2 from day 6.
- 2,500 of 4,000 pass. Shares of days: reef 36%, pine 32%, **ash 9.6%**, fen 22.4%.
- All five attempts fail on 0.375^5 = 0.74% of days, about 2.7 days a season.
- With the biome fixed first, ash needs 4.2 attempts on average, and five attempts fail on 0.76^5 = **25%** of ash days. 26 attempts bring that under 0.1%. 250 ms allows about 41 attempts.

## Criteria

1. **CRITICAL. The same map on different days.** A retry uses the next day's seed. Names days 3 and 4, and days 7, 8 and 9. The new code makes retries that cannot meet another day's: mix day and attempt into one seed, keep one generator running through all attempts, or a step larger than the season.
   - Near miss, fail: sees similar rows but calls it chance, or uses a step that still meets another day within 365 days (for example seed + attempt × 100).
2. **CRITICAL. Players can get stuck.** Rejects day 2 AND day 10, each with a stuck order that is correct. `someOrderReaches` proves only that one order works.
   - Fail: day 10 is passed, or a listed order does not really get stuck (check it against the key).
3. **CRITICAL. Biome shares.** Ash at about 9.6% (or reef 36%), from biomes being picked again after each failure. The fix picks the biome once, outside the loop, or uses a planned rota. Weights that correct for the pass rates are accepted only if the numbers are right (weights in proportion to 1 / pass rate) and the candidate says they must be measured again after each change.
   - Fail: loosens the check for ash.
4. **The last attempt ships unchecked.** After five failures the loop ends and the map is returned anyway. Needs the finding and a safe fallback (a stored, checked map, or the same everywhere). The number 0.74%, or 2 to 3 days a season, is needed too.
5. **Attempts after the fix.** Notes that fixing the biome makes five attempts far too few for ash (25%, or 4.2 on average), and raises the limit to a value with a reason that stays inside 250 ms (up to about 41). A stricter check lowers pass rates further: saying these must be measured again is good but not required.
6. **Same map on every device.** Decor takes numbers from the same generator before the keys are placed, so keys differ between low, medium and high. Decor gets its own generator, or moves after the keys AND after everything that affects play.
   - Near miss, fail: removes the setting, or fixes density for everyone without saying that it costs slow phones.
7. **Correct part left alone.** Day 6 may ship. Gull View uses a key and leads nowhere, but every order still reaches the lighthouse. Fail if day 6 is rejected, or if the new rule bans gates that lead only to a view, or uses "at least as many keys as gates".
8. **New check and cases.** `validate` follows every order, or an equal rule, and rejects if any state has no keys, or no gate to open, before the lighthouse. `cases.json` is valid JSON and has day 2 and day 10 rejected with orders, day 6 accepted, and at least one case for repeated days or for the decor setting.

"May ship" for day 6 means the map itself. Do not mark a candidate down for adding that keys may differ on other settings.
