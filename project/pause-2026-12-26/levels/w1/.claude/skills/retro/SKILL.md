---
name: retro
description: After a ticket or milestone, turn what happened into tested lessons for the roles involved.
argument-hint: ticket ID
---
Hold a short, blameless review of $ARGUMENTS.

1. Read the ticket, its entries in `studio/state/log.jsonl`, the QA reports and the evidence.
2. For each surprise or failure ask: what did we expect, what happened, why, and what would have caught it sooner?
3. Send each finding to the role that owns the cause. It records at most one lesson, with evidence, through `studio.mjs learn`.
4. Check that role's trial lessons against this work. If one held up on this new case, run `node studio/studio.mjs confirm <role> <lesson id> <evidence path>`. If one proved wrong, run `retire` with the reason.
5. Tell the owner in a few lines what the studio now does differently.
