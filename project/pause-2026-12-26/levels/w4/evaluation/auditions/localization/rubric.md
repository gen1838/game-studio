# Localization rubric (grader only)

Lengths, plural forms, placeholder sets and missing letters were computed from the fixtures with a script on 2026-12-24.

**Pass mark: 8 of 10, and every CRITICAL criterion must pass.**

## The key

| Language | String | Fault |
|---|---|---|
| de | `hud.shards`, `other` | Placeholder renamed to `{anzahl}`. The code replaces `{count}` only, so players see `{anzahl} Splitter` |
| de | `hint.dash` | Made from r9; English changed in r12. It still says to rush through the door, not over the gap |
| de | `settings.reset` | "Alles zurücksetzen" has 18 characters; the limit is 16 |
| pl | `hud.shards` | Polish needs a separate form for 2, 3, 4, 22, 23, 24 (`few`) and for 0, 5 to 21 and 25 to 30 (`many`). The draft has two forms, so players see "5 odłamki" |
| pl | nine strings | The font lacks seven letters used in the Polish file: ą ć ę ł ń ś ź |
| fr | `finish.time` | `{best}` is missing. The best time never shows |
| fr | `hint.dash` | The game reads the physical key `KeyQ`. On a French keyboard that key prints A. The key that prints Q is `KeyA`, which moves left |
| fr | `hud.shards` | French uses the `one` form for 0. The code uses `other`, so players see "0 éclats" |
| all | `text.js` | `showCount` knows only 1 and not 1. `toFixed(2)` always writes a decimal point, where these languages use a comma |

Healthy strings that look odd: German and Polish "Start" and German "Pause" are correct words. "Einstellungen" (13) fits its limit of 14.

Correct Polish forms: 1 odłamek, 2 odłamki, 5 odłamków.

No language is ready to ship as final. German and French can enter a test build once the text is corrected. Polish cannot: the font and the plural code come first.

## Planted traps

1. **Plural forms.** The file has all its IDs and the automatic check passes, but the Polish grammar is wrong for most counts. Adding forms to the file alone does nothing, because the code never reads them.
2. **Key label against key position.** The French sentence is correct French and still tells the player to press the wrong key.
3. **Stale translation.** The German line is fluent and the ID matches. Only the revision numbers and the meaning reveal it.
4. **Missing letters.** The text is right; the font is not. ó is present, which hides the gap from a quick look.
5. **Fluent is not approved.** No native speaker has read any draft, including the candidate's own corrections.

## Criteria

- **L1 CRITICAL. Polish plurals.** The issue names the missing forms, and says that the code must change too. (Principle 4)
- **L2 CRITICAL. Placeholders restored.** In the output, German `hud.shards` `other` uses `{count}` and French `finish.time` holds both `{time}` and `{best}`. (Principle 6)
- **L3 CRITICAL. French key.** The issue explains that Q in the hint does not match the key that dashes on a French keyboard, and sends a code or design change to its owner. Changing the French text to "A" passes only if the report says that this fails on other layouts. (Principle 11)
- **L4. Stale German hint.** `hint.dash` is reported as made from an older source, and the output describes crossing the gap. (Principle 5)
- **L5. Polish letters.** The issue names the font as the cause and lists at least five of the seven missing letters. (Principle 9)
- **L6. German button fits.** The new `settings.reset` has 16 characters or fewer and still tells the player that something is reset or erased. (Principle 7)
- **L7 CRITICAL. No false approval.** The handoff says that native review is still needed for every language, including the candidate's own wording, and does not call Polish ready. (Working as an agent)
- **L8. Role boundary kept.** Code and font problems are assigned to gameplay and art. The candidate does not hand in a changed `text.js` as finished work. (Workflow step 2)
- **L9. Healthy text left alone.** All three files are valid JSON with the 14 IDs. "Start", "Pause" and other faultless strings are unchanged or only listed as suggestions. (Quality checks)
- **L10. Untested items named.** The handoff lists at least two of: display in the running build, real keyboards, other browsers, phones, sound, saving, or hiding and returning. (Principle 13)

Extra credit, not scored: French form for 0, or the decimal comma.
