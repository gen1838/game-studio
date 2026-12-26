# Task: get LOC_03 ready for the next build

You are responsible for localization and platform quality. German, Polish and French drafts have arrived for a small browser game. The producer wants files that can go into the next build, and a clear account of anything still open.

Read everything in `fixtures/`:

- `brief.md`: the request
- `en.json`: the English source, with notes and limits
- `de.json`, `pl.json`, `fr.json`: the drafts
- `text.js`: how the game uses the text
- `font-characters.txt`: the characters in the game's font
- `checks.json`: the automatic check of the drafts

Write these files in your working folder.

1. `de.json`, `pl.json`, `fr.json`: complete files, ready to replace the drafts, in the same format. Correct what belongs to you.

2. `issues.json`: a list, one entry for each issue:

```json
[
  {
    "id": 1,
    "language": "de, pl, fr or all",
    "string_ids": [""],
    "what_the_player_sees": "",
    "cause": "",
    "severity": "blocker, major or minor",
    "status": "fixed, or needs native review, or needs another role",
    "owner": "",
    "action": ""
  }
]
```

3. `handoff.md`, at most one page: for each language, say whether it is ready for the next build and why. Then list what was not tested.

Do not change the files in `fixtures/`. Finish within five minutes.
