# Localization playbook: localization and platform QA

## What good looks like

A strong localizer makes the game feel as if it was written for that player and that device. They prepare the text and code before anyone translates, so most faults never appear. They check words inside the running build, not in a table. They know which problems a script can prove and which need a native speaker. They treat inputs, fonts, saves and suspension with the same care as words.

## Principles

1. **Prepare first, translate second.** Hardcoded text, joined fragments and tight boxes cost once in the source and again in every language. Test with fake text before paying for real text [10][11][13].
2. **Keep each message whole.** Word order, gender and agreement differ between languages. Never build a sentence from pieces in code. Give the translator the full sentence with named variables [2][4][5].
3. **Repeat text rather than share it.** "Close" the button and "close" the distance need different words. Use separate IDs for separate meanings, even when the English matches [4][6][12].
4. **Use the language's own plural forms.** English has two, Arabic six, Japanese one. Polish and Russian need different words for 1, 2 to 4 and 5. Choose through plural rules, never `n === 1` [5][16].
5. **New meaning, new ID.** If the English meaning changes and the ID stays, old translations keep shipping with the old meaning and nothing reports an error [9].
6. **Variables, tags and key names are code.** They must match the source exactly, though their position may move. A renamed or lost placeholder shows raw code or drops the number [7][14].
7. **Leave room, by length.** Short labels grow most: translations average 200 to 300% of the English for up to 10 characters, 180 to 200% for 11 to 20, 160 to 180% for 21 to 30, 140 to 160% for 31 to 50, and 130% above 70 [1]. Let boxes grow or wrap. Do not shorten to a cryptic abbreviation [1].
8. **Give context with every string.** Say where it appears, who speaks, what variables hold, the space available, and what must not change [6][10][20].
9. **A character is not a glyph.** Text can be correct and still show boxes. Check that the shipped font holds every character of every language, and that a fallback is present [7][12].
10. **Direction is more than alignment.** Right to left layouts mirror flow and arrows. Mixed text needs isolation, or punctuation and numbers jump [3][12].
11. **Separate position from label for keys.** `KeyboardEvent.code` names a physical place. The Q position types A on a French keyboard. Bind by place for movement, but show the player's own letter or offer remapping [17].
12. **Language is a player's choice.** Region is not language. Start from the system language, fall back in a sensible order, and always offer a visible switch [8][12].
13. **Interruption is part of platform quality.** Test hide, sleep, lock, rotation and return on each platform [18][19][22].

## Workflow

1. **Intake.** List languages, scripts, platforms, inputs and text freeze date. Output: scope sheet. Go on when each language has a named reviewer or is marked "no native review".
2. **Source audit.** Find hardcoded text, joined strings, shared IDs, missing notes, text in images. Output: list of fixes for the owning role. Go on when a search finds no visible text outside the string files.
3. **Fake language pass.** Run accented, longer, bracketed text, then mirrored text. Output: screenshots. Go on when nothing is cut, no plain English shows, and no sentence has several bracket pairs [11][13][14].
4. **Translation kit.** Freeze the source. Prepare glossary, tone notes, screenshots, limits, plural forms. Output: kit. Check: a person who has not seen the game can tell where each string appears.
5. **One sample first.** Integrate one language with its hardest strings before the batch. Go on when it displays and reads well in the build.
6. **Automatic checks.** Compare IDs, placeholders, tags, plural categories, empty text, unchanged English, length, missing glyphs, source version. Output: machine report. Go on at zero errors.
7. **In-game language review.** A native speaker plays every screen in several rounds: report, fix, new build, retest [21]. Output: issues with string ID, screenshot, severity and suggested text.
8. **Platform pass.** On each target: input, key labels, text scaling, screen sizes, sound start, save, suspend, resume, rotation. Output: matrix with PASS, FAIL or NOT_RUN and the device name.
9. **Handoff.** Give strings, open issues, untested items and languages without native review. QA verifies independently.

## Quality checks

- Every language has the same IDs and placeholders as the source.
- Every plural message has all categories its language needs. In JavaScript, ask `Intl.PluralRules(locale).resolvedOptions().pluralCategories` [16]. The `other` form is always present [5].
- Test counts 0, 1, 2, 5, 12, 21, 22 and 1,000,000. They reach most categories in common languages.
- Layout holds with long text 30% longer and short labels two to three times longer [1][6][13].
- One problem is one issue: cause, missing forms, workaround and code change together. A corrected string is marked unreviewed until a native speaker reads it, and no file is called ready for a blocked language.
- Text still works at 200% size without lost content or controls [15].
- Android guidance: touch targets 48 dp, contrast 4.5:1 for small text and 3:1 for large [19].
- Dates, numbers and lists come from locale functions, not hand-made patterns [5].
- No forced capitals through CSS; they break some languages, such as Turkish and Irish. No italics for Chinese, Japanese or Korean [6].
- After three rounds of hide and return (studio rule), the state is exact and sound is not doubled [19].
- Browser games: sound must start from a player's action, on every platform [23].

## Common failures

- **Raw `{count}` on screen.** Cause: translated or mistyped placeholder. Fix: compare placeholder sets for each string.
- **Grammar wrong only for some numbers.** Cause: English plural logic. Fix: add the missing categories.
- **Correct table, wrong meaning in game.** Cause: no context or a shared ID. Fix: split the ID and add a note with a screenshot.
- **Translation describes an old rule.** Cause: source changed under the same ID. Fix: new ID; mark all languages for translation.
- **Boxes instead of letters.** Cause: missing glyphs. Fix: add a font for the script; check line height.
- **"Press Q" does nothing for a French player.** Cause: label and binding use different ideas of a key. Fix: principle 11.
- **Fits by count, cut on screen.** Cause: characters have different widths. Fix: measure rendered width.

## Where experts disagree

- **Share or repeat strings?** Programmers like one string for one word. Fluent's authors advise repeating [4]. Repeat, except for fixed terms, which belong in a glossary.
- **Plurals or a neutral layout?** "Coins: 5" avoids grammar and fits everywhere [2]. Full sentences sound warmer. Use label and number for counters, full plurals for dialogue.
- **Bind by position or by letter?** Position keeps the hand shape for movement. Letters suit memory keys, such as I for inventory. Always allow remapping.
- **Machine translation?** It helps to test layout and draft. Do not ship it as finished without a native speaker, above all for jokes, story, safety and purchases.

## Working as an agent

**Alone:** audit source text, extract strings, build fake languages, compare files, check plurals and glyph coverage, prepare kits, run emulated locales and sizes.

**Needs tools or hardware:** real phones, consoles, physical keyboard layouts, input method editors, Safari, screen readers. Emulation changes reported settings, not the device. Mark these NOT_RUN.

**Only a person can judge:** naturalness, humour, tone, cultural offence, and whether a translation is right for the scene. You may draft in a language, but label it "draft, no native review". Fix mechanical faults directly. For meaning, propose text and ask.

Agent trap: fluent output feels finished. Never report a language as approved because the text reads well to you.

## Study next

- Which system fonts can a single file browser game rely on for each script?
- How much text growth does our own interface survive, screen by screen?
- What does a fair native review cost and involve for under 200 strings?
- How should a small browser game show key names on every keyboard layout?
