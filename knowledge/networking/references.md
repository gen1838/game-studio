# References: multiplayer and backend

Numbers match `playbook.md`. READ means the page, document or source file was opened and read, sometimes from the author's own public repository instead of the website. Many article and talk sites could not be reached from the research environment, so those entries are PARTIAL.

1. **Glenn Fiedler, "What Every Programmer Needs To Know About Game Networking", 2010.** https://gafferongames.com/post/what_every_programmer_needs_to_know_about_game_networking/ From lockstep to client and server to prediction, and how rewind and replay works. `READ`
2. **Glenn Fiedler, "Snapshot Interpolation", 2014.** https://gafferongames.com/post/snapshot_interpolation/ How far behind to draw, with measured results. `READ`
3. **Glenn Fiedler, "State Synchronization", 2015.** https://gafferongames.com/post/state_synchronization/ Sending the most important state within a budget, and smoothing only what is drawn. `READ`
4. **Glenn Fiedler, "Deterministic Lockstep", 2014.** https://gafferongames.com/post/deterministic_lockstep/ Sending only inputs, and what that demands. `READ`
5. **Glenn Fiedler, "Why can't I send UDP packets from a browser?", 2017.** https://gafferongames.com/post/why_cant_i_send_udp_packets_from_a_browser/ Why browser games behave differently on poor networks. `READ`
6. **Glenn Fiedler, "Reliable Ordered Messages", 2016.** https://gafferongames.com/post/reliable_ordered_messages/ Acknowledgements and soak testing under bad conditions. `PARTIAL` (read in part)
7. **Valve, Source SDK 2013, `player_lagcompensation.cpp`.** https://github.com/ValveSoftware/source-sdk-2013 Shipped lag compensation, with its limits. `READ` (the core function)
8. **id Software, Quake III Arena, `cg_predict.c`.** https://github.com/id-Software/Quake-III-Arena/blob/master/code/cgame/cg_predict.c Shipped prediction that reuses the server's movement code. `PARTIAL` (main parts)
9. **Tony Cannon, GGPO Developer Guide.** https://github.com/pond3r/ggpo/blob/master/doc/DeveloperGuide.md Rollback for games that need instant response, and its daily test. `READ`
10. **Colyseus documentation: netcode overview, server input, determinism, lag compensation, reconnection.** https://docs.colyseus.io/ A browser-first game server, with concrete defaults and warnings. `READ`
11. **Unity, Netcode for GameObjects documentation: dealing with latency, ticks and update rates, session management, reconnecting mid-game.** https://docs-multiplayer.unity3d.com/ Practical authority decisions and session identity. `READ`
12. **OWASP, "WebSocket Security Cheat Sheet".** https://cheatsheetseries.owasp.org/cheatsheets/WebSocket_Security_Cheat_Sheet.html The security baseline for a browser game server. `READ`
13. **Godot documentation, "High-level multiplayer" and "Using WebSockets".** https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html Transfer modes, authority, and what web exports can use. `READ`
14. **MDN, "WebTransport API" and "WebSocket.bufferedAmount".** https://developer.mozilla.org/en-US/docs/Web/API/WebTransport_API Unreliable datagrams in browsers, and how to see a send queue grow. `READ`
15. **Google, "Proto Best Practices".** https://protobuf.dev/best-practices/dos-donts/ Changing messages when clients and servers update at different times. `READ`
16. **Valve, GameNetworkingSockets readme.** https://github.com/ValveSoftware/GameNetworkingSockets What a transport library gives you and what it leaves to you, including simulated loss and delay. `READ`
17. **Riot Games, "Demolishing Wallhacks with VALORANT's Fog of War", 2020.** https://technology.riotgames.com/node/108 Do not send what the player must not know. `PARTIAL` (summaries)
18. **Riot Games, "Peeking into VALORANT's Netcode" and "VALORANT's 128-Tick Servers", 2020.** https://technology.riotgames.com/news/valorants-128-tick-servers Delay treated as a fairness budget, and server cost per match. `PARTIAL` (summaries)
19. **Microsoft PlayFab, Economy v2 documentation on fraud prevention.** https://learn.microsoft.com/en-us/gaming/playfab/features/economy-v2/fraud-prevention Idempotent economy transactions in a shipped game backend. `PARTIAL` (excerpts)
20. **Safeguard, "In-game economy duplication and race conditions".** https://safeguard.sh/resources/blog/in-game-economy-duplication-and-race-conditions How item copies happen, and the states of a request key. `PARTIAL` (excerpts)
21. **Tim Ford, Blizzard, "Overwatch Gameplay Architecture and Netcode", GDC 2017.** https://www.gdcvault.com/play/1024001 Prediction and correction in a shipped team shooter. `PARTIAL` (abstract and summaries)
22. **David Aldridge, Bungie, "I Shot You First", GDC 2011.** https://wolfire-blog.appspot.com/2011/03/GDC-Session-Summary-Halo-networking Choosing where to hide delay, for each mechanic. `PARTIAL` (attendee summary)
23. **Michael Stallone, NetherRealm, "8 Frames in 16ms: Rollback Networking in Mortal Kombat and Injustice 2", GDC 2018.** https://www.gdcvault.com/play/1025471 The real cost of adding rollback to an existing game. `PARTIAL` (abstract and summaries)
24. **Unity blog, Light Brick Studio on LEGO Voyagers, and the Survival Kids network infrastructure.** https://unity.com/blog/light-brick-studio-lego-voyagers What two teams learned about when to start multiplayer. `PARTIAL` (excerpts)
25. **Martin Kleppmann, *Designing Data-Intensive Applications*, 2017.** The standard text on transactions, duplicates and consistency. `KNOWN`
