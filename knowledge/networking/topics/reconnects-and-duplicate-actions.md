# Reconnects, repeats and trades

Read this when a ticket touches connections, purchases, rewards, trades or saved server data. Source numbers refer to `../references.md`. Points without a number are studio practice.

## The three moments of a lost connection

A client sends "buy" and the connection drops. The client cannot tell which of these happened:

1. The request never arrived.
2. It arrived and was done, but the answer was lost.
3. The answer arrived and the drop came later.

Never trying again loses purchases in the first case. Always trying again charges twice in the second. The only safe design lets the client send again and lets the server recognise the repeat.

## A request that is safe to repeat

- **The id is made at the click**, once, and kept until an answer arrives. Every retry carries the same id. A new id for each retry defeats the protection. [20]
- **The server stores it under player id and request id.** Not under the connection, which changes. Not under the request id alone, since two players may choose the same one.
- **There are three states:** unknown, in progress, finished. [20] "In progress" matters when storage is slow and the repeat arrives before the first is done.
- **A repeat gets the stored answer**, refusals included. If the same id arrives with different content, refuse it.
- **The record and the change are saved in one transaction.** Saved separately, a crash between them brings the bug back.
- **Keep records longer than any client can retry.** The client's unsent list decides that, not the seat timer.

Movement needs less. Number the inputs, ignore any number already received, and report the last one applied. Check against the last one *received*, not only the last one applied, or an input still waiting in the queue counts twice.

## Trades and shared stock

Two people act on one item. Each is honest, and the item is copied:

1. Read: the seller has one sword.
2. Read: the seller has one sword.
3. Both buyers are given a sword.

The check and the change must be one step that cannot be interrupted. In a database, put the condition into the change: reduce the stock only where stock is at least one, then see whether a row changed. For a trade, move both sides in one transaction and always lock the two players in the same order.

Write a ledger: one line for each change, with player, item, amount, reason and request id. The balance must always equal the sum of its lines. A nightly comparison finds errors before players do, and the ledger is how you repair them.

## Connection, seat and player

Keep three separate things:

| Thing | Lives for | Holds |
|---|---|---|
| Connection | One socket | Which seat it speaks for |
| Seat | One match, plus the hold time | Position, waiting inputs, connected or away |
| Player | For ever | Coins, items, finished requests |

**On a drop:** mark the seat away and start the hold. Colyseus's example uses 30 seconds. [10] Decide what the character does meanwhile: stand still, become safe, or be played by the computer.

**On return:** prove identity again with a fresh reconnect token, attach the new connection, detach the old one, send the full state, then let the client send its unanswered requests again. A page reload loses memory, so the token must be in browser storage. [10]

**On a late close:** the server may notice a dead socket long after the player has returned. Compare the connection id with the seat's current one. If they differ, do nothing.

**When the hold ends:** free the seat only. Coins, items and finished requests stay with the player.

Clear old local state in the client before applying the new state. Unity's guide warns about objects left over from before the drop. [11]

## Prediction and refusals

The client may show a purchase or a hit at once, but must be able to take it back. Show a pending state for anything with value. Play the full celebration only after confirmation. Under prediction, steps are replayed many times, so rewards and sounds must not sit inside the step. [9, 10]

## Test list

Count coins, items and seats before and after each one:

1. Drop before the request arrives, before the answer arrives, and after it.
2. Send every message twice, then three times from two sockets.
3. Reconnect in one second, while the old socket still looks open. Close the old one 20 seconds later.
4. Reconnect one second before the hold ends, and one second after.
5. Two players buy the last item in the same tick.
6. Reload the page in the middle of a purchase.
7. Restart the server between the change and the answer.
8. Two tabs open with the same player.

After every test the ledger adds up, no item exists twice, and the player is told what happened.
