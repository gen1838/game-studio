# Saltmarket protocol, version 2: changes from version 1

Anything not listed stays as in version 1. Times are whole milliseconds on the server's clock.

## Messages

| Message | Change |
|---|---|
| `hello { version: 2, token }` | New, first on every connection. Another version gets `refused { reason: "version" }`. |
| `raise { match, cmdId, lot, by, seenPrice }` | `cmdId` is a random UUID made once, at the tap, and kept on every resend. `seenPrice` is the price on screen at the tap. |
| `ack` | Same fields. Reasons: `closed`, `cannot_afford`, `price_moved`, `wrong_match`, `id_reused`, `bad_message`. |
| `lot.opened` | Adds `closesAt`. |
| `snapshot` | Adds `match`, `serverNow`, `closesAt`. Sent on every connection, the first included. Between lots, the lot fields are null. |
| `ping { t0 }`, `pong { t0, serverNow }` | New. 5 pings 200 ms apart after the snapshot, then one every 10 s. |

**Clock.** For a pong received at client time `t1`, `offset = serverNow - (t0 + t1) / 2`. Use the shortest round trip of the last 8. Before the first pong, use the snapshot's `serverNow` minus its arrival time. Time left is `closesAt - (client time + offset)`, never below 0.

## Server rules for a raise

Run these in order, as one uninterrupted step:

1. Ignore it if the connection is not the player's current one.
2. Wrong fields or types, or `by` not 20 or 30: reject `bad_message`. Another match: reject `wrong_match`. Store neither.
3. Look up `cmdId` **under the player, not the connection**. Same content: send the stored ack and stop. Different content: reject `id_reused` and keep the stored result.
4. `lot` is not open, or the message was received at or after `closesAt`: reject `closed`, even if the timer has not fired yet.
5. Only if decision 1 is yes: `seenPrice` is not the current price: reject `price_moved`.
6. `newPrice = price + by`. If `gold + held < newPrice`: reject `cannot_afford`.
7. Accept. `gold = gold + held - newPrice`, then `held = newPrice`. Return a different old leader's held gold as before. Send the events. This replaces rule 3 and stops gold vanishing.
8. Store the result of steps 4 to 7, rejections included, **until the match ends**. Send the ack.

A leader may still raise again, so "already leading" is never a sign of a duplicate. After every raise and close, check that all gold + held + paid equals the starting total, and log an error if not.

**Connections.** The newest connection wins. The server closes the older one with reason `replaced`, and that client does not reconnect by itself. A late close of an old connection changes nothing.

## What a reconnecting client does

1. Keep unanswered raises, unchanged, in device storage.
2. Connect, send `hello`, and send no commands yet.
3. Apply the `snapshot`, including the time left. The next event's `prev` must equal `asOf`.
4. Drop stored raises from another `match`. Resend the rest in tap order with their **original** `cmdId`.
5. Remove a raise when its ack arrives. Take price and gold only from snapshots and events, since an ack may be old.

## Answer to the designer's note

Not adopted. The time left comes from the player's device, so an altered client could always claim 0.1 s and win lots after they close. The server would have to undo a win it had already announced and charged. The real fault was Dov's countdown, 0.320 s behind, which `closesAt` and the clock fix. The server ignores any time left a client sends.

## The owner must decide

Build "if no" until there is a yes.

1. **Refuse a raise if the price moved after the tap?** Bea's button said 120 and she was committed to 150. *Yes (recommended):* nobody pays more than their button said, but fast bidding brings more refusals. *If no:* `by` is added to the current price, as today.
2. **Show the server's real time left?** *Yes (recommended):* Dov's false 0.2 s goes away, and slow connections see a lot start just below 20.0. *If no:* it counts from arrival, as today.
3. **What about taps in the last moment?** Dov's taps in the final 0.32 s arrive too late even with a correct countdown.
   - **A (recommended, needs yes to 2):** the button locks early by that player's own delay, half the shortest round trip. It is honest, but slow connections lose a moment.
   - **B:** the server closes 0.5 s after zero for everyone. More last taps count, but an altered client can bid in that gap.
   - *If neither:* some last taps are refused, as today.
