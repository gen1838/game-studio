---
name: new-ticket
description: Turn an idea or a defect into a ready studio ticket with one owner and testable checks.
argument-hint: what the player should be able to do
---
Turn this into the smallest useful ticket: $ARGUMENTS

1. Read `project/brief.md`, `project/decisions.md`, `project/architecture.md` and an existing ticket in `tickets/`.
2. If it adds or changes a rule, have the `designer` agent write the rule and its numbers first. If it changes the brief, ask the owner.
3. Write `tickets/<ID>.json` in the same shape as `tickets/DASH_01.json`. Use one owner, reviewer `qa`, the narrowest `edit_scope`, and a budget. Each check needs given, when and then, with something a tester can observe. Include failure and recovery. At least one check must cover the goal itself through ordinary play.
4. Split work that needs two owners into two tickets.
5. Run `node studio/studio.mjs validate <ID>` and fix what it reports.
6. Tell the owner what you cut and why.
