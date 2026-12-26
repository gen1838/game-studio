# Procedural generation playbook

## What good looks like

Every output can be finished under the player's real rules, and the same seed gives the same result everywhere. Outputs differ in ways players notice, not only in data. The generator always ends in a known time with something playable. Designers can steer it, and anyone can reproduce a bad result from its seed and version. Hand made parts carry the memorable moments.

## Principles

1. **Write the properties before the algorithm.** Kate Compton advises listing what a good output has and what must never occur [16]. Split the list into hard rules, checked every time, and soft goals, scored in batches.
2. **One seed, one result.** `Math.random()` cannot be seeded [9]. Pass a seeded generator into every function that makes a choice. Ban clock time, unstable sorting and results that depend on loading order.
3. **Give each subject its own stream.** Brogue keeps gameplay chance apart from cosmetic chance [5]. Derive a stream each for layout, items, enemies and looks, so that a new decoration does not move every key.
4. **Mix seeds well.** Seeds 1 and 2 can give related results in weak generators, so hash the seed first [10]. sfc32 has a good test record; smaller 32 bit ones are quick but have fewer states [10].
5. **Check with the player's rules.** Flood filling through a locked door proves only that rooms touch. Search over place plus keys plus abilities, using the real movement reach from `levels`.
6. **Prefer solvable by construction, then check anyway.** Metazelda puts each key where it can be reached with the earlier keys and adds loops only where they do not break the order [3]. A separate checker catches what the design missed.
7. **Always finish.** Limit retries, as Metazelda does [3], and count them. Then use a tested fallback, such as a stored good layout. Retry by continuing the same stream or by mixing in the attempt number. Never borrow seed + 1: neighbours would share a result.
8. **Undo failed steps fully.** Brogue tests whether a lake would cut the level before accepting it, and rolls back a puzzle area that cannot be completed [4].
9. **Put hand made parts in a generated frame.** Crawl's authored rooms provide challenges random layouts rarely make [6]. Dead Cells combines authored rooms with a planned graph for each level, after a fully generated try felt chaotic [17].
10. **Plan the whole, then fill.** Local rules alone do not give a sense of journey: Wave Function Collapse promises only local likeness and can fail [1]. Fix start, goal, route length and loops first, then decorate.
11. **Add loops on purpose.** Pure trees force players to walk back. Brogue adds a door where the walk around would be long [4]. Give loops a job: shortcut, choice, escape.
12. **Count what players notice.** Ten thousand different bowls of oatmeal are still oatmeal [16]. Measure route shape, length, first choice, encounter mix and landmarks, not hashes.
13. **Judge the range, not favourites.** Run a large batch, plot two or three measures, and look for clumps, holes and extremes [19]. Check the worst case along with the average.

## Workflow

1. **Write the contract.** Promises to players, hard rules, soft goals, controls, time limit, seed format. Check: every hard rule can be tested by code.
2. **Make three to five outputs by hand.** Check: people agree they are good; the contract accepts them.
3. **Write the checker before the generator.** Check: it passes the hand made ones and rejects broken ones made on purpose.
4. **Choose the simplest method that meets the contract.** Construct, construct then check, or search [23]. Diablo's generator, for one, retried when stairs did not fit or a floor was too small [22]. Output: a short note of why. Check: it says how solvability is ensured.
5. **Build in stages with a picture of each.** Brogue and a well known roguelike tutorial both show every step [4] [7]. Check: any seed can be replayed stage by stage.
6. **Integrate one floor in the game.** Check: another role plays it from the build before a batch is made.
7. **Run a batch.** Start with 1,000 seeds. See `topics/testing-a-generator.md`. Check: zero hard rule failures, all rejections counted by reason.
8. **Look at a sheet of 20 to 50 random outputs, and at the extremes.** Check: written notes on sameness and nonsense.
9. **Tune, one knob at a time.** Check: compare the same seeds before and after.
10. **Freeze and hand off.** Generator version, contract, batch report, kept seeds, known limits. Check: output for the kept seeds is stored.

## Quality checks

- Hard rule failures: 0 in the batch, with the batch size stated. Zero in 1,000 still allows a true rate near 0.3% (the rule of three), so a daily game needs more seeds or a proof.
- Same seed twice, in two processes and two browsers, gives identical data.
- Neighbouring seeds share no layout beyond what chance explains.
- Rejection rate, most retries and use of the fallback are reported.
- Median and worst generation time are given on a slow device. Work above 50 ms counts as a long task in browsers [11], so split it, use a worker or prepare ahead.
- Two or more player facing measures have a plotted spread, with the top and bottom 1% inspected.
- Every shipped bug has its seed and version kept as a fixed test.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Same seed, different result | Unseeded call, random sort, set order | Search for unseeded calls; use a proper seeded shuffle, as Brogue does [5] |
| "All valid", but players get stuck | Checker ignores locks, reach or direction | Search with the player's rules |
| Neighbouring seeds look alike | Seed + 1 retry or unmixed seeds | Retry inside the seed, hash first |
| Changing art moves enemies | One shared stream | One stream per subject |
| Page freezes now and then | Unlimited retries | Limit, then fallback |
| Every floor feels the same | Variety only in small details | Vary route, goals and rooms |
| Old shared seeds broke after an update | No version in the seed | Store version with seed |

## Where experts disagree

- **Generate freely or assemble by hand?** Assembling gives stronger moments and costs more authoring. Default to assembling for small games.
- **Prove or test?** Construction gives certainty but limits forms. Generate and check allows more, with rejections. Use construction for keys and routes, checks for the rest.
- **Wave Function Collapse for levels?** It is good for texture and detail. Path rules can be added, but cost speed and usually need backtracking [2]. Use it for filling, not planning.
- **Keep old seeds alive?** Brogue changed what seeds produce between versions when it fixed generation [5]. A daily game can version by date. Shared seeds need the version in the code.

## Working as an agent

**Files and code alone:** the contract, generator, checker, batches, counts, simple pictures as text or SVG, seed archives. **Needs outside tools:** timing on real phones, screenshots in the game, a second browser engine. **Only people can judge:** whether outputs are interesting, distinct, beautiful or worth another run. A batch proves rules, not fun. Log every seed you quote. If you could not run the code, say so and give the exact command.

## Study next

- Which measures best match players saying "I have seen this before"?
- How many authored rooms does a short browser roguelike need?
- When is a solver worth more than a constructive method?
- How should difficulty be controlled without flattening variety?
