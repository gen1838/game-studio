# Lantern Market: room protocol, version 2

## Functions

```js
const room = createRoom(rules, tokens);   // tokens: { "<token>": "<playerId>" }

room.connect(connId, token, now);   // a socket opened. Returns a welcome or an error message
room.message(connId, text, now);    // raw text from a socket. Returns a reply message, or null
room.disconnect(connId, now);       // the server noticed that a socket closed
room.tick(now);                     // called 20 times a second
room.state();                       // see below
```

`now` is server time in milliseconds. `connId` is new for each socket. A room is never restarted while people play. No call may throw, whatever a client sends.

`state()` returns:

```json
{ "players": { "ana": { "x": 25, "y": 25, "coins": 100, "items": ["rope"], "lastSeq": 12, "connected": true } } }
```

`players` lists everyone who has a seat. `lastSeq` is the highest input that has been applied.

## Messages from the client

| Message | Meaning |
|---|---|
| `{"t":"input","seq":12,"dx":1,"dy":0}` | One 50 ms step of movement. `dx` and `dy` are the stick, from -1 to 1. `seq` starts at 1 and goes up by 1 for each player |
| `{"t":"buy","reqId":"r1","item":"rope"}` | Buy one item. The client makes the `reqId` when the player clicks |

## Messages from the server

| Message | Meaning |
|---|---|
| `{"t":"welcome","playerId":"ana","lastSeq":12,"x":25,"y":25,"coins":100,"items":["rope"]}` | Reply to `connect` |
| `{"t":"bought","reqId":"r1","ok":true,"coins":85}` | Reply to `buy`. With `"ok":false` there is also a `reason` |
| `{"t":"error","reason":"..."}` | Anything the server will not process |

## Rules

- Movement happens in `tick`. A full stick moves a player `speed` units a second in any direction. The world border stops the player.
- Inputs that arrive late or in a group still count.
- A player whose socket closes keeps the seat for `seat_hold_ms`. After that the seat is free and the player leaves `players`.
- Coins and items belong to the player, not to the seat. A player who comes back after losing the seat starts at `start` with the same coins and items.
- After a new socket opens, the client sends again every input after `lastSeq`, and every `buy` that has had no reply.
- One player has one active socket. The newest wins.
