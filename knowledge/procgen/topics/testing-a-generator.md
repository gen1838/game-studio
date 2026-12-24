# Testing a generator

Read this before you claim that a generator works, or when reviewing someone else's batch report. The method is the studio's own, built on sources in `../references.md`. Limits marked as starting points are studio guesses.

## 1. Distrust the first green table

Ask four questions of any report:

1. **Whose rules did the checker use?** A checker that shares code or assumptions with the generator repeats its mistakes. Write it apart, from the contract, using the player's rules for doors, reach and one way moves.
2. **What was counted as different?** Two floors with one enemy moved have different hashes and feel the same.
3. **What was thrown away?** A pass rate after silent retries hides how often the method fails. Count rejections by reason, the longest run of retries and each use of the fallback.
4. **What does "average" hide?** Report the median, the worst and the seed of the worst.

Measure time **per input**, not only on average. One of Returnal's best layouts finished in a couple of seconds, yet many inputs ran up to two minutes and still failed [25]. If that tail cannot be cut, generate ahead of time, keep only layouts that passed, and ship those.

Test the checker too. Take a good output and break it on purpose: key behind its own door, exit cut off, no start. If the checker accepts any of them, stop there.

## 2. The solvability search

```
state  = place + keys held + abilities
start  = start place, nothing held
repeat = move through every link whose lock and distance allow it; pick up what is there
pass   = a state at the exit is reachable, and no reachable state is stuck
```

For one key and one door, two floods are enough. Flood from the start with the door shut: the key must be inside and the exit outside. Flood again with the door open: the exit must be inside.

When you place a key by rule, choose among rooms reachable **before** its door, and handle an empty list. If the start is the only room before the door and may not hold the key, move the door, add a room or reject the floor. This corner is easy to miss, because it appears only on some seeds.

With several keys, place them in order, each reachable with the earlier ones, as Metazelda does [3]. If keys can be spent in any door, search over the number held and the doors already open.

## 3. The batch

Start with 1,000 seeds, then more for release. If a batch of N shows no failure, the true failure rate may still be about 3 / N at 95% confidence, if the seeds behave like independent samples. So 1,000 clean seeds leave room for about 0.3%, and 100,000 for about 0.003%. For a daily game, generate and store the next year of floors and check each one.

| Check | Starting limit |
|---|---|
| Hard rule failures | 0 |
| Same seed twice, compared as data | identical |
| Same seed in another process and browser engine | identical |
| Neighbouring seeds with the same layout | about none |
| Rejected attempts | reported; look into it above 50% |
| Most retries for a seed | below half of the limit |
| Fallback used | below 1 in 1,000 |
| Worst time on a slow phone | below 50 ms, or done off the main thread |

Property testing tools such as fast-check do part of this. They report the seed of a failure and shrink it to a smaller example [12].

## 4. Variety that players notice

Choose three or four measures a player would feel. For a dungeon: rooms on the main route, number of loops, where the first real choice comes, distance from key to door, encounter types met before the door. Then:

1. Plot two measures against each other for the whole batch. This is the expressive range idea [19]. Smith advises looking first at the lowest, middle and highest example of each measure, then at the plot, and drawing it again after every change to the generator [28]. Clumps show bias. Empty areas show what the generator never makes.
2. Compare the picture with your intent. A wide spread is not always good; it may contain junk.
3. Group outputs that share the same rounded measures. State the largest group's share.
4. Score the batch on quality, diversity and response to controls, the three views used in the PCG Benchmark [8]. Turn each knob and confirm that the plot moves as expected.
5. Print a sheet of 20 to 50 **random** outputs plus the extremes. Never choose the sheet by hand. Ask people which look alike and which they would play.

## 5. Keep the evidence

Save with every report: generator version, contract version, command, seed range, date, counts, worst seeds. Keep a fixed set of seeds in the tests:

- every seed that ever failed, with a note of the reason
- the extremes of each measure
- a few ordinary ones, with stored output, to catch changes nobody meant to make

When stored output changes, decide on purpose: either it is a bug, or the generator version goes up. Players who share seeds need that version in the shared code. Store finished layouts beside the seeds: a small change can give an old seed a new layout, and the bug report is then lost [25].

## 6. What a clean batch does not show

It shows that the rules held for the seeds that ran. It does not show that floors are fun, that players notice the variety, or that difficulty feels right. Report those as open, and name who should judge them.
