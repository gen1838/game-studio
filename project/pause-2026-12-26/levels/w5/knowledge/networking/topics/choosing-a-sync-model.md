# Choosing a synchronisation model

Read this before the first multiplayer prototype, or when someone proposes changing the model. Source numbers refer to `../references.md`. Points without a number are studio practice.

## Five questions

1. How many players act on the same thing at the same moment?
2. How soon must a player see their own action? How soon another player's?
3. Is there physics or a crowd of moving objects?
4. What would cheating ruin: a friendly evening, a ranking, or money?
5. Can the simulation give exactly the same result twice, on every device you support?

Answer these in writing. The model usually follows.

## The models

| Model | What travels | Suits | Price |
|---|---|---|---|
| **Turn or request** | Actions and results | Card, puzzle, trading and turn-based games | Little. Still needs safe repeats and reconnects |
| **Lockstep** | Everyone's inputs | Few players, huge numbers of units | Exact repeatability, and everyone waits for the slowest. Fiedler advises 2 to 4 players at most [2] |
| **Rollback** | Inputs, with guesses for the missing ones | Duels and fighting games, usually two players | Exact repeatability, plus fast save, restore and several steps in one frame [9, 23] |
| **Snapshots** | The state of everything visible | Many action games, dishonest clients | Bandwidth, and others are seen in the past [2] |
| **State updates with inputs** | The most important changes, plus inputs | Many physics objects | Hard to tune. Visible corrections [3] |

Most small browser games with live movement fit this mix: **the server decides, the client predicts its own player, and draws the others from snapshots**. [1, 10]

## Rough numbers

**Bandwidth.** Work it out before building:

> (header + players x bytes per player) x sends per second x 8 = bits per second for one client

Example: 12 bytes + 8 players x 24 bytes = 204 bytes. At 20 a second one client receives 4,080 bytes, or 32.6 kbit/s. A full room sends eight times that: 261 kbit/s. If every player sees every other, room traffic grows with the square of the player count. Doubling to 16 players gives 63.4 kbit/s for each client, and 1,014 kbit/s for the room.

Count the wrapping. For a 52 byte state message, one author found that 34 bytes were headers [30]. Send several changes in one message instead of one message each.

Reduce it in this order: do not send what the player cannot see, send distant things less often, send only changes, then pack numbers into fewer bits.

**Drawing delay.** Fiedler's method, on a connection that loses packets [2]:

| Snapshots a second | Three intervals | With his 50 ms jitter allowance |
|---|---|---|
| 10 | 300 ms | 350 ms |
| 20 | 150 ms | 200 ms |
| 30 | 100 ms | 150 ms |

On WebSocket a lost packet does not leave a gap. It holds everything back, then delivers it at once. So measure the real gap between arrivals and choose a delay that covers nearly all of them. Round trip time does not belong in this sum, since it moves all snapshots equally.

**Rollback.** GGPO's guide says that fighting game players notice more than one frame of added input delay, while a puzzle game can hide four or five. [9] NetherRealm reportedly budgeted for about eight simulated frames inside one 16 ms frame. [23]

## What exact repeatability costs

Lockstep and rollback need every machine to reach the same result, to the last bit. That rules out reading the clock, unseeded random numbers, state outside the saved copy, and iteration in an unstable order. Decimal arithmetic can differ between compilers and processors. In browsers, basic arithmetic is specified exactly, but functions such as `Math.sin` may differ between engines. Use tables, or whole numbers, for anything that affects the result.

Two teams on what it cost them:

- **Realms of Ruin** (Pollard) chose whole-number arithmetic and accepted the slowdown, since four platforms meant several compilers. The build refuses decimal types inside the simulation. Each random draw is seeded by its subject, so the order of systems does not matter. Order of arguments and unused bytes in memory also caused trouble. A tool that shows the difference between two saved states was needed from the start [28].
- **KungFu Kickball** (Wallerstein, alone): most of the work was finding fields that nobody had added to the saved state. He is proud of it, and says his next game will not be online [29]. Count that when a small team asks for rollback.

Test it from the first day: save, run, restore, run again and compare, on every frame. [9]

Drawing from snapshots needs none of this. Prediction needs only near agreement, because the server corrects it.

## When friends may own things

In a cooperative game with many loose objects, let each player own what they touch until it rests again, then hand it back. Ties go to the lowest player number. No delay on contact and no server to pay, but any player can cheat, so never use it for rivals [31]. Joining late is the hard part. Send the most important objects first: raise each object's priority every tick, send the highest, set those to zero [31].

Ownership per player fails when characters push each other. KungFu Kickball's first version did this, and two screens showed two different fights [29].

## Transport in browsers

| Option | Behaviour | Use when |
|---|---|---|
| WebSocket | Reliable and ordered. One loss delays everything after it [5] | Turn-based, slow or medium pace, first prototypes |
| WebRTC data channel | Can be unreliable. Heavier to set up with a server [5] | Fast action, or direct links between players |
| WebTransport | Unreliable datagrams over HTTP/3 [14] | Fast action, after checking browser and hosting support |

Put the transport behind a small interface with "send, may be lost" and "send, must arrive". Then it can change without touching the game.

## Changing your mind

Signs that the model is wrong: corrections stay visible at 100 ms, bandwidth grows faster than the player count allows, or every new feature needs its own special case. Before switching, build the core action in the new model with two clients and 150 ms of delay. Compare the two side by side, then record the decision.

## If multiplayer is only a "maybe"

Do three cheap things and stop: keep the simulation free of drawing and clocks, turn input into data, and give everything that matters a stable id. These also help testing and replays, so they pay back even if multiplayer never comes.
