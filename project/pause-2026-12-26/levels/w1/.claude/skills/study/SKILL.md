---
name: study
description: Send one studio role to research how leading professionals handle a question, and bring back notes for review.
argument-hint: role, then an optional question
---
Study session: $ARGUMENTS

1. If no question is given, take the most useful one from "Study next" in `knowledge/<role>/playbook.md`, or the last mistake in its lessons.
2. Start that role's agent. Ask it to study the question and save notes to `knowledge/<role>/study/<date>-<topic>.md`: findings in its own words, sources with READ, PARTIAL or KNOWN labels, and at most three proposed playbook changes with reasons.
3. Check the notes yourself. Open at least two of the cited pages and confirm that they support the claims.
4. Show the owner the proposed changes, old and new wording side by side. Edit the playbook only after the owner agrees, and add the sources to `references.md`.
5. Offer to run `/audition <role>` afterwards, to see whether the change helped.
