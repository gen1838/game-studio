# Prediction and input buffers

Read this when the player's own character answers late, snaps back, or behaves differently near moving things. Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. Add up the delay first

Hlousek's sum for a server at 60 ticks a second and 50 ms round trip, with **no** prediction [26]:

| Step | ms, about |
|---|---|
| Press waits for the next frame | up to 18 |
| To the server | 25 |
| Input buffer of 4 ticks | 66 |
| Server tick, sent at its end | 17 |
| Back to the client | 25 |
| Client tick, drawing, graphics card | 50 |
| Screen (his average) | 30 |
| **Together** | **231** |

With prediction the network part goes, and the worst case is just under 100 ms. Write this table for your own game before you optimise. The buffer is often the largest line, and it is a choice.

## 2. The input buffer on the server

Inputs arrive in clumps. A short queue evens them out, and each tick in the queue is delay.

1. **Number every input.** Send the last few unconfirmed ones again in each packet [27] [28]. They are tiny: three bytes in one shipped game [29]. Over WebSocket this is unnecessary, since nothing is lost, only late.
2. **Empty queue: repeat the last input** for a few ticks, then stop, or the character seems to have a will of its own [26].
3. **Do not stop the room for one player.** The server advances on its own clock and uses the last input for whoever is late [29].
4. **Steer the length.** Tell the client to run slightly faster or slower. Rocket League can also use up zero, one or two inputs in a tick [33].
5. **Turn it on when needed.** Space Engineers keeps the buffer off and enables it when packets arrive badly, since trouble comes in waves [26].

Limit what a client may gain: at most two inputs a tick, a small capped store, and never more steps than server time allows.

## 3. Predict and correct

```
client, each tick:   send input n;  step;  history[n] = state
on server state n:   compare with history[n]
    close enough:    drop history up to n
    different:       state = server state;  replay inputs n+1 .. now
```

Two ways to repair the difference:

- **Replay** all later inputs, as above. Exact, and needs a cheap step. At 200 ms and 120 ticks a second that is 24 steps in one frame [33].
- **Shift**: add the difference to the present position and to **every** entry in the history [26]. Cheap, good for expensive physics, wrong near walls. Shift the history too, or the same error is corrected again on each packet.

Choose replay for a simple 2D character. Correct only past a tolerance, because decimals never match exactly between machines [26]. Smooth the picture, not the state, unless you use the shift method.

**Send the state behind the position:** on the ground, dashing, timers. In Space Engineers the server had the character standing while the client had it falling. The position was reset, the client fell again, without end. Sending "attached to the ground" fixed it [26].

## 4. Moving ground

The client sees a platform where it was some time ago, while the server steps it now. At 50 m a second and 50 ms that is 2.5 m [26]. So:

- Store and correct the position **relative to the thing the character stands on**.
- Attach to what one stands on, or to something large, near and moving alike. Never to small things that the character can push.
- In a small game, move platforms from the tick number, not from messages. Then client and server agree, and the problem disappears.

## 5. When not to predict

Switch to plain drawing from snapshots, and back after a calm period, when [26]:

- the character touches many things that only the server moves
- a chain of joined parts is controlled
- corrections stay large for several updates

Never predict the death of another player: bringing them back looks worse than a short wait [27]. The same goes for coins and prizes.

**Hide the rest in the design.** A wind-up, a wobble before a fall or a sound covers the wait [30]. It is cheaper than any code here.

## 6. Tests

Two clients with simulated delay (50, 150, 300 ms), 40 ms jitter, 2% loss:

- Correction count and size a minute, standing, running, against a wall, on a platform. Zero when standing.
- Two players push each other. Look at both screens.
- Stop one client's packets for 200 ms, 1 s and 5 s. The others do not wait.
- Send inputs twice as fast as allowed: distance stays the same.
- Start the client half a second ahead: it settles without a visible jump.
- Queue length over ten minutes: does not grow.
