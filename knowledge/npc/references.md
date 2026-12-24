# NPC behaviour references

Game AI Pro chapters are free on the book's own site and were read there. Talks known only from an abstract or search excerpts are `PARTIAL`. Long files of which only the relevant parts were read are also marked `PARTIAL`, with the part named.

1. id Software, **DOOM source, `p_enemy.c` and `info.c`**, 1993, released 1997. https://github.com/id-Software/DOOM/tree/master/linuxdoom-1.10 `READ` Sound spread, limited sight, reaction counter, no ranged attack twice in a row except on Nightmare or fast mode.
2. id Software, **Quake `ai.qc`**, 1996. https://github.com/id-Software/Quake-Tools/blob/master/qcc/v101qc/ai.qc `READ` Range bands, sight sound, one second before the first ranged attack, one player check a frame.
3. Valve, **Half-Life SDK, `squadmonster.h` and `hgrunt.cpp`**, 1998. https://github.com/ValveSoftware/halflife/tree/master/dlls `PARTIAL` (squad and attack code) Squad slots, shared sightings, friendly fire checks, talk rules.
4. Valve, **Source SDK 2013, `npc_combine.cpp` and squad slot code**. https://github.com/ValveSoftware/source-sdk-2013 `PARTIAL` (squad, attack and speech code) Attack slots, fallbacks and speech spacing in a shipped shooter.
5. Valve, **Source SDK 2013, `ai_senses.cpp`**. https://github.com/ValveSoftware/source-sdk-2013 `PARTIAL` (timing code) Sense refresh rates by priority.
6. libGDX, **gdx-ai wiki, Behavior Trees**. https://github.com/libgdx/gdx-ai/wiki/Behavior-Trees `READ` Clear guide to trees, guards, shared limits, clean cancelling and hybrids.
7. Robert Nystrom, **Game Programming Patterns, State chapter**, 2014. https://gameprogrammingpatterns.com/state.html `READ` Enter and exit actions, layered and stacked machines, and when they stop fitting.
8. Godot, **Optimizing navigation performance**. https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html `READ` Repath limits, staggering and the cost of unreachable targets.
9. Godot, **Using NavigationAgents**. https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html `READ` Causes of dancing, overshoot and jitter at the goal.
10. Mikko Mononen and others, **Recast Navigation documentation**. https://github.com/recastnavigation/recastnavigation `PARTIAL` (parameters only) Sizing the walkable area from the character's body.
11. MDN, **PerformanceLongTaskTiming**. https://developer.mozilla.org/en-US/docs/Web/API/PerformanceLongTaskTiming `READ` The 50 ms browser definition.
12. MDN, **requestAnimationFrame**. https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame `READ` Callbacks follow the display rate and usually stop in hidden tabs.
13. Shaun Williams, **Accurate Pac-Man remake README**. https://github.com/masonicGIT/pacman `READ` Showing AI targets and rewinding as learning and debug tools.
14. Damian Isla, **Handling Complexity in the Halo 2 AI**, GDC 2005. https://www.gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai `READ` About 50 core behaviours in a prioritised tree, why scoring them stopped scaling, and how memory was cut.
15. Michael Dawe, **Beyond the Kung-Fu Circle**, Game AI Pro, 2013. ch. 28. https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter28_Beyond_the_Kung-Fu_Circle_A_Flexible_System_for_Managing_NPC_Attacks.pdf `READ` Eight slots round the player, one budget for creature weight and one for attack weight, a manager that hands them out.
16. Jeff Orkin, **Three States and a Plan**, GDC 2006, and **Combat Dialogue in F.E.A.R.**, Game AI Pro 2, ch. 2, 2015. https://www.gameaipro.com Dialogue chapter `READ`, planning paper `PARTIAL` (excerpts). Planning per soldier, and short exchanges that make a squad look coordinated.
17. Dave Mark and Kevin Dill, **Improving AI Decision Modeling Through Utility Theory**, GDC 2010. `PARTIAL` Scoring curves, and choosing among the best few.
18. Max Dyckhoff, **Ellie: Buddy AI in The Last of Us**, Game AI Pro 2, ch. 35, 2015. https://www.gameaipro.com `READ` Companions that stay near, help and rarely cheat, with the follow, dodge and shooting rules.
19. Martin Walsh, **Modeling Perception and Awareness in Tom Clancy's Splinter Cell Blacklist**, Game AI Pro 2, ch. 28, 2015. https://www.gameaipro.com `READ` Awareness that builds over time, and fairness against realism.
20. Epic Games, **Using the Gameplay Debugger**. https://dev.epicgames.com `PARTIAL` Live view of decisions, senses and navigation.
21. Snape and others, **RVO2 README**. https://github.com/snape/RVO2 `READ` What local avoidance does: agents share the work of not colliding.
22. libGDX, **gdx-ai wiki, Steering and Formations**. https://github.com/libgdx/gdx-ai/wiki `PARTIAL` (arrive and formation sections) Arrive with two radii, and slots that move with a group.
23. Mat Buckland, **Programming Game AI by Example**, 2005. `KNOWN` Standard teaching book. Not opened.
24. Travis McIntosh, **Human Enemy AI in The Last of Us**, Game AI Pro 2, ch. 34, 2015. https://www.gameaipro.com `READ` Simple sight test, combat roles handed out one at a time, and how play test videos changed both.
25. Brook Miles, **How to Catch a Ninja: NPC Awareness in a 2D Stealth Platformer**, Game AI Pro, ch. 32, 2013. https://www.gameaipro.com `READ` One data driven "interest" system for sights and sounds. The closest match to a small 2D game.
26. Steve Rabin, **Agent Reaction Time: How Fast Should an AI React?**, Game AI Pro 2, ch. 5, 2015. https://www.gameaipro.com `READ` Laboratory reaction times and what makes them longer.
27. Sergio Ocio Barriales, **Using Your Combat AI Accuracy to Balance Difficulty**, Game AI Pro 3, ch. 33, 2017. https://www.gameaipro.com `READ` Everyone shoots, one may hit, and a delay made of multipliers.
28. Tobias Karlsson, **Squad Coordination in Days Gone**, Game AI Pro Online Edition 2021, ch. 12. https://www.gameaipro.com `READ` Group confidence, a front line with lanes, and flanking that leaves a way out.
29. Sergio Ocio Barriales, **You Had Me at "AAAAHHH"**, Game AI Pro Online Edition 2021, ch. 11. https://www.gameaipro.com `READ` Reactions as feedback: what to react to, how strongly, how to stagger a group.
30. Baylor Wetzel and Kyle Anderson, **What You See Is Not What You Get: Player Perception of AI Opponents**, Game AI Pro 3, ch. 4, 2017. https://www.gameaipro.com `READ` Players rarely identify the strategy they face. One study of 12 design students in a turn-based game, so treat it as a warning, not a law.
31. Steve Rabin, Jay Goldblatt and Fernando Silva, **Advanced Randomness Techniques for Game AI**, Game AI Pro, ch. 3, 2013. https://www.gameaipro.com `READ` Bell curves for differences between characters, filtered chance, smooth noise over time.
32. Replicant D6, interviewed by David Jagneaux, **Recreating the Late-'90s Console Shooter Enemy AI**, 80 Level, 2026. https://80.lv/articles/solo-developer-on-recreating-the-late-90s-console-shooter-enemy-ai-for-an-fps `READ` A solo developer on readable enemies, and on limiting senses so that alarms do not cross the map.
