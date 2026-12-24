# LOC_03 handoff: German, Polish and French

German and French can go into the next build for testing. Polish cannot be shown until the font is extended. No language is approved for public release, because no native speaker has read any of them.

| Language | Next build | Why |
|---|---|---|
| German | Ready for testing | Fixed a broken shard counter, a reset label that was too long, and a dash hint that described an old door. The new hint is my draft. |
| French | Ready for testing | The dash hint now names A, the key that dashes on a French keyboard. The missing best time is back. The shard counter now reads correctly at 0. |
| Polish | **Not ready** | The font lacks ą ć ę ł ń ś ź, which damages 9 of 14 strings. The text file is ready, and the shard counter now works for every number. |

## Needed from others

1. **Art, before Polish is switched on:** add the Polish letters to `ui.woff2` (issue 1). Non-breaking spaces for French can go in at the same time (issue 12).
2. **Gameplay:** show the player's own key name in the dash hint (issue 3). Until then, French text on a non-French keyboard names the wrong key. Number format and plural rules are smaller (issues 11 and 8).
3. **Producer, before release:** name a native reviewer for each language, and decide between formal and informal address: German uses *du*, French *vous* (issue 13). Assign someone to extend the automatic check. It passed these drafts because it only looks for missing and empty strings (issue 14).

## Checked, by searching the files

- Placeholders match the English in all three files.
- Every string is within its character limit. For strings with values, I measured the text with the placeholder names in it.
- Every German and French character is in the font list. Polish fails, as above.
- Every `from` matches the English revision.

## Not tested

- The files in a running build, including whether they load
- Width on screen: the limits count characters, not pixels
- The dash hint on real German, Polish and French keyboards
- The actual font file; I only had its character list
- Whether the wording is natural and right for each scene
- Text scaling, small screens, saving, and leaving and returning to the game
