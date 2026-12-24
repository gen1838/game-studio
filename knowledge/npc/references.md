# NPC behaviour references

The research tools could open source code and documentation on GitHub. Talk and book sites could not be opened, so those are `PARTIAL` from search excerpts. Long files of which only the relevant parts were read are also marked `PARTIAL`, with the part named.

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
14. Damian Isla, **Handling Complexity in the Halo 2 AI**, GDC 2005. `PARTIAL` Prioritised behaviours at scale and the memory they cost.
15. Michael Dawe, **Beyond the Kung-Fu Circle**, Game AI Pro, 2013. https://www.gameaipro.com `PARTIAL` Limits on attackers and on the weight of attacks.
16. Jeff Orkin, **Three States and a Plan**, GDC 2006, and **Combat Dialogue in F.E.A.R.**, Game AI Pro 2. https://www.gameaipro.com `PARTIAL` Planning per soldier, and speech that shows coordination.
17. Dave Mark and Kevin Dill, **Improving AI Decision Modeling Through Utility Theory**, GDC 2010. `PARTIAL` Scoring curves, and choosing among the best few.
18. Max Dyckhoff, **Ellie: Buddy AI in The Last of Us**, Game AI Pro 2, 2015. https://www.gameaipro.com `PARTIAL` Companions that stay near, help and rarely cheat.
19. Martin Walsh, **Modeling Perception and Awareness in Splinter Cell Blacklist**, 2014. `PARTIAL` Awareness that builds over time, and fairness against realism.
20. Epic Games, **Using the Gameplay Debugger**. https://dev.epicgames.com `PARTIAL` Live view of decisions, senses and navigation.
21. Snape and others, **RVO2 README**. https://github.com/snape/RVO2 `READ` What local avoidance does: agents share the work of not colliding.
22. libGDX, **gdx-ai wiki, Steering and Formations**. https://github.com/libgdx/gdx-ai/wiki `PARTIAL` (arrive and formation sections) Arrive with two radii, and slots that move with a group.
23. Mat Buckland, **Programming Game AI by Example**, 2005. `KNOWN` Standard teaching book. Not opened.
