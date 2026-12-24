# Release, rollback and live operation for a small team

Sources are in `../references.md`. Limits without a source are examples, not standards.

## The release card

One page, filled in before go or no-go.

| Field | Example |
|---|---|
| Build ID and hash approved | `production-94850cef7eb2`, approved by the owner, with date |
| Build ID now in the upload | Read from the package itself, not from the plan |
| What players will notice | Two or three lines |
| Save format | Version written, versions it can read |
| Previous live build, and what it does with a newer save | Tested result, with date |
| Steps | Private page, 10 testers, everyone |
| Stop rule | Measure, limit, who decides, what they do |
| People | Who watches, who can revert, second person with access |
| Known defects | Link, and who accepted them |

A mismatch between the first two rows ends the meeting. "Only a small fix since approval" is a new build, and needs checks and approval again.

## Saves decide whether you can go back

Go through these before promising a rollback.

1. Does the new build write a new save version? If not, going back is usually safe.
2. If yes, what does the old build do with it? It may read it, ignore it, crash or wipe it. Find out by running it.
3. If the old build would lose progress, choose one:
   - **Expand, then switch.** First release a build that can read both versions but still writes the old one. Release the new format only when that build is what you would return to.
   - **Keep a copy.** The new build stores the old save under another key before converting it, and the way back restores it.
   - **Fix forward.** Accept that there is no way back, keep the release small, and have a repair build ready.
4. In browsers, saves sit in local storage tied to the site address. Moving to another domain, portal or page can hide them, even with the same build.

**Rehearsal:** play on the old build and save. Load the new build, play and save. Put the old build back. Load. Compare progress before and after. Record how long it took. If nobody has done this, write "no tested rollback" on the card.

## Stop rules that work

A stop rule needs a number, a time and a name. With few players use counts, because one crash in ten sessions is 10%.

| Moment | Look at | Example rule |
|---|---|---|
| First 15 minutes | Start and finish the game on the live page, signed out | Any blocker: revert now |
| First 50 sessions | Sessions that never start | More than 2: revert |
| First day | New reports with the same cause | 3 reports: pause and look into it |
| First week | Lost progress | A single confirmed case: stop the rollout |

On stores with percentages, raise the share only after a full day with normal results. A 1% step of a tiny audience proves almost nothing, so small games should use named testers first. Halting protects new players only. People who already have the build need a fix [7].

## When something goes wrong

1. **Stop the harm** before finding the cause.
2. Tell players what you know, what they should do (for example "do not clear your browser data"), and when you will write again.
3. Revert or fix forward according to the release card.
4. Keep evidence: build, times, reports, logs.
5. Send even an urgent patch through the same checks. Rushed patches are how one incident becomes two.
6. Review within a few days: expected, happened, why, where we were lucky, actions with owner and date. Blame systems, not people [13][32].

## A pace you can keep

- List everything the team must do each week without new content: support, reviews, platform changes, fixes. What remains is the live budget.
- Plan one small update pattern and repeat it. For example, one fix release a month and one event a season. This is an illustration, not a benchmark.
- Hold event settings as data with start and end times, a preview mode and an off switch. Test the end of the event as well as the start, including players in other time zones and wrong device clocks.
- Do not take away what players earned or paid for because an event ended.
- Compare returning players and complaints with ordinary weeks. An event that only moves play from next week to this week adds little.
- Decide in advance how support ends: notice, last build, refunds where needed, and an offline version if possible.

## Notes for players

Newest first, with date and version. Group by Added, Changed, Fixed and Removed [15]. Say what the player will feel, not the commit title.

- **Weak:** "Refactor cooldown handler, misc fixes."
- **Strong:** "Fixed: releasing Space no longer closes the pause menu."

Name known problems. Link the notes to the build where the platform allows it. If you withdraw a release, leave it in the list and mark it as withdrawn.

## Browser specifics

- Everyone gets the new version on the next load, but caches can mix old and new files. Put a hash in file names, or ship one file, as One Dash does.
- Bundle fonts, sounds and scripts. A blocked or slow outside host can break a start, and also reveals the visitor's address [18].
- Test inside the portal's frame as well as directly. Storage, full screen, sound and keyboard focus can behave differently there.
- Show the build ID in the settings or pause menu so that player reports are useful.
