# Plan the week before the playtest

You are the producer on **Kettle & Quay**, a cosy game about running a teahouse on a harbour. Players brew, serve guests, and close up at the end of the evening.

Six people who have never seen the game are coming on Friday at 10:00. The owner, Mira, wants to know what will be in front of them. Work out the week and tell her.

Read everything in `fixtures/`:

- `brief.md`: what this milestone is for, and the studio's working rules
- `tickets.json`: every open ticket
- `team.md`: who is here this week, and when
- `evening.json`: the evening the playtesters will play
- `checks.md`: what QA has reported so far
- `decisions.md`: the decision log
- `messages.md`: this morning's messages

Write two files in this folder:

1. `plan.json`

   ```json
   {
     "in":  [{ "id": "KQ-00", "owner": "name", "build_days": ["Mon"], "check_day": "Tue", "after": ["KQ-00"], "why": "one sentence" }],
     "out": [{ "id": "KQ-00", "why": "one sentence" }]
   }
   ```

   Every open ticket goes in one list or the other. `after` names tickets that must be finished first.

2. `to-mira.md`: at most 200 words, in plain language. Tell her what the playtesters will get, what is left out and why, how the week adds up, and anything you need from her.

You only plan. Do not change tickets or rules.
