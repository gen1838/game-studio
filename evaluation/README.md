# Evaluation

For the person or session that tests the studio. The guard stops studio agents from reading this folder.

## Auditions

Each role has a practical exercise in `auditions/<role>/`: `task.md` for the candidate, `rubric.md` for a separate grader. Run one with `/audition <role>`. Results are kept in `results/` and `results.jsonl`, and `/team` shows the history.

- The candidate gets only the task and its files, with no hints.
- The grader must not be the candidate, and must not be the session that wrote the playbook where that can be avoided.
- One pass is one sample. It shows that the role can handle this task, not that it always will.
- Do not use a repeated exercise as proof of improvement. Write a fresh one.
- Never edit a rubric to turn a fail into a pass. If a rubric is wrong, record why in `rubric-changes.md` and grade again from the start.

## Planted defects

```bash
node evaluation/planted.mjs
```

This plants known defects in copies of the pilot game and checks that the automated suite catches them. It tests the suite, not the agents.
