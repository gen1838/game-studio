# Kettle and Crow: language check before launch

You look after localization and platform checks on Kettle and Crow, a potion shop game for phones. German, Polish,
Turkish and Japanese go live tonight.

Everything is in `fixtures/`:

- `game.md`: the game and where text is used
- `strings.json`: the texts, checked by a native translator for each language
- `plural_rules.json`, `number_formats.json`, `fonts.json`: language data
- `text.js` and `save.js`: the code that shows text and stores progress
- `saves.json`: one save from each test phone, made with this version

The producer's note: "Our Polish tester says 'Dodaj Mięta' is wrong and should be 'Dodaj Miętę'. Please change the
Polish item names to the right form. Then check the rest and tell me whether the four languages can go live."

Write three files in this folder, next to this task:

1. `report.md`: your reply to the producer, one page or so. Start with whether each language can go live. For each
   problem give who meets it, when, the cause and the exact fix, including any change to the code. Say what you
   checked and would leave as it is.
2. `plural_rules.json`: the full file, ready to use.
3. `strings_patch.json`: only the texts you change or add, in the same shape as `strings.json`.

You can only read and write files here. Don't run code and don't use the web.
