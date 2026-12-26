# References: technical director

Numbers match `playbook.md`. READ means the page or document was opened and read, sometimes from the author's own public repository instead of the website. Many article and talk sites could not be reached from the research environment, so those entries are PARTIAL.

1. **Robert Nystrom, *Game Programming Patterns*, "Architecture, Performance, and Games", 2014.** https://gameprogrammingpatterns.com/architecture-performance-and-games.html Good architecture is measured by how easy change is. Explains when throwaway code is right and what makes it dangerous. `READ`
2. **Robert Nystrom, *Game Programming Patterns*, "Event Queue", 2014.** https://gameprogrammingpatterns.com/event-queue.html How decoupled systems go wrong: feedback loops, stale world state, untraceable causes. `READ` (Keep in Mind and Design Decisions sections)
3. **Glenn Fiedler, "Fix Your Timestep!", 2004.** https://gafferongames.com/post/fix_your_timestep/ The fixed-step loop, clamping and the spiral of death. `READ`
4. **Erin Catto, Box2D documentation: Best Practices, Character Mover.** https://box2d.org/documentation/ An engine author's rules for hosting a simulation inside a game loop. `READ`
5. **Google, Protocol Buffers: "Proto Best Practices".** https://protobuf.dev/best-practices/dos-donts/ Field-level rules for data that outlives the code that wrote it. `READ`
6. **Tom Preston-Werner, "Semantic Versioning 2.0.0".** https://semver.org/ When an interface change is breaking and how to say so. `READ`
7. **Michael Nygard's decision record template and Joel Parker Henderson's ADR guide.** https://github.com/joelparkerhenderson/architecture-decision-record Status, context, decision, consequences. `READ`
8. **Google, "Engineering Practices": what to look for, small changes, the standard of review, emergencies.** https://google.github.io/eng-practices/ What a reviewer checks and how big a change should be. `READ`
9. **Godot documentation, "Scene organization".** https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html Scene ownership, injected dependencies, signals used only to respond. `READ`
10. **Godot documentation, "General optimization tips".** https://docs.godotengine.org/en/stable/tutorials/performance/general_optimization.html The measure, fix the bottleneck, measure again cycle. `READ`
11. **Godot documentation, "Saving games".** https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html Restore order, and the limits of JSON for game data. `READ`
12. **MDN, "Storage quotas and eviction criteria" and "Web Storage API".** https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria Limits, exceptions and deletion rules for browser saves. `READ`
13. **Tony Cannon, GGPO Developer Guide.** https://github.com/pond3r/ggpo/blob/master/doc/DeveloperGuide.md What it takes to save, restore and replay a simulation, and a test that proves it. `READ`
14. **Noel Berry and Maddy Thorson, Celeste `Player.cs` and its readme, 2018.** https://github.com/NoelFB/Celeste/tree/master/Source/Player A shipped example of deliberately keeping one complex system in one file. `READ`
15. **Bill Clark, Riot Games, "A Taxonomy of Tech Debt", 2018.** https://technology.riotgames.com/news/taxonomy-tech-debt Scores debt by impact, cost to fix and contagion. `PARTIAL` (summaries)
16. **Rick Hoskinson, Riot Games, "Determinism in League of Legends", article series.** https://technology.riotgames.com/news/determinism-league-legends-introduction Retrofitting recorded-input replay to a live game. `PARTIAL` (summaries)
17. **Wube Software, Factorio Friday Facts 47, 242 and 270, and the wiki page "Desynchronization".** https://factorio.com/blog/post/fff-270 and https://wiki.factorio.com/Desynchronization Save, load and replay treated as testable properties. `PARTIAL` (excerpts)
18. **Robert Masella, Rare, "Automated Testing of Gameplay Features in Sea of Thieves", GDC 2019.** https://www.gdcvault.com/play/1026366 A shipped test pyramid for gameplay code. `PARTIAL` (abstract and summaries)
19. **Riot Games, "VALORANT's 128-Tick Servers", 2020.** https://technology.riotgames.com/news/valorants-128-tick-servers A frame budget set from the business need and divided by system. `PARTIAL` (summaries)
20. **John Ousterhout, *A Philosophy of Software Design*, 2018.** https://web.stanford.edu/~ouster/cgi-bin/book.php Deep modules and designing twice. `PARTIAL` (reviews and talk summary)
21. **Mark Cerny, "Method", D.I.C.E. 2002.** Pre-production exists to remove unknowns, ending in a playable of publishable quality. `PARTIAL` (summaries)
22. **Jason Gregory, *Game Engine Architecture*.** https://www.gameenginebook.com/ Background reading: the standard map of engine subsystems. `KNOWN`
