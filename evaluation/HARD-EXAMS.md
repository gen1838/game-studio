# Hard exams: do the playbooks help?

Written on 2026-12-24, before any hard exam was written or run. Do not change the decision rule after seeing results.

**Question.** With everything else equal, does an agent with a role's notes do better work than the same agent without them?

**Roles.** environment, npc, economy and ux: the four where a plain agent tied the trained one.

**Exams.** Each is in `auditions/<role>/hard/`. An author who has not opened `knowledge/` writes it. The candidate builds something that runs. A hidden script or blind judges score it from 0 to 100.

**The two sides.** Same agent type, model, tools, task and time guidance. The only difference is a `notes/` folder with the role's playbook, topics, references and lessons, and one sentence telling the agent to read it first.

**Calibration.** One plain agent tries each exam. If it scores above 75 or below 25, the author changes the difficulty and a new plain agent tries again. Calibration scores are thrown away, because picking an exam on which one side did badly would favour the other.

**The real run.** Three new attempts for each side. Every attempt counts, including failed ones. No reruns, except where the machine broke before any work was delivered; those are listed.

**Decision rule for each role.**
- *Notes helped:* all three attempts with notes beat all three without, and the averages differ by at least 5 points.
- *Notes hurt:* the reverse.
- *No difference shown:* anything else.

**Limits.** Three attempts a side can only show a large effect. With no real effect, one role gives a false "helped" about 1 time in 20. Candidates, authors and judges are the same family of model.
