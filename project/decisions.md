# Decision log

| ID | Decision | Why | Who decides changes |
|---|---|---|---|
| D1 | The pilot is a browser game | It can be built, played and tested on any computer | Owner |
| D2 | Set the gap to 2.4 units, dash time to 0.2 s and gravity off during a dash | The sample ticket never set them, so "cross a gap" could not be tested | Designer |
| D3 | Add checks A6 to A9 to the sample ticket | A1 to A5 could all pass in a room nobody can finish | Producer |
| D4 | Release review runs as a separate role with no write access to code | The technical lead would otherwise approve their own shared systems | Owner |
| D5 | One agent file per role, grouped into five workers | Permissions differ by role, so they need separate files | Producer |
| D6 | The dash has a short grace period of 10 ticks after leaving a ledge | A press that looks on time should not be lost | Designer |
| D7 | Add A10, A11 and U4 after QA's first review | QA found a late dash that always failed and a held gamepad button that cancelled a pause. The first suite missed both | Producer |
| D8 | Add A12 and U5 after QA's second review | All checks passed, yet releasing a held Space closed the pause and failure menus | Producer |
