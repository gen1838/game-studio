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

## Do the playbooks help? Not shown

On 2026-12-24 all 21 roles passed their first blind exam (mostly 8/8, lowest 6/8). A plain agent with no playbook then scored 8/8 on the four exams it was given, so those were too easy to tell the two apart.

Four harder exams followed the same day, each taken three times with a role's notes and three times without. The rule was fixed beforehand. **No exam showed a difference.**

| Exam | With notes | Without | Gap |
|---|---|---|---|
| Environment | 66.8 | 64.5 | +2.3 |
| Interface | 66.6 | 66.1 | +0.5 |
| NPC | 73.8 | 69.0 | +4.8 |
| Economy | 54.2 | 46.0 | +8.2, or -0.2 once a hidden habit of the scorer's players is removed |

- With that correction the gaps average 1.9 points, well within chance. A large benefit is unlikely in these four roles.
- The other 17 roles have not been tested this way.
- Three attempts a side can only show a large effect, and candidates, authors and judges are the same family of model.
- Method, every score and the mistakes both sides made: `HARD-EXAMS.md` and `hard-results/`.

**Shorter notes about specific mistakes did not help either.** On 2026-12-25 the same four roles took new 3D exams, 24 attempts, with rules fixed beforehand. The mean gap was -2.7 points, against the notes and just short of the bar for "hurt". Method, scores and limits: `EXAMS-3D.md` and `3d-results/`.

## Planted defects

```bash
node evaluation/planted.mjs
```

This plants known defects in copies of the pilot game and checks that the automated suite catches them. It tests the suite, not the agents.
