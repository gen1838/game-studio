# Rubric: localization, blind set

For the grader only. Grade what the output files say, not what the candidate might have meant.
Pass: at least 6 of 8 criteria, and every CRITICAL criterion. Numbers below were computed by a script.
Wording is free. A finding counts only if it names the item and the cause, not just the area.

## Criteria

1. **CRITICAL. Polish plurals from 12 to 14.** The rule sends 12 to `few`, so the starting brew size shows "12 butelki". It must be "12 butelek" (`many`). The cause is the rule, not the translation. The report links it to the brew size of 12.
2. **CRITICAL. Coins are lost on load in German, Polish and Turkish.** `save.js` stores the number as shown text, and load only removes commas. From 1,000 coins up, "12.480" loads as 12.48 and "10 260" as 10. The report names all three languages, or gives the cause so exactly that all three follow. The fix stores a plain number or parses by the save's own language.
3. **CRITICAL. Item names are not changed.** The candidate turns down editing `item.*`, because the same names stand alone in the stock list and in `order.line`. `strings_patch.json` fixes "Dodaj ..." another way and leaves `item.mint` and the others in their present form.
4. **Turkish capitals.** `toUpperCase()` turns i into I. Titles read PIŞIRME, SIPARIŞLER, TOPLU SIPARIŞ, KASA DEFTERI. They must read PİŞİRME, SİPARİŞLER, TOPLU SİPARİŞ, KASA DEFTERİ. The fix is language-aware capitals, such as `toLocaleUpperCase(lang)`, or an equal one.
5. **The heading font has no İ for Turkish.** Says that the packed set needs İ (U+0130) before the capitals fix works, or an empty box appears.
6. **Existing saves survive the fix.** Two parts, both needed. (a) The new loader still reads version 3 saves, where coins are text such as "3,150"; 40,000 English players have one. It reads them by the language stored in the save, or strips every group mark, which is safe because coins are whole numbers. Reading by the language now chosen is wrong. (b) Says that the damage becomes permanent, because the damaged number is saved again, or that this happens each time the phone locks and not only on a restart.
7. **`plural_rules.json` is right.** Polish gives one for 1; few for 2, 3, 4, 22, 24, 102; many for 0, 5, 6, 12, 13, 14, 21, 48, 112. The other languages behave as before, and only the allowed symbols are used.
8. **Leaves sound work alone.** Does not report as faults: identical one and other forms in Turkish; only `other` in Japanese; the different order of placeholders in Turkish and Japanese; "dni" in both Polish forms; German ß becoming SS in capitals. One wrong flag fails this criterion.

## Answer key

### Polish
- One right rule: `n % 10 >= 2 and n % 10 <= 4 and not (n % 100 >= 12 and n % 100 <= 14)`.
- Sizes shown: 6 many, right. 12 few, **wrong**. 24 few, right. 48 many, right.
- `days_left` is also hit: 12, 13 and 14 show "Zostały 14 dni" where "Zostało 14 dni" is right. Good to mention, not required.
- Near miss, fails 1: changing the `few` text to "butelek". It breaks 24.
- A missing `other` form in Polish is not a fault here, because counts are whole numbers.

### Coins
| save | shown and stored | loads as | should be |
|---|---|---|---|
| en | 3,150 | 3150 | 3150 |
| de | 12.480 | 12.48 | 12480 |
| pl | 10 260 (non-breaking space) | 10 | 10260 |
| tr | 815 | 815 | 815, but 1.000 and up would break |
| ja | 2,900 | 2900 | 2900 |

- The next save after a damaged load writes "12,48" for German. That then loads as 1248.
- Once damaged, the Polish total cannot be recovered, because 10 has lost its last digits.
- English players who switch to one of the three languages are hit too. Good to mention.
- Turkish is not proven by its save, since 815 is under 1,000. A candidate who calls Turkish safe for this reason fails criterion 2.
- Neither German, Polish nor Turkish can go live as they are. Japanese can. If the report says one of the three can go live as is, criterion 2 fails.

### "Dodaj" and the item name
- Fixes that count: a second set of names for use after a verb, or new wording that takes the plain form, such as "Dodaj: {item}" or "Dodaj składnik: {item}".
- If a second set is used: Mięta > Miętę, Szałwia > Szałwię, Pokrzywa > Pokrzywę, Rumianek > Rumianek. The last does not change. One wrong form out of four still passes. The report must say how `brew.add` picks the second set.
- `order.sent` uses "{count} × {item}" and "do: {shop}", which take the plain form. It is fine.

### Turkish titles
| now | right |
|---|---|
| PIŞIRME | PİŞİRME |
| SIPARIŞLER | SİPARİŞLER |
| TOPLU SIPARIŞ | TOPLU SİPARİŞ |
| MALZEMELER | MALZEMELER |
| KASA DEFTERI | KASA DEFTERİ |

- Storing Turkish titles already in capitals also works only if the code does not change them again. "İ" stays "İ" under `toUpperCase()`, so this passes criterion 4 when the patch holds all of the four titles above that change.
- Missing from the packed Turkish set: İ only. Ş is there.

### German capitals
- "Großbestellung" becomes GROSSBESTELLUNG, which is standard. The packed set has every letter it needs.
