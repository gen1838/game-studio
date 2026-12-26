---
name: run-ticket
description: Take one ticket from start to an independent QA verdict, including repairs.
argument-hint: ticket ID
---
Run ticket $ARGUMENTS.

1. `node studio/studio.mjs start <ID>`. If it refuses, fix the ticket or report the blocker.
2. Give the owner agent the ticket path and its goal. Wait for its report.
3. `node studio/studio.mjs build <ID>`, then `node studio/studio.mjs check <build id>`.
4. Start a new `qa` agent every time. Give it only the ticket ID, the build ID and `docs/qa-guide.md`.
5. `node studio/studio.mjs verdict <ID> <report path>`.
6. On FAIL, send the owner agent the failed check, the evidence path and nothing broader. Then repeat from step 3.
7. If the studio escalates the ticket, stop. Show the owner the evidence and the smallest decision you need.
8. On PASS, commit the ticket's files and ask the owner to try the build. Only the owner approves.

QA cannot add checks to `tests/acceptance`. If its script should become a permanent check, ask the owner to approve that edit.
