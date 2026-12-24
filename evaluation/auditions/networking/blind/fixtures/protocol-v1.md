# Saltmarket protocol, version 1

The server decides everything. Clients send commands and draw what the server tells them.

## Commands

- `raise { cmdId, lot, by }` raises the price of an open lot by `by` gold. `by` is 20 or 30.
- `cmdId` counts up from 1 on each connection.
- The server answers every command with `ack { cmdId, accepted or rejected, reason }`.
- A client that gets no ack within 3 seconds sends the same command again with the same `cmdId`.
- The server remembers each connection's `cmdId` results for 30 seconds and answers a repeat from memory.

## Reconnecting

- The client opens a new connection with its player token.
- Commands with no ack go into the new connection's queue, numbered from 1, and are sent straight away.
- The server sends one `snapshot { asOf, lot, price, leader, gold, held }`, then every later event for that player.

## Events

- The room has one event counter, `seq`.
- Some events go to one player only, such as `gold.private`. Each player's copy of an event carries `prev`, the `seq` of the last event sent to that player.
- A client whose last event does not match `prev` asks for a new snapshot.

## Timer

- `lot.opened { lot, price, durationMs }` starts a lot. The client counts down from `durationMs` when the message arrives.
