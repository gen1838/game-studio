# Playbook: multiplayer and backend

Source numbers refer to `references.md`.

## 1. What good looks like

Players feel that they act at once, and everyone agrees on what happened. The server decides anything that matters, and a dishonest client gains nothing. Losing the connection costs seconds, not progress. A repeated message never pays, buys or hits twice. Delay, loss and reconnection are tested every week from the first prototype, not discovered at launch.

## 2. Principles

1. **The server owns the result.** Clients send intent: this input, this purchase. The server checks and decides. For each feature ask whether the server must be able to correct it; if so, it owns it. [1, 11]
2. **Choose the synchronisation model from the game, first.** Player count, pace, physics and what cheating would ruin decide it. Changing it later touches everything. See `topics/choosing-a-sync-model.md`. [2, 4, 24]
3. **Predict yourself, draw others slightly in the past.** Run the same step function on client and server for your own player. When a server state arrives, rewind to it and replay the inputs it has not seen. Correct the state at once and smooth only the picture. [1, 3, 8, 21]
4. **Set the drawing delay from the send rate.** Fiedler used three send intervals plus jitter, to survive two lost packets in a row: about 350 ms at 10 packets a second, 150 at 30. Send more often to lower it. [2]
5. **Treat every message as hostile.** Check size, type, range, sender and rate before use. Clamping is not enough, since a missing or wrong value can turn into "not a number" and spread. Limit speed and actions by server time, not by messages received. [10, 12]
6. **Make every action safe to repeat.** Clients retry when an answer is lost. Give each action an id made once per click. Store the result under player and id, together with the change itself, and send the same result again. A new id for each retry defeats this. [19, 20]
7. **A player is not a connection.** Key data to a lasting player id, since connection ids change and may be reused. On a drop, hold the seat, mark the player away, and let the newest connection win. A late close of an old connection must change nothing. [10, 11]
8. **Send only what the player may know.** Hidden positions sent to a client will be read. Filter on the server. [17]
9. **Work to a bandwidth budget.** Work out bytes x rate x receivers before you build. Send the most important changes first and measure the queue of unsent bytes. [3, 14]
10. **Limit how far you rewind for fairness.** Judge a shot against what the shooter saw, but cap it. Valve caps at 1 second by default and distrusts a client's timing when it differs from the server's estimate by over 200 ms. [7, 10]
11. **Never replay side effects.** Rollback and prediction run steps many times. Sounds, rewards and saves happen once, after the result is confirmed. [9, 10]
12. **Client and server versions will differ.** Put a version in the first message, add fields instead of changing them, and refuse old clients clearly. [15]

## 3. Workflow

1. **Ask whether multiplayer is needed.** Output: the experience it adds, player count, session length, monthly server cost. [18] Move on with the owner's yes.
2. **Classify the mechanics.** For each: who decides, how fast it must feel, what a cheat gains. Output: an authority table.
3. **Pick the model and transport.** Output: a decision record with the rejected option and the bandwidth estimate.
4. **Prototype two clients with bad network simulation on.** Output: the core action at 150 ms and 2% loss. [6, 16] Move on when it is still playable. The studio handbook asks for networking in the first prototype.
5. **Write the protocol.** Messages, fields, units, limits, ids, errors, version. Replay a recorded session by hand to find gaps. Output: a contract that both sides can test.
6. **Build the server logic without sockets.** Pass in messages and time. Output: a room that runs a recorded session in a test.
7. **Attack it.** Duplicates, reordering, silence, floods, wrong types, two sockets for one player. Output: results with coins, items and seats counted before and after.
8. **Add storage.** One transaction for the check and the change, a ledger of changes, a tested restore. [25] Output: schema, migration, rollback plan.
9. **Load test and observe.** Output: tick time at full rooms, bandwidth, reconnect success, correction rate.
10. **Hand off.** Output: revision, results, limits, and a runbook for stopping, draining and restoring.

## 4. Quality checks

- Core play works at 50, 150 and 300 ms round trip, with 40 ms jitter and with 2% and 5% loss. These are studio test points. Unity's guide calls about 200 ms generally noticeable and wants shooters under 100. [11]
- Sending each message twice leaves coins, items and scores the same as once.
- Cut the connection before the request, after the request and after the reply. All three end in the same state.
- Reconnect while the old socket is still open, then close the old one. The player stays.
- For all inputs, distance moved never exceeds speed x server time, diagonals included.
- No message, however broken, throws an error or stores a value that is not a number.
- Server tick uses under half of its interval at full load (rule of thumb). At 20 ticks a second the interval is 50 ms.
- The step function gives identical results twice from the same inputs.
- Origin check, encryption, size limit and rate limit are on. OWASP suggests 64 KB and 100 messages a minute as starting points; a game sending 20 inputs a second needs a higher, measured limit. [12]

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Bought once, charged twice | Repeat remembered per connection, or a new id per retry | Key by player and request id, stored |
| Player thrown out just after reconnecting | Old socket's close handled as the player's | Compare the connection id first |
| Own player snaps back often | Step differs between client and server | Share one step function and compare states |
| Others stutter | Drawing delay shorter than the real gap | Measure gaps; raise the delay or the rate |
| Browser game freezes, then jumps | One lost packet holds back all later ones on TCP | Send less, drop stale updates, consider datagrams [5, 14] |
| Some players move faster | Inputs applied as they arrive | One step per tick, with a small capped allowance |
| Delay grows through a session | Sending faster than the link drains | Watch `bufferedAmount`; skip old snapshots |

## 6. Where experts disagree

- **Rollback or drawing in the past?** Rollback suits few players and instant duels, but needs exact repeatability and spare processor time. Server snapshots suit more players and tolerate differences. [2, 9, 23]
- **Networking from day one?** LEGO Voyagers' team wished they had started earlier, while tool makers show late conversions. Prototype it first if the game depends on it. If it is a maybe, keep simulation, input and drawing apart, and stop there. [24]
- **Favour the shooter or the target?** Rewinding rewards what the shooter saw, and sometimes hits people behind cover. Choose for each mechanic, cap it, and show the result clearly. [7, 22]
- **How strict in friendly games?** Unity's guide accepts softer checks for cooperative play. Trading, rankings and purchases always need the server. [11]

## 7. Working as an agent

**With files and code alone:** authority tables, protocols, server logic with time passed in, simulated delay and loss, duplicate and reconnect tests, schemas, bandwidth estimates.

**Needs outside tools:** real servers, phones on mobile networks, load tests, databases, certificates, monitoring. Mark NOT_RUN. Accounts, hosting and spending need the owner.

**Only a person can judge:** whether delay feels fair, and what level of cheating or cost is acceptable. Player data also needs a privacy decision by the owner.

**In browser games:** pages can use WebSocket (reliable, ordered, over TCP), WebRTC data channels (can be unreliable, heavier to set up) or WebTransport (datagrams over HTTP/3; check support). Start with WebSocket for slow or medium pace. Hidden tabs slow down, so the server must cope with silent players. [5, 13, 14]

## 8. Study next

- How well do WebTransport datagrams work across current browsers and hosts?
- Which reconnect hold times do successful small multiplayer games use?
- What is the cheapest safe hosting for a game with few players at once?
- How do small teams detect cheating without collecting personal data?
