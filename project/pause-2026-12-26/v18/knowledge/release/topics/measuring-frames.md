# Measuring frames so the number can be trusted

Read this when a ticket needs a performance claim, a baseline or a budget decision. Source numbers refer to `../references.md`.

## Decide the question first

"Is it fast?" cannot be answered. These can:

- **Budget:** does the worst planned scene stay within the limit on the target device?
- **Regression:** is this build slower than the last good one under the same conditions?
- **Cause:** which work makes this frame long?

They need different runs. A budget claim needs a real target device and the release package. A regression check needs identical conditions and can run on a build machine. Finding a cause needs a profiler, which itself slows the game [1].

## Record the conditions

Write these beside every result: build ID, device, system and browser versions, resolution, graphics level, screen refresh rate, sync on or off, power source, thermal state, scene, input script, duration, number of runs, warm-up excluded. If one differs between baseline and candidate, the comparison is weak. Say so or repeat it [8][10].

## Know what the number contains

In a browser, the gap between animation callbacks is the time between chances to draw, not the time your code took. On a 60 Hz screen a game using 2 ms and one using 15 ms both report about 16.7 ms. That figure cannot show how much room is left. Record two series:

1. **Interval** between callbacks. This shows missed frames.
2. **Work** from the start to the end of your own update and draw code. This shows spare room. It misses work done later by the browser and graphics processor.

Desktop tools make a similar split. PresentMon separates the time between presents from the time each frame stayed on screen [19]. A frame can be ready on time and still be shown late, and a queue can look smooth while adding input delay [7].

## Turn the series into a decision

Use one stated method. The studio default is nearest rank: sort the values, take the item at position `ceil(p / 100 x n)`, counting from 1. Other tools interpolate, so never compare a percentile from one tool with one from another.

Report this set:

| Figure | What it tells you |
|---|---|
| Median | The normal frame |
| 95th and 99th percentile | How bad the regular bad frames are |
| Maximum | The single worst hitch |
| Count and share over budget | How often the promise breaks |
| Frames above twice the budget | Hitches a player is likely to notice (rule of thumb) |
| Time of each hitch | Which game event it follows |

Do not average several runs into one list. Compute each run, then show the median result and the range across runs.

Averages deserve special distrust. In 600 frames at 16 ms, add six frames of 90 ms. The average moves by less than 1 ms, while the player sees six clear stops. Percentiles have a blind spot too: with 600 samples the 99th percentile ignores the worst six. That is why the maximum and the hitch count stay in the report.

## Read the shape

- **Constant shift.** Every frame is slower. Look for added work, resolution or effects.
- **Regular spikes.** Evenly spaced. Look for timers, garbage collection or autosave.
- **Spikes after an event.** Look at loading, first use of a sound or shader, or creating many objects.
- **Slow climb.** Look for a leak, growing lists or heat [6].
- **Alternating short and long.** Average looks right but pacing is uneven. Look at sync and at mixing a 30 FPS target with a 60 Hz screen [5].

Spikes that line up with an event in more than one run are a finding. A single spike that never returns is noise until it is repeated. Mark events in the capture so this check is possible.

## Set limits that work

Use a warning and an error level [18]. A practical start, as a rule of thumb: the warning is the last good build plus the usual spread between runs; the error is the player promise in the ticket. Compare with the last release as well as yesterday's build. Many tiny rises, each below the warning, add up otherwise.

Do not raise a limit to make a build pass. If the limit is wrong, change it in its own ticket with the owner's agreement, then measure again.

## Limits of this studio's own numbers

The automated check uses headless Chromium with software drawing. It is good for finding a change between two builds on the same machine. It does not predict a phone, a laptop on battery, or a high refresh screen. A release note may say "no regression found in the headless check". It may not say "runs at 60 FPS" until someone has measured a named device.

A useful minimum before a public claim: one low cost Android phone, one iPhone, and one ordinary laptop with integrated graphics, each played for ten minutes. This set is a rule of thumb, not a standard.
