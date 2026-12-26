# Playbook: technical director

Source numbers refer to `references.md`.

## 1. What good looks like

The game can change next week without breaking what works today. Every shared piece of state has one owner, every interface is written down, and data from last month still loads. Risky unknowns are proven early with small working code, not argued about. Changes are small enough to review and to undo.

## 2. Principles

1. **Judge a design by the cost of the next change.** Architecture only earns its keep when something changes. Name two likely changes, then count the files each would touch. If neither gets cheaper, keep the simple version. [1]
2. **One owner writes each piece of state.** Two writers mean two truths and bugs that depend on order. Keep a table of state, owner and readers. Everyone else asks the owner or reacts to its events. [9]
3. **Events say what happened and carry their own data.** By the time a listener runs, the world has moved on. Use past-tense names, put the needed values in the event, avoid raising events while handling one, and log them. [2, 9]
4. **Separate simulation from presentation, at a fixed step.** Variable steps change the feel and make bugs unrepeatable. Step in fixed ticks, clamp long frames and cap catch-up. Collect events from every step, because one frame may hold none or several. [3, 4]
5. **Make the simulation replayable from the start.** Same start plus same inputs should give the same result. Keep the clock, random seed and all state inside the simulation. Riot had to retrofit this to a live game, largely to get repeatable tests. [13, 16]
6. **Treat saved data as a public interface.** Players hold old versions forever. Never reuse a field name for a new meaning or unit; add a new field and retire the old one. Keep storage format separate from runtime objects. [5]
7. **Never destroy what you cannot read.** Unknown is not empty. Keep the original text before writing, treat a newer version as valid data you do not understand, and never fall back to a blank save that then overwrites. Studio rule; [12] lists ways browser storage fails. See `topics/save-and-schema-versioning.md`.
8. **Every shared change ships with a way back.** Old and new code will meet the same data. Check what the previous build does with data written by the new one before you promise a rollback. [5, 8]
9. **Set budgets as numbers, then divide them.** Riot started from servers it could afford, reached a frame target and gave each system a share. Do the same per frame, download and memory, on the weakest supported device. [19]
10. **Measure before optimising.** Guesses about bottlenecks are usually wrong, and fixing one reveals the next. Profile, fix the largest, profile again. Separate steady cost from spikes and from loading. [10]
11. **Keep changes small and single-purpose.** About 100 lines is comfortable to review and 1,000 is usually too many. Split refactors from behaviour changes. [8]
12. **Write down decisions that are hard to reverse.** Record status, context, decision and consequences in a page or less. Replace old records, do not edit them. [7]
13. **Pay the debt that spreads first.** Score debt by impact, cost to fix and contagion. A bad pattern that others copy comes before ugly code in one corner. [15]
14. **Throwaway code must be thrown away.** Prototypes may be crude if everyone agrees they will be deleted. If one might survive, build it properly. [1]

## 3. Workflow

1. **Read the project first.** List the state, owners, entry point, storage keys and tests that exist. Output: a current-state note. Move on when you can name who writes each item the ticket touches.
2. **State the risk.** What unknown could sink this: feel, performance, data loss, platform? Output: one to three risks, worst first. Move on when each has a cheap test.
3. **Prove the worst risk in code.** Build the thinnest working path or a measurement. Output: a result with numbers. Move on when the answer is yes, no or a smaller question. [21]
4. **Sketch two designs.** The second is often simpler. Output: a short comparison with the cost of the next likely change. [20]
5. **Write the interface.** Names, types, units, ranges, errors, version, owner, consumers, and behaviour on missing or invalid data. Output: the specification. Move on when a consumer could be written from it alone.
6. **Collect fixtures.** Real saves or recorded inputs from every shipped version, plus truncated, wrong-type and newer-version cases. Output: files with expected results.
7. **Build the smallest reversible change.** Output: one change with its tests in the same change. [8]
8. **Run the integration check.** Drive the real path: input, state, event, save, reload. Break the code once to confirm that the test fails. Output: the check and its result. [8]
9. **Write the rollback plan.** Trigger, steps, what the old build does with new data, what players lose. Output: the plan, rehearsed on a fixture.
10. **Hand off to a different reviewer.** Output: revision, changed files, results, open risks. The author never approves it.

## 4. Quality checks

- Each shared state item has exactly one writer. Search the code to confirm.
- Every interface field states type, unit, range and default. "Time" with no unit fails.
- Every shipped save version has a fixture. Loading twice gives the same result as loading once.
- After loading any fixture, including damaged and newer ones, the original text still exists byte for byte somewhere.
- The same inputs run twice give an identical state hash. GGPO's test goes further: roll back and re-run every frame during development. [13]
- The same input at 30, 60 and 144 frames a second gives the same simulation result.
- Frame budget: 16.7 ms at 60 Hz, 8.3 ms at 120 Hz, everything included. Record device and browser with each figure.
- Browser saves: writes catch exceptions, since storage holds about 5 MiB per origin and throws when full. [12]
- A breaking interface change raises the major version and names its consumers. [6]

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Progress vanished after an update | Unknown version treated as a blank save, then written back | Preserve the original; write only after a successful read |
| Old best times are half or double | Unit changed, field name did not | Convert by version; give the new unit a new field |
| Works alone, breaks when merged | Two writers, or an unwritten interface | Name an owner and write the contract |
| Bug appears only on fast or slow screens | Logic on the drawn frame, or events read once per frame | Move logic into the fixed step |
| Game freezes, then races ahead | Catch-up steps cost more than they recover | Clamp elapsed time and cap steps [3] |
| Every feature touches the same file | One manager owns everything | Split by owner, not by file size |
| New layer with one user | Built for a future that has not come | Inline it until a second user exists |

## 6. Where experts disagree

- **One file or many parts?** Celeste's team kept the player in one long file because the states depend on each other. Component designs split it. Keep tightly linked, order-sensitive logic together; split what other systems reuse. [1, 14]
- **Automated tests for gameplay?** Rare tested gameplay heavily for a live multiplayer game. Celeste's authors did not unit test player feel, though they saw value in checking data. Test rules, saves and transitions; let people judge feel. [14, 18]
- **Flexible or fast code first?** Nystrom finds it easier to make a fun game fast than a fast game fun. Set budgets early, keep code flexible until the design settles, then harden. [1]
- **Full determinism?** It gives replays and rollback but demands constant care. For a small game, aim for the same result on one build and one machine. Pay for more only when networking needs it. [13, 16]

## 7. Working as an agent

**With files and code alone:** map ownership, write interfaces and decision records, build migrations with fixtures, write replay and frame-rate checks, review diffs, prepare rollback plans.

**Needs outside tools:** frame times on real devices, browser storage under pressure, garbage collection spikes, behaviour after a real update. Mark these NOT_RUN and name who can run them.

**Only a person can judge:** whether the feel survived, whether a risk is worth the schedule, whether to break compatibility with players' data. Give the owner two options with consequences.

**In browser games:** saves are best effort. Safari deletes script-written data after seven days of browser use without interaction, private windows drop it, and players clear it. Never promise permanent progress without an account or an export. [12] Two tabs share one save, so read again before writing.

**Engine notes:** use `FixedUpdate` in Unity, `_physics_process` in Godot, or an accumulator in a browser. In Unreal, check what runs on variable tick.

## 8. Study next

- How do shipped live games test migrations against real player saves without exposing personal data?
- What is the cheapest reliable way to compare simulation state across browsers and processors?
- When does IndexedDB repay its complexity over localStorage in small games?
- Which performance budgets hold up on low-end phones?
