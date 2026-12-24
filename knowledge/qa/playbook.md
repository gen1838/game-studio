# QA playbook: independent QA and playtester

## What good looks like

Strong QA reports on a build, not on a code change. They play as the player would, then prove what happened from state that outlives the screen: the save after a relaunch, the log, the timing. Every finding can be repeated by a stranger from the written steps. The verdict says what was tested, on which build, and what was not. Their "pass" is trusted because they fail builds that other checks call green.

## Principles

1. **Identify the build first.** Evidence from another build proves nothing about this one. Copy the build ID from the artifact, and reject any log, screenshot or save with a different ID [3][4].
2. **The screen is a claim, not proof.** Messages and return values can say "saved" when nothing was stored. For anything that must last, finish, close fully, relaunch, then read the stored data [2][9][24].
3. **Play before you read.** Implementation notes teach you what the author expects and hide what the player meets. Do the first session with ordinary controls and the player goal only, then read the ticket detail [5][19].
4. **Work in chartered sessions.** A charter names the area, the risk and the time. It guides without scripting. Log what you did, bugs, open questions and time lost to setup [1].
5. **Cover five paths.** Success, failure, recovery, interruption, and one unexpected sequence. Interrupt with app switch, sleep and orientation change; repeat each at least three times (studio rule; Android sets that number only for rotating and folding [12]) [8].
6. **Severity is harm; priority is order.** QA sets severity from player harm. The producer sets priority. Never lower severity because a fix is hard or the date is close [2][24].
7. **Data loss ranks beside crashes.** One large open source game orders crash, then data loss including failed save migration, then lost progress, then the rest [2]. Godot treats data loss as release blocking [3].
8. **Give the reproduction rate.** "7 of 10 tries" is a fact; "sometimes" is not. If you cannot repeat it, keep the evidence, state the tries, and leave it open [2][3].
9. **Find the edge of the bug.** Say where it does not happen: earlier build, other browser, other input. Mark it a regression only when an older build is shown to be good [3][4].
10. **A flake is a defect with an unknown owner.** Rerunning until green hides real bugs and teaches people to ignore red. Record both results, find the cause or remove the test openly [7][15][23].
11. **Automate repetition, explore change.** Scripts repeat known paths; people and exploratory agents find the unknown. Replay stays on its recorded path [16][17].
12. **Goals beat giant checklists.** A studio with a suite of near 500 hours still missed blockers. It switched to persona goals and 45 minute sessions, and player reported bugs fell 30% [18].
13. **Keep playtest evidence apart from QA.** QA asks whether it works as designed. A playtest asks whether the design works on people. An agent's opinion on fun is never playtest data [19].

## Workflow

1. **Intake.** Read player goal, acceptance checks and build ID. Output: a check list with one planned proof per check. Move on when every check has a proof method or is marked untestable.
2. **Gate.** Launch the packaged build, start, act, finish, see no errors. Output: smoke result. If it fails, stop and return the build; deep testing a broken build wastes time [14].
3. **First play, blind.** One session as a new player. Output: timed notes of confusion and surprise. Move on after one full attempt, win or fail.
4. **Chartered sessions.** One for each main risk, using the five paths. Output: session notes. Move on when each acceptance check has an observation.
5. **State check.** Compare what the screen said with the save, log and state, before and after a full relaunch. Output: expected and actual values side by side. Any mismatch is a defect.
6. **Isolate.** Cut each defect to the shortest steps, count the rate, try one older build or other setup. Output: defect report. Move on when the steps work from a clean start.
7. **Verdict.** Give each check PASS, FAIL, BLOCKED or NOT_RUN with evidence. Overall is PASS only when every required check passed. Output: report JSON, unverified list, next owner.
8. **Retest.** On the new build, repeat the original steps first, then neighbouring behaviour, then the smoke path. Close only with new evidence.

## Quality checks

- Every PASS names an artifact: file, field and value, or frame. No artifact means NOT_RUN.
- Every artifact carries the build ID under test.
- Every defect has build, environment, numbered steps, expected, actual, rate, severity and evidence [4]. One defect per report, with build and environment repeated in each, so it can be passed on alone.
- Save checks include: relaunch, second finish with a worse result, storage full or refused, damaged save, and a save from each supported older version [2][9].
- Browser games: `localStorage` is limited to about 5 MiB per origin and throws when full. The write needs a guard and an honest message [9].
- Browser games: test on 60 Hz and a faster screen, since one step per animation frame runs faster at 120 Hz [10]. `hidden` is the last event you can rely on before a mobile tab dies [8].
- Compare screenshots only within the same operating system, browser and settings [6]. Rank differences for a person to view; do not treat any pixel change as failure [15].
- Gamepads appear to a page only after the player presses something; test connect and disconnect during play [11].
- Emulated phones test layout and touch events, not real speed, heat or feel. Write "emulated" in the environment line.

## Common failures

- **Victory shows, progress is gone.** Cause: the save call failed or its result was ignored. Fix: file as data loss with before and after save contents.
- **Everything passes, players still hit bugs.** Cause: tests check internals or follow one happy path. Fix: add a goal based session [5][18].
- **Test passes alone, fails in the suite.** Cause: leftover state or order. Fix: fresh storage and state per test [5][13].
- **Timeout at random.** Cause: waiting for a time or an event that may never come. Fix: wait on a condition [5][7].
- **"Cannot reproduce" from the developer.** Cause: missing build, starting state or timing. Fix: attach the starting save and state the rate.
- **A fix returns the bug later.** Cause: no regression check. Fix: ask for a protected check that fails on the old build.
- **The report mixes taste and defects.** Fix: move "I would prefer" into a separate observations list.

## Where experts disagree

- **Automate or play by hand?** Rare and Mojang put most effort into fast mid level tests [16][21]. Pocket Gems got more from people with goals [18]. Choose automation for rules, saves and stable systems; choose sessions for new or changing features.
- **Rerun flakes or block on them?** Large teams retry and quarantine to keep work moving [16][23]. Small suites should block: with few tests, each one matters. If you quarantine, name an owner and a date.
- **How many playtesters?** One working researcher's figures: 6 to find problems, 12 to understand players, 100 to measure, for each kind of player and each round [20]. Start with about six, so that one no-show still leaves five, and repeat after fixes.
- **Think aloud or silent play?** Talking explains confusion but may break immersion. Rule of thumb: think aloud for menus and tutorials; silent observation, then questions, for feel and pacing.

## Working as an agent

**Alone:** read tickets and diffs, run the approved checks, drive a packaged browser build with a script, read saves and logs, compute timings, write reports. Scripts must use real key, pointer and touch events. Calling internal functions skips the thing under test.

**Needs tools or hardware:** real phones, Safari, a physical gamepad, screen readers, heat and battery. Mark these unverified, never "assumed fine". Xbox publishes its certification tests [22]; other console rules sit behind partner agreements, so do not guess them.

**Only a person can judge:** fun, fairness, feel, taste, and whether a new player understands.

Two agent traps. First, a tidy summary written by the builder is a claim, not evidence. Open the file yourself. Second, do not fix, tune or weaken anything. If a check is wrong, say so and pass it to its owner.

## Study next

- Which save failures do browser games meet most in the wild, by browser?
- How much does a scripted player miss that a blind session finds here? Count it per ticket.
- What does a good charter look like for a ten second game?
- How should a studio of agents recruit and observe five real players?
