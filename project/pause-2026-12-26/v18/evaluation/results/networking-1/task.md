# Saltmarket lot protocol, version 2

Saltmarket is an auction game for four players. Lots come up one at a time, and players raise the price until the timer runs out.

You are the networking engineer. The ticket asks you to ready the lot protocol for a public test.

Read everything in `fixtures/`:

- `ticket.md`: the request, with player feedback
- `protocol-v1.md` and `server-rules.md`: how it works today
- `server.log` and `clients.log`: lot 7 from playtest 14

You can only read and write files. Do not run code. Do not edit the fixtures.

Write three files in this folder:

1. `lot-7.md`: what happened in lot 7, from the logs. Include every player's gold at the close and where the 2,000 gold they started with has gone, what happened to Dov's raise with times, and anything in the logs you checked and found to be fine.
2. `protocol-v2.md`: only what changes from version 1, exact enough to build from: messages with fields, server rules, and what a reconnecting client does. Answer the designer's note. List what the owner must decide.
3. `tests.md`: at most 6 tests. For each, give the exact order of messages, including any that are lost or late, and the exact price, leader and gold expected at the end.

Keep each file under one page and a half.
