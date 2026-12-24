# Metrics and reachability

Read this before setting any distance, or when reviewing a level someone else measured. The method is the studio's own, built from sources in `../references.md`. The sample numbers are invented and were checked by script. Fights, hazards and rhythm are in `encounters-and-pacing.md`; order of work and testing are in `passes-and-playtests.md`.

## 1. Get the real reach

Do not start from a "jump range" someone wrote down. It is nearly always the flat range. For a simple jump with run speed `v`, jump speed `j` and gravity `g`, the furthest edge to edge distance to a ledge `h` higher is:

```
reach(h) = v * (j + sqrt(j*j - 2*g*h)) / g      valid while h <= j*j / (2*g)
```

Example with `v = 6`, `j = 11`, `g = 27.5`. The top of the jump is 2.2.

| Ledge height | -2 | -1 | 0 | 0.5 | 1 | 1.5 | 2 |
|---|---|---|---|---|---|---|---|
| Real reach | 5.72 | 5.29 | 4.80 | 4.51 | 4.17 | 3.75 | 3.12 |
| 85% of reach | 4.86 | 4.50 | 4.08 | 3.83 | 3.55 | 3.19 | 2.66 |

A gap of 4 is comfortable on the flat, tight one unit up and impossible one and a half units up.

Use the formula for a first pass only. Shipped controllers do not follow it: Celeste changes gravity near the top of the jump, lets a held button extend the rise and forgives late jumps by 0.1 s [2]. Step size matters too. With the common "add gravity, then move" update, the same jump peaks at about 2.02 at 30 steps a second, 2.11 at 60 and 2.15 at 120, not 2.2. So the trustworthy sheet comes from **running the game's own movement rules** over a grid of heights and recording the furthest landing.

**Keep it true after tuning.** Psychonauts 2's editor ran the real jump code to draw the arc, so a change to the jump updated every preview [14]. Do the same: generate the sheet by script from the rules module, and never copy numbers into a level note. Build one test room (a "metrics zoo") with every gap, ledge and corridor size labelled, and walk it after each change to movement.

Know which kind of number you hold. **Player metrics** are measured from the code. **Building metrics**, such as corridor width, are your decision; a common starting point is a corridor at least twice the player's width [14].

Also record:

- body width, and whether a gap is measured from the edge or from the body's centre
- reach with and without late jump forgiveness; design without it, and leave it as the player's cushion
- run up needed to reach full speed; a gap after a tiny ledge is really shorter
- head room, because a low ceiling cuts the jump
- air control for a player who presses late or lets go early

## 2. Count recharge as distance

An ability with a cooldown turns time into floor space. If a dash takes 0.2 s, its cooldown is 1.0 s from the press and the player walks at 5 units a second, the next dash is ready after `5 * (1.0 - 0.2) = 4` units of walking. A landing shorter than that forces a stop before the next gap. Stopping may be a good beat if it is meant. It is a trap if a patrol, a crumbling floor or a timer is on that landing. List every pair of uses in a row and check the ground between them.

## 3. Search for states, not rooms

A map can be fully connected and still trap a player. Search over **where you are plus what you carry**:

```
state   = room + keys + abilities + one time objects already used
moves   = links whose lock is open and whose distance is within real reach, in that direction
```

1. From the start state, find every state that can be reached.
2. Walk backwards from every state that contains the exit, and mark what can still finish.
3. Any reachable state left unmarked is a stuck state. Report the shortest set of moves that leads there.

Remember that links have directions. A drop taller than the jump is one way. A jump up may be impossible where the same gap going down is easy. Ask of every key: can I pass the last chance to take it? Ask of every checkpoint: does saving here make a stuck state permanent?

If the game removes objects, such as crumbling floors, breakable walls or limited ammunition, include them in the state or prove they come back. Generators face the same problem; see the `procgen` topic.

## 4. Report it

Write a table with one row per required move: place, direction, width, height, real reach, share used, landing length, what is below. Sort by share used. Mark the top three for a human to try first. Then list stuck states, or say how many states were searched and that none was stuck. Say which rules were simulated and which were assumed.

A completed search proves the level is **possible**. A bot that plays levels, as in the Mario AI Framework [23], can prove the same for harder cases. Skilled jumps near the limit belong off the main path, since most players lack perfect timing [14]. Neither search nor bot shows that the jump reads well, that players find the route or that it feels fair. Send those questions to a playtest.

## 5. Browser notes

- Run the checks in Node through the same rules module the game ships, at the same step size.
- Store collision apart from the picture, as separate grids or shapes [13]. Then art can change without moving a ledge. Rerun the checks anyway, because hand edits slip through.
- Make the check part of the automated tests and refuse levels that fail; Freedoom runs automated checks on its maps in the same spirit [10].
- Touch players press later and less precisely. Until the studio has its own data, treat 85% as a starting guess and ask for a touch session on the top three moves.
