# Evaluation

For the person or session that tests the studio. The guard stops studio agents from reading this folder.

## Auditions

Each role has two exercises, each with a `task.md` for the candidate and a `rubric.md` for a separate grader:

- `auditions/<role>/` is the **practice** set. The researcher who wrote the role's playbook also wrote it. An independent audit found answers inside the notes for 13 of the first 14 roles checked, so a pass shows only that the role uses its notes. It is never counted as proof.
- `auditions/<role>/blind/` was written by someone who had not seen the notes. Only this kind counts, and only the first attempt.

Run one with `/audition <role>`. Results are kept in `results/` and `results.jsonl`. `/team` shows blind results only.

- The candidate gets only the task and its files, with no hints.
- The grader must not be the candidate, and must not be the session that wrote the playbook where that can be avoided.
- One pass is one sample. It shows that the role can handle this task, not that it always will.
- Do not use a repeated exercise as proof of improvement. Have a new author write a fresh one in `auditions/<role>/<new set name>/`, without reading `knowledge/`.
- After a blind exam, add the general lesson to a playbook if it is worth it, never the exam's own case or figures.
- Never edit a rubric to turn a fail into a pass. If a rubric is wrong, record why in `rubric-changes.md` and grade again from the start.

## Do the playbooks help? Not shown yet

On 2026-12-24 all 21 roles passed their first blind exam (mostly 8/8, lowest 6/8). Four of those exams were also given to a plain agent with no playbook: environment, npc, economy and ux. It scored 8/8 on all four, the same as the trained roles. Its work and grades are in `controls/`.

- So a pass shows that a role is competent at that task. It does not show that the playbook made the difference.
- These exams are too easy to tell the two apart. They also give all the facts on paper, so they do not test looking at a picture, long projects or work between roles.
- Four exams, run once each, is a small sample. All candidates and graders use the same family of model.
- Next: write harder exams, and always run a plain agent beside the trained one. Cut any part of a playbook that never changes a result.

## Planted defects

```bash
node evaluation/planted.mjs
```

This plants known defects in copies of the pilot game and checks that the automated suite catches them. It tests the suite, not the agents.
