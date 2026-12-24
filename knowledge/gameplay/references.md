# References: gameplay engineer

Numbers match `playbook.md`. READ means the page, document or source file was opened and read, sometimes from the author's own public repository instead of the website. Many article and talk sites could not be reached from the research environment, so those entries are PARTIAL.

1. **Glenn Fiedler, "Fix Your Timestep!", 2004.** https://gafferongames.com/post/fix_your_timestep/ The fixed-step loop, clamping long frames, drawing between two states. `READ`
2. **Noel Berry and Maddy Thorson, Celeste `Player.cs` and its readme, 2018.** https://github.com/NoelFB/Celeste/tree/master/Source/Player The real player code of a game praised for its feel, with every timing value. `READ`
3. **Robert Nystrom, *Game Programming Patterns*, "Game Loop", 2014.** https://gameprogrammingpatterns.com/game-loop.html Loop designs compared, and the limit on catch-up steps. `READ`
4. **Robert Nystrom, *Game Programming Patterns*, "State", 2014.** https://gameprogrammingpatterns.com/state.html From tangled flags to state machines, side-by-side machines and stacks. `READ`
5. **Erin Catto, Box2D documentation: Best Practices, Character Mover.** https://box2d.org/documentation/ Hosting physics in a game loop, reading events each step, moving characters. `READ`
6. **Godot documentation, "Physics interpolation": introduction and use.** https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/ Why drawing lags one tick, resetting after a teleport, testing at a low tick rate. `READ`
7. **Godot documentation, "Troubleshooting physics issues".** https://docs.godotengine.org/en/stable/tutorials/physics/troubleshooting_physics_issues.html Causes and fixes for tunnelling. `READ`
8. **Godot documentation, "Using CharacterBody2D".** https://docs.godotengine.org/en/stable/tutorials/physics/using_character_body_2d.html Moving a character by motion and collision response. `READ`
9. **MDN, "requestAnimationFrame()".** https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame Follows the display rate, stops in background tabs, supplies a timestamp. `READ`
10. **MDN, "Page Visibility API".** https://developer.mozilla.org/en-US/docs/Web/API/Page_Visibility_API Hidden is not the same as unfocused; timers slow down when hidden. `READ`
11. **MDN, "KeyboardEvent.repeat".** https://developer.mozilla.org/en-US/docs/Web/API/KeyboardEvent/repeat Held keys send repeated `keydown` events. `READ`
12. **MDN, "Using the Gamepad API".** https://developer.mozilla.org/en-US/docs/Web/API/Gamepad_API/Using_the_Gamepad_API Gamepads are read by polling, not by press events. `READ`
13. **Maddy Thorson, "Celeste & Forgiveness".** https://maddymakesgames.com/articles/celeste_and_forgiveness/ The designer's list of hidden help for the player. `PARTIAL` (summaries)
14. **Maddy Thorson, "Celeste and TowerFall Physics".** https://maddymakesgames.com/articles/celeste_and_towerfall_physics/ Whole-pixel movement with actors and solids. `PARTIAL` (summaries)
15. **Kyle Pittman, "Math for Game Programmers: Building a Better Jump", GDC 2016.** https://www.gdcvault.com/play/1023148 Build a jump from height and time instead of raw gravity. `PARTIAL` (abstract and summaries)
16. **Steve Swink, *Game Feel*, 2008.** Background reading: real-time control, response time and polish as one subject. `PARTIAL` (excerpts and reviews)
17. **Robert Masella, Rare, "Automated Testing of Gameplay Features in Sea of Thieves", GDC 2019.** https://www.gdcvault.com/play/1026366 Large-scale automated testing of gameplay rules. `PARTIAL` (abstract and summaries)
18. **Jared Cone, Psyonix, "It IS Rocket Science! The Physics of Rocket League Detailed", GDC 2018.** https://www.gdcvault.com/play/1024972 A fixed 120 Hz physics step in a shipped action game. `PARTIAL` (summaries)
19. **Christer Ericson, *Real-Time Collision Detection*, 2004.** Standard reference for swept tests and collision geometry. `KNOWN`
