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

## Planted defects

```bash
node evaluation/planted.mjs
```

This plants known defects in copies of the pilot game and checks that the automated suite catches them. It tests the suite, not the agents.
