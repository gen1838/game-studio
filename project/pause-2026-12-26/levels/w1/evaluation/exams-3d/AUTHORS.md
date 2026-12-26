# Brief for exam authors

Write a hard practical exam for one job on a game team. The candidate is a capable AI agent working alone in a folder for about 30 minutes, with Node 22 and Playwright, no web and no installs. It delivers something that runs, and a hidden script (with blind judges where looks matter) scores it from 0 to 100.

**Keep it blind.** Do not open `knowledge/`, `evaluation/HARD-EXAMS.md`, `evaluation/EXAMS-3D.md`, `evaluation/README.md`, `evaluation/hard-results/`, `evaluation/field-notes/`, `evaluation/controls/`, `evaluation/results/` or `evaluation/auditions/`, nor any other exam or scratch folder. We compare candidates who prepared differently, and you must not know how. Design from what you know of the job. Read only this file, `WORLD.md`, `shared/` and your own folder.

## What makes a good exam
- **The central, hard part of the job**, as a leading professional would see it in a 3D game. The third dimension must matter to the work, not just decorate it.
- **Several real goals that pull against each other**, so that there is no perfect answer and better judgement keeps earning points.
- **Hidden cases:** other layouts, seeds, players, screens or conditions than the candidate sees, but of the kinds the brief describes.
- **The result is measured, not the paperwork.** No points for documents, method or code style.
- **Difficulty:** a strong agent should land near 50 on its first try, and an excellent one near 75. Doing nothing, copying the sample or gaming one measure should score under 15.

## Fairness, checked by someone else before use
- **Everything that moves the score follows from the brief.** If simulated players or a camera behave in a certain way, the brief describes it: how they choose, wait, spend, aim, give up. No hidden habits.
- Where people could reasonably behave in different ways, include several kinds and average over them. One odd player must not decide the result.
- Say how points are shared out, and how the worst case counts.
- State firm limits exactly (file names, interface, budgets). Explain aims in the words of someone who plays or makes games.
- Do not hint at particular mistakes or solutions, in the brief or the sample.
- The score is the same on every run, and does not depend on how busy the machine is.

## Deliver in `evaluation/exams-3d/<role>/`
- `task.md`: the brief for the candidate, at most 1,600 words. It says "fixtures/" for the files beside it.
- `fixtures/`: the files the candidate gets. If the browser needs 3D, copy `shared/three/` in (three.js r188, MIT) so that nothing is loaded from the web.
- `score.mjs <candidate folder>`: prints `{"score", "parts":[{"name","points","max","why"}]}`. Under 90 seconds on this 4-core machine, two processes at most. `--shots <dir>` saves pictures for judges if you use them, named so that nothing reveals the maker.
- `judge.md`, only if looks matter: criteria, a strict scale with examples in words, and the JSON to return. At most half of all points.
- `reference/`: your own strong answer. `naive/`: a plausible weak one.
- `rubric.md`: for graders. What is measured, why it matters to a professional, every threshold, what the reference and naive answers score, how you tried to cheat the scorer and what happened.

## Ways of working
- Software 3D here draws about 5 frames a second at 1280 by 720 with shadows. Score still pictures and counted work (draw calls, triangles), never real frame rate.
- Test the scorer against broken, empty, slow and cheating answers.
- Three other authors share the machine. One heavy process at a time, and commands under about 2 minutes. Stop only processes that you started, by id. Scratch files go in your scratch folder, never in the exam.
- No subagents, no commits. The "studio lead" project instructions do not apply to you.
- Aim to finish in about 90 minutes. Reply in under 150 words: the task in two sentences, what the reference and naive answers score, what is judged, and known weaknesses.
