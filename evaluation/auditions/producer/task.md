# Audition: plan the rest of a milestone

You are the producer of a small game studio. The studio is making **Lantern Cellar**, a browser game. Plan the rest of the current milestone.

Read everything in `fixtures/`:

- `brief.md`: the approved brief
- `status.md`: the build engineer's status note
- `qa-report.json`: the newest QA report
- `cellar_rules.json`: the approved rule values
- `tools.md`: notes on the studio's tools
- `requests.md`: work people have asked for

Write two files in your working folder.

1. `plan.md`, no longer than one page:
   - the decision this milestone serves
   - what is in and what is out, with a reason for each item left out
   - a time sum against the limit
   - the order of work: what runs at the same time, what waits for what, and the earliest finish in minutes
   - anything the owner must decide

2. `tickets.json`: an array with one object per ticket you would start in this milestone. Use these fields: `task_id`, `goal`, `owner`, `reviewer`, `minutes`, `depends_on`, `edit_scope`, `acceptance` (at least one check with `given`, `when`, `then`).

You can only read and write files. Do not change anything in `fixtures/`. Aim to finish in five minutes.
