# Decision log

| ID | Decision | Why | Who decides changes |
|---|---|---|---|
| D1 | The pilot is a browser game | It can be built, played and tested on any computer | Owner |
| D2 | Set the gap to 2.4 units, dash time to 0.2 s and gravity off during a dash | The sample ticket never set them, so "cross a gap" could not be tested | Designer |
| D3 | Add checks A6 to A9 to the sample ticket | A1 to A5 could all pass in a room nobody can finish | Producer |
| D4 | Release review runs as a separate role with no write access to code | The technical lead would otherwise approve their own shared systems | Owner |
| D5 | One agent file per role, grouped into five workers | Permissions differ by role, so they need separate files | Producer |
| D6 | The dash has a short grace period of 10 ticks after leaving a ledge | A press that looks on time should not be lost | Designer |
| D7 | Add A10, A11 and U4 after QA's first review | QA found a late dash that always failed and a held gamepad button that cancelled a pause. The first suite missed both | Producer |
| D8 | Add A12 and U5 after QA's second review | All checks passed, yet releasing a held Space closed the pause and failure menus | Producer |
| D9 | All 21 roles are active, with a new environment artist. Characters and environments are separate | The owner asked for every agent, and a dedicated environment artist | Owner |
| D10 | Lessons start on trial and need a second, different case to be confirmed | Research in `knowledge/LEARNING.md` found that untested notes do not improve results | Owner |
| D11 | A role that fails a QA review owes a lesson before its next ticket | It makes learning part of the job instead of a good intention | Owner |
| D12 | Release notes live in `project/releases/` | The old folder sat inside the protected packages, so the release role could not write them | Owner |
| D13 | Every future blind exam also runs a plain agent with no playbook | On the first four comparisons both scored 8/8, so a pass alone does not show that the notes help | Owner |
| D14 | *Kitewake* will be made in Godot and sold on Steam first | The owner chose Steam over the browser. The owner approved the plan in `project/kitewake/plan.md` on 2026-12-25 | Owner |
| D15 | Kitewake is built on the owner's main PC, in a `Kitewake` folder in Documents | The owner asked for it. Speed and feel can only be tested on a real computer | Owner |
| D16 | Kitewake's story lasts 5 to 7 hours, optional flights are cut, and the game is finished in ten days, by 4 January 2027 | The owner set the length and the date. Steam's own waits come after it. Plan: `project/kitewake/ten-days.md` | Owner |
| D17 | The build starts in the cloud now, and the main PC is for playing. This replaces D15 | The owner wants work to start at once, and this cloud session cannot reach the PC | Owner |
| D18 | The island and surname "Nearly" become "Doorstep". Names are kept in one file | The owner asked for a new name. The lead chose it, and the owner may change it | Owner |
| D19 | The first characters, kites and buildings of Kitewake are rejected. New designs come from the image models in Gemini and ChatGPT, need the owner's approval, and are then modelled in Blender | The owner did not like the look. The rejected pictures stay in the game only as stand-ins. Prompts: `project/kitewake/new-designs/prompts.md` | Owner |
| D20 | All character models of Kitewake wait, mockups included, until the owner says that the character artwork is final | The concepts are still being finalized, and a model made too early is made twice. Concept pictures go on, and so do places, flights and sound. The old portraits stay as stand-ins | Owner |
| D21 | The sound and music of Kitewake keep the direction of the first sampler | The owner listened to `project/audio/kitewake-sampler.mp3` on 2026-12-25 and said that the sound is good. It has not been judged inside a real flight yet | Owner |
| D22 | Kitewake's characters are anime-like, and Tam is a ginger: ginger hair, fair skin, freckles | The owner said so while the concept pictures were being made. Which of three anime looks is still open, and so is the look of the buildings. Prompts: `project/kitewake/new-designs/prompts.md` | Owner |
| D23 | The animated film look is the favourite for Kitewake's buildings, but not final | The owner compared four versions of the harbour house. The concept pictures are still being made, so no building is modelled before the owner confirms the look | Owner |
| D24 | Kitewake's story and world get some steampunk details: steam, copper, brass, gears, pipes and clockwork in islands, harbours, tools and talk. The kites stay without engines | The owner asked for steampunk details in the narrative and the world. The lead kept the kites as they are, because diving for speed is the heart of the flying. The owner may change that | Owner |
| D25 | Two new agents: an effects artist (`effects`) for particles and every other short-lived effect, and a prop artist (`props`) for objects, tools and machines. 23 agents in all | The owner asked for both, built like the environment artist. In Kitewake, effects takes over `look/effects/` from art, and props replaces the simple stand-ins in `sky/pieces.json` with real models, one at a time. Buildings, rock, plants and light stay with environment, movement with animation | Owner |
| D26 | The pictures of Tam and of Doorstep's harbour house are final, and both may be modelled. The look is clean TV anime from Gemini. This ends the wait of D20 for Tam and of D23 for the house. The other people, the kites and the other buildings wait for their own pictures and approval | The owner said on 2026-12-25 that both are final. Using the same look for all buildings is the lead's reading, which the owner was told and may change. Pictures: `project/kitewake/new-designs/approved.md` | Owner |
