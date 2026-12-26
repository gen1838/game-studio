# Guards for Nightshift

Nightshift is a stealth game about a museum thief, seen from above. The nine guards work in a test room. Next week they go into the full museum.

You are the NPC specialist. Settle the guards' settings for the full museum, so they do what the brief says.

Read everything in `fixtures/`:

- `brief.md`: what the owner approved
- `how-guards-think.md`: what the code does with each setting
- `tuning.json`: the settings from the test room
- `museum.json`: rooms, links and guard patrols
- `profile.csv`: cost on the slowest phone

You can only read and write files. Do not run code. Do not edit the fixtures.

Write three files in this folder:

1. `tuning.json`: the complete new settings, with the same keys. Use only options the code supports today.
2. `guards.md`, two pages at most: what guards would do in the full museum with the old settings, with numbers, room names and guard names; what you changed and why; and what you checked and left alone.
3. `checks.md`: at most 8 checks for the first build. Give the setup, what to measure and the exact pass limit for each.
