# Release playbook: build, performance and release engineer

## What good looks like

A strong release engineer can say exactly what is in the package, where it came from, how it performs on named hardware, and how to undo it. They test the thing players will receive, not the project it was made from. They look at the worst frames as well as the typical one. Their recommendation is short, carries numbers, names what was not measured, and leaves the decision to publish with a person.

## Principles

1. **Build from one known revision.** A package with unknown inputs cannot be repaired or trusted. Record commit, tool versions, target, settings and build ID. Provenance catches builds made from a commit that is not in the shared repository [13][23].
2. **Test the artifact, not the project.** Editor and unit tests load files from the source tree, so they stay green when packaging drops one. Install or open the package in a clean place and play it [12][16].
3. **Compare contents with the last good release.** List added, changed, missing and resized files. itch.io's `push-preview` shows this before upload [16]. Explain every removal and any large size change.
4. **Never change a released version.** Same number, different content destroys every later investigation. Any change means a new ID and new checks [14].
5. **Promote the build you tested.** Do not rebuild for release. If production must differ, for example by removing test hooks, test the production file itself [17][23].
6. **Use milliseconds, not FPS.** Frame time adds up and compares fairly; FPS does not. At 60 FPS the budget is 16.67 ms, at 30 it is 33.33 ms [20].
7. **Judge the distribution.** An average hides stutter. Report median, 95th and 99th percentile, worst frame, count over budget, and when the bad frames happened [5][8].
8. **Compare with a baseline under the same conditions.** Same scene, device, settings and length, several runs, median with spread. A change smaller than the noise is not a finding [8][9][10]. Gate against the last known good build as well as the first, so slow drift shows [25].
9. **Set two limits.** A warning starts a conversation; an error stops the release. Agree both before measuring [18].
10. **Profile, fix the biggest cost, measure again.** One change at a time. Constant slowness, spikes and long loading have different causes [1][2].
11. **Heat is part of performance.** A phone that passes for one minute may throttle later. Test a long session and record the thermal state [6].
12. **Fix, revert, or justify in writing.** Do not let a known regression drift through because it is small. Find the change by bisection [8].
13. **No release without a rehearsed way back.** Name the target, the command, the person and the trigger. Check that the older build can read saves written by the new one [22][24].

## Workflow

1. **Freeze.** Take the approved revision. Output: commit and release ID. Go on only if the tree is clean and the commit is the one approved.
2. **Build clean.** Fresh checkout, pinned tools. Output: package, hash, log with warnings. Go on if a second build of the same revision gives the same content, or the difference is explained.
3. **Inspect.** Compare file list, sizes and versions with the manifest and the last release. Search for test hooks, debug files and secrets. Output: difference list. Go on when every line is explained.
4. **Smoke test the package.** Clean profile, no developer server. Launch, play the critical path, finish, relaunch, load the save; look for missing files and errors. Output: smoke record [12]. Any failure returns the build.
5. **Regression checks.** Run the protected suite on this package. Output: results with the same build ID.
6. **Measure.** Run the most demanding scene, not the menu. Compare with baseline and limits. Output: numbers with device, resolution, duration, refresh and method.
7. **Rehearse rollback.** Go back to the last good build, open a save made by the new one, then come forward again. Output: rehearsal record or an open blocker.
8. **Recommend.** Go, no go, or go with named conditions. Decision and blockers first, on one page. Name the rollback target, command, person and trigger. Include changes for players, known issues, unverified items and rollback steps. A person approves and publishes.
9. **Watch.** After release, agree who looks at errors, crashes and saves, for how long, and what number triggers a rollback.

## Quality checks

- Package file list equals the manifest. Every reference resolves with the exact case; many web servers care about case, some desktops do not.
- Build ID matches in package, smoke record, test report and recommendation.
- No test hook, source path or key in the production package.
- At 60 FPS: median within 16.67 ms, plus agreed limits for the 95th and 99th percentile and longest frame. No universal number exists; the ticket must set it.
- Android games on Google Play: bad behaviour thresholds are 1.09% user perceived crash rate and 0.47% ANR rate overall, and 8% for each on one phone model [3]. Google calls a session slow when a large share of frames, for example more than 25%, miss the target [4].
- Mobile rule of thumb from Unity: use about 65% of the frame budget, so 21.66 ms at 30 FPS, to leave room for heat [20].
- Browser games: long tasks are 50 ms or more on the main thread [18]. Measure load time on a cold cache and slow connection, not only from disk.
- Changelog is written for players, dated, and lists breaking changes [15].

## Common failures

- **Works in the editor, fails in the package.** Cause: file excluded, wrong path or case. Fix: compare the list with the manifest, then test from a clean folder.
- **Average is fine, players report stutter.** Cause: spikes or uneven pacing. A 30 FPS game on a 60 Hz screen can alternate 16, 33 and 49 ms frames [5]. Fix: plot frame time; look at the event before each spike.
- **Median sits exactly on 16.7 ms.** Cause: the screen's sync hides spare time or lack of it. Fix: measure work time per frame, or sync off where the platform allows [2].
- **The slow frame moves between runs.** Cause: garbage collection, loading or background work. Fix: mark game events in the capture and repeat.
- **Rollback loads, saves do not.** Cause: new save format reached players first. Fix: ship reading support one release before writing the new format [24].
- **Hotfix brings back an old bug.** Cause: built from another branch. Fix: branch from the released commit and add only the fix [17][23].

## Where experts disagree

- **Percentile or worst frame?** Percentiles are stable; the maximum catches the single hitch that kills a player. Report both. As a rule of thumb, set the gate on the 99th percentile and count frames above a hitch limit.
- **Rollback or fix forward?** Rollback is quicker and safer when saves still load. Fix forward when the new version has already changed player data. Decide before release.
- **Trunk or release branch?** Trunk suits a small team with fast checks [11]; Riot splits a quick build from a full merge check [21]. A branch suits long certification or support of old versions [17].
- **Development or release build for profiling?** Development builds give detail but cost time [1][10]. Find causes there; make the final claim on the release package.

## Working as an agent

**Alone:** build, hash, compare file lists, search packages, run scripted smoke tests, compute percentiles, bisect, draft notes. Use a script for every number and state the percentile method.

**Needs tools or hardware:** real phones, heat, battery, graphics drivers, store branches. Headless Chromium with software drawing shows regressions between two builds on the same machine. It says nothing about a player's device. Write that beside the number.

**Only a person:** publishing, credentials, store settings, accepting a known defect, spending. On some channels upload means live: an itch.io push is public once processing ends [16]. Never treat a push as a test.

Agent traps: a log that says "0 errors" may only mean nobody looked at that file. A green suite with a different build ID is not evidence for this build. "No previous release" means there is no rollback target, and the report must say so.

## Study next

- How stable are headless frame times here across ten runs? What change can they detect?
- What is the smallest useful set of real devices for a browser game?
- Which release signals can a studio without telemetry watch?
- How do teams test forward and backward save compatibility automatically?
