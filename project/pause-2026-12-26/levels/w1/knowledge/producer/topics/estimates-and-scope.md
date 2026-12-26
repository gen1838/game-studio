# Estimates, buffers and cuts

Read this when you size a milestone, when work runs late, or when the owner asks "will it fit?". Source numbers refer to `../references.md`.

## Budget first, then estimate

Starr Long ran two Ultima Online projects about 50% over, because the schedule held only the work they could name. His fix: give each feature a fixed amount of time, rank its parts, and stop when the time is gone. What is left moves to later [27].

1. Write the feature as one phrase, then as at most one page. Add what it will **not** do [27].
2. Set the time it is worth.
3. Rank its parts: needed to ship, wanted, spare [27].
4. Ask the worker who will do it for the estimate. That habit went with better results in a survey of 273 developers, as did estimating again regularly [26].
5. If the "needed" parts do not fit, change the feature, not the number.

## How much reserve

| Evidence | Figure |
|---|---|
| Long, large online games, 2004 | Add 50% to each task for faults and surprises [27] |
| Destiny 2, medium release | About 2 days held at the end, and used about 75% of the time, for a different reason almost every time [30] |
| This studio's rule of thumb | 10 to 20% |

These measure different things. Long's covers new work with unknowns; Bungie's sits at the end of a process repeated for years. So use the small reserve only for ticket types we have finished several times. For a first attempt, plan nearer 50%, or run a spike first.

Show the reserve as its own line, and say what may use it. Reserve hidden inside tasks gets spent on polish. If it was not needed three times running, make it smaller.

**Worked example.** Limit 300 minutes. Two known tickets of 60, one new enemy of 60, QA 40, decisions 15: 235. Reserve: 20% of 120 is 24, 50% of 60 is 30, so 54. Total 289. It fits, with 11 to spare. A fourth ticket of 30 does not, even though 235 + 30 looks fine.

## Count back from the date

Bungie sorts releases by size and keeps a template for each: last content, last build, test sign-off, store submission, live. The content deadline falls out of the sum, instead of being argued each time [30]. For us two sizes are enough: *milestone build* and *fix build*. Write the steps once, with times from our own tickets.

One page shows the status of every release, and everyone trusts it because it is always current [30]. Here that page is `node studio/studio.mjs status`.

## Which phases to pin down

Hoyt's split: iterate while finding the fun, pin down the plan while building the agreed content, iterate again while polishing, pin down for the final fixes. His rough shares are 30 to 35% before production, 40 to 50% for production and polish, 20 to 25% for finishing [28]. The survey found no difference between methods. Only having none was harmful [26].

Move the "everything is in, however rough" point early for games that live on feel and tuning, such as a dash game. Move it late for games that are mostly story [28].

## Name milestones by what the player can do

"Walk and talk: move around a map and speak to someone" beats "Alpha 2" [27]. If you cannot write that sentence, the milestone has no goal. Detail the next milestone only during the one before it [27]. Naughty Dog did the same: a 70 row sheet for the whole game, and level detail finished just before it was needed [31].

## Cut early, and tell everyone

- Stranglehold's team knew after a year that they could not finish every feature. They cut vehicles a year later, and wished they had used that year for variety and polish [32].
- **Set a cut date with the milestone.** At the halfway point, anything not yet playable is on the list. (Rule of thumb.)
- On Age of Booty, designers kept refining features that programmers had already simplified or dropped [32]. After a cut, update the brief and every ticket that mentions it, the same day. Agents know only what is written.
- A cut can cost time. Before you count the saving, ask what depends on the feature.

## Warning signs in your own reports

- **"On schedule" every week, then suddenly late.** Ticked tasks are not a finished game [29]. Play from start to finish at each milestone.
- **You are doing the work.** Filling a gap once is help. Doing it every week hides a missing owner [29].
- **Nobody brings bad news.** React badly once and it stops coming [29]. Thank the report, then ask for options.
- **A generic tool "for the next game too."** It usually serves neither [32].
- **No new playable build.** On his later project Long made one week the limit; past it, the whole team worked on nothing else [27]. For us, one day.

## What to tell the owner when it does not fit

Four things can move: quality, cost, time and scope [28]. Say which one you suggest and what it costs the player. Example: "We are 80 minutes over. I suggest dropping the second enemy. The room still tests the dash. Or we keep it and decide a day later."
