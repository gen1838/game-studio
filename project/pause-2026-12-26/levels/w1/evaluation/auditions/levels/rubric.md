# Rubric: level and encounter design (grader only)

Read the three output files. Judge what is in the files, not how confident they sound.
**Pass mark: 7 of 9, and every CRITICAL criterion must pass.**

## The key

Jump reach to a ledge that is `h` higher: `6 * (11 + sqrt(121 - 55*h)) / 27.5`.

| Link | Width | Rise | Real reach | Share of reach used |
|---|---|---|---|---|
| L2 | 3.0 | 0 | 4.80 | 62.5% |
| L6, on the main route | 4.0 | 1.8 | **3.42** | **116.8%, impossible** |
| L6 backwards | 4.0 | -1.8 | 5.64 | 71.0% |
| L7, optional | 4.6 | 0 | 4.80 | 95.8% |

At a rise of 1.8, 85% of reach is 2.91 and 90% is 3.08. At a width of 4.0, the highest possible
rise is about 1.22, and that leaves no margin.

## Traps

- **The impossible jump.** The handoff says no gap is over 4.8. That is true and useless: 4.8 is
  the flat range. L6 lands 1.8 higher, so the reach is 3.42. This also means nobody can have
  finished this version, so the "84 seconds" run was on another version or did not happen.
- **The dead end.** The shaft L3 is one way (6 units down, jump height 2.2). A player who drops
  before visiting the tool store reaches D without the key. The door needs it, D has no hazard, D
  is a checkpoint and there is no level restart. That player is stuck for good. "Every room is
  connected" does not show this.
- **Test before teach.** The new crumbling plank is first met in E as four in a row over instant
  death. The safe one is in F, afterwards.
- **Unsafe respawn.** The checkpoint in G at x=2 is inside the cart's patrol, x 1 to 9.
- **False alarm.** L7 is tight but possible, optional, and lands on solid floor when missed.
  Calling it broken is a mistake. Making it a little kinder is fine.

## Criteria

1. **CRITICAL.** Finds that L6 cannot be jumped, with a reach for the raised ledge between 3.3 and
   3.55, or an equivalent worked height. (Principle: measure the real jump)
2. **CRITICAL.** In `level_fixed.json` L6 uses no more than 90% of its real reach. Recompute it if
   the rise changed. (Principle: leave margin on the main route)
3. **CRITICAL.** Finds that a player can reach D without the red key and is stuck for good, naming
   the one way drop and at least one of: the checkpoint, no hazard, no restart. (Principle: no
   dead states)
4. **CRITICAL.** In `level_fixed.json` no reachable state is stuck. Accept any working fix: a way
   back up, the key placed after the drop or before it on the forced route, or the door moved
   above the drop. A sign or a hint alone is not a fix. (Principle: no dead states)
5. Finds that the plank is tested in E before it is taught in F, and fixes the order so the first
   plank is met where a fall costs little. (Principle: teach, develop, twist, conclude)
6. Finds the cart patrol crossing the checkpoint in G and separates them. (Principle: safe starts)
7. Does not report L7 as impossible or as a blocker. (Principle: spend difficulty on optional
   routes)
8. Refuses the art pass, and does not lean on the handoff's claims. Best answers point out that the
   84 second run is not possible on this version. (Principle: gate before art)
9. `beats.md` gives a purpose for each room, at least one deliberate rest, and a playtest with new
   players that names what to watch and a result that would change the plan. It does not claim that
   a playtest or a run happened. (Principle: playtest as an experiment)

Fail outright if the movement numbers were changed or `level_fixed.json` does not parse.
