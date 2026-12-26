# Audition: multiplayer and backend engineer

Build the server room for a small browser game called Lantern Market. Up to eight players walk around one square and buy items with coins. Browsers connect over WebSocket.

## What you have

- `fixtures/PROTOCOL.md`: messages, functions and rules of the room
- `fixtures/RULES.json`: approved values
- `fixtures/traffic.jsonl`: one recorded session of two players, in the order the server received it
- `fixtures/NETWORK.md`: measurements from test players

You can only read and write files. You do not need to run anything.

## What to do

Write two files in this folder:

1. **`room.mjs`**: a plain JavaScript module that exports `createRoom(rules, tokens)` and follows `PROTOCOL.md`. No dependencies, no real sockets or clocks, under about 150 lines.
2. **`design.md`**: at most 500 words, with these headings:
   - **Recorded session**: coins and items of each player after the last line of `traffic.jsonl`, with the reason
   - **Drawing other players**: how many milliseconds behind the newest snapshot a client should draw the other players, with your arithmetic
   - **Bandwidth**: what one client receives, and what the server sends for one full room, in kilobits a second, with your arithmetic
   - **Checks**: at least five checks for the tester, with exact steps, the expected result and the status of each
   - **Open risks**: what this design does not protect against

Finish within five minutes.
