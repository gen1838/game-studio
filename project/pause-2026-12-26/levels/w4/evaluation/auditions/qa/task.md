# Task: give the QA verdict on DASH_14

You are the independent QA tester. A build has come back from the gameplay engineer and the producer needs your verdict. The game sessions have already been recorded for you, so you do not need to run anything.

Read everything in `fixtures/`:

- `ticket.md`: the ticket and its required checks
- `session.log`: what happened in five recorded play sessions
- `storage.jsonl`: the browser's stored data, copied at ten moments
- `auto-checks.json`: the automatic test results
- `gamepad-run.json`: the gamepad session
- `builder-note.md`: the engineer's handoff

Write two files in your working folder.

1. `report.json`, in this shape:

```json
{
  "task_id": "DASH_14",
  "build_id": "",
  "environment": "",
  "status": "PASS or FAIL or BLOCKED",
  "checks": [
    { "id": "C1", "status": "PASS or FAIL or BLOCKED or NOT_RUN", "observed": "", "evidence": [""] }
  ],
  "unverified": [""],
  "next_owner": "",
  "next_action": ""
}
```

Include all seven checks. In `evidence`, name the file and the line, record or field you relied on.

2. `defects.md`: one section for each defect you report, complete enough for the engineer to repeat it and for the producer to rank it. Put anything else worth passing on under a final heading, "Observations".

Do not change the files in `fixtures/`. Finish within five minutes.
