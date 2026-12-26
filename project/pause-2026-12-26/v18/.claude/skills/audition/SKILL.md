---
name: audition
description: Test whether a studio role performs at a professional level, with a hidden rubric and a separate grader.
argument-hint: role
---
Audition the role: $ARGUMENTS

1. Use a set this role has not taken. If none is left, have a general-purpose agent write one in `evaluation/auditions/<role>/<set>/` without opening `knowledge/`. Then run `node evaluation/audition.mjs prepare <role> <set>`.
2. Start a new agent of that role. Say only: "Complete the task in `knowledge/<role>/study/audition/task.md`. Write your output in that folder." Give no hints.
3. Start a separate general-purpose agent as the grader. Give it `evaluation/auditions/<role>/<set>/rubric.md` and the candidate's folder. Ask for strict pass or fail with a reason for each criterion, saved as JSON: `{"criteria":[{"id","critical","pass","why"}],"pass_mark":n}`.
4. `node evaluation/audition.mjs record <role> <set> <grade file>`.
5. On a fail, show the owner what was missed. Improve the playbook, never the rubric, and use a fresh task before claiming the role improved: passing a repeated test may only show that it has seen the answers.

## Compare with a plain agent

For a blind exam, also give the same `task.md` and `fixtures/` to a general-purpose agent in a scratch folder. Tell it not to open this project. Have a separate grader mark it with the same rubric, and save the work and `grade.json` in `evaluation/controls/<role>/`. Report both scores side by side. If they are equal, say that the exam does not show the playbook helped.
