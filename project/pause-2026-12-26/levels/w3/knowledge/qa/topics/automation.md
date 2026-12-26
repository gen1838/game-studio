# What to automate, and how to keep it honest

Read this when a ticket asks for an automated check, when a check flakes, or when a scripted play run is proposed. Source numbers refer to `../references.md`.

## Decide first

BioWare built automated play for three games. Each time it broke with every design change, found few defects, and tied up senior people. On Dragon Age every tester who wrote such scripts had dropped them before the end [26]. Rare moved most checks lower down and got a verified build in a day and a half instead of two weeks [21]. The difference is *what* they automated.

| Automate | Leave to a session |
|---|---|
| Rules: cooldowns, damage, win and lose | Anything still being designed |
| Saves from every supported version | Whether it is fun, clear or fair |
| Build starts, each level loads | Odd combinations nobody listed |
| Data mistakes: missing file, bad number | Sound, picture and feel |

Ask five things before writing one [26]: How long will it be useful? Would we find this fault anyway? Is the failure message clear? Who reads the result? What does upkeep cost? If nobody reads the output, stop.

## Shape of the suite

Rare ended with about 70% tests of game objects in a tiny world and only 5% full scene tests. The second kind took about 20 seconds each; a unit test took a tenth of a second or less [21].

- **Success path:** one test in a real scene. **Failures and edges:** many small tests below it [21].
- Test the behavior, not the way it is built. "Turning the wheel changes its angle" survives a rewrite. "The angle changes on this frame" does not [21].
- **Wait for the state, with a time limit.** Never wait a fixed time [21][29].
- Step the game's clock yourself where you can. It is faster and gives the same result every time.
- Add a test with each fixed bug, and show that it fails on the old build [21][29].
- Do not automate a prototype. Rare kept its try-out branch free of tests [21].

## Flakes

Usual causes: fixed or random waits, state left by an earlier test, an outside service [29].

Rare's rules at a scale of 23,000 tests: rerun a failure once; list the worst offenders each week; move a repeat offender to quarantine, where it runs but does not block; tell its owner; delete it if nobody fixes it in time [21]. With a small suite, skip the automatic rerun and find the cause. Keep the last step: a test nobody will repair protects nothing.

## Screenshots

Santa Monica Studio fails a check when one pixel changes. That works only because the scenes are separate from the game, fully repeatable, and drawn in software on one system [27]. A person then accepts or rejects the change. For moving game scenes they use a tool that estimates whether an eye would see the difference [27]. If you cannot freeze time and randomness, do not compare pixels.

## Reports that fill themselves in

At two studios one of the best tools was not a test. It was one button that files a bug with build, place, screenshot and log attached [26][28]. Media Molecule also attaches a replay: the starting state plus every input, so a programmer sees the bug with one click [28]. This needs a game that gives the same result for the same input. If ours does, ask for: build ID, seed, input list, state at the end.

## Inventing cases

Bungie's method for finding what a checklist misses [30]:

1. List 6 to 12 systems players use most. Example: movement, dash, hazards, saving, pause, input device.
2. Under each, write its verbs and states. Dash: start, recharge, refused. Pause: open, close, lose focus.
3. Join two or three with *while, then, not*: "What happens when I **pause while** the dash recharges, **then** switch to a gamepad?"
4. Mark pieces that have broken before, and combine those first.
5. Keep the list. It is also how to hunt a bug with no steps: name what is involved, then try the combinations and tick them off.

## Checking a fix

- See the bug on the old build, then its absence on the new one. "I no longer see it" is not proof [33].
- Try the neighbors: if one setting changed, test the whole settings screen [33].
- Ask where else the same mistake may live [33].
- Give the retest the same effort as the first test. Every fix carries risk [31].
- An agent that suggested a design does not test it [31].

## Report it like this

Invented example:

> Suite: 48 passed, 1 failed, 1 quarantined (`gamepad_reconnect`, owner gameplay, since 12 Dec). The failure repeats 5 of 5 on this build and 0 of 5 on the last one. Not covered: sound, real phones.

A green suite says that known things still work. It does not say that the build is good.
