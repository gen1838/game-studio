# Agentic game studio

A game studio made of Claude Code agents, built from your handbook and role kit. It comes with a finished pilot room, **One Dash**, so you can see the whole process working.

## Start here

1. Install [Node.js 22 or newer](https://nodejs.org), [Git](https://git-scm.com) and [Claude Code](https://code.claude.com/docs/en/overview).
2. Open a terminal in this folder and run these once:

```bash
npm install
```

```bash
npx playwright install chromium
```

3. Start the studio:

```bash
claude
```

Accept the prompt to trust the folder. The permission guard needs it.

Then talk to it. You are the studio owner and Claude is the studio lead.

| Type this | What happens |
|---|---|
| `/studio-status` | Shows what is playable, what is stuck and the next decision for you |
| `/new-ticket the player can collect three keys` | Turns an idea into a small ticket with testable checks |
| `/run-ticket DASH_01` | Builds it, tests it with a fresh QA agent and repairs it up to twice |

To play the pilot, open the `index.html` inside `release/<release id>/` in any browser. `release/current.json` names the current one.

Claude Code asks before an agent runs a command. For a command you trust, such as `node studio/studio.mjs check`, choose the option not to be asked again. If you run the studio unattended with `claude -p`, there is nobody to ask, so agents that need a command will report BLOCKED until you add allow rules yourself in `.claude/settings.json`.

## The team

All 23 agents are set up and switched on. The effects artist and the prop artist joined on 25 December 2026.

| Worker | Agents | What they own |
|---|---|---|
| Studio lead | `producer`, `designer` | Milestones, tickets, rules and scope |
| Technical lead | `architect`, `release` | Shared systems, packaging, performance, rollback |
| Gameplay engineer | `gameplay` | Movement, input, simulation, saving |
| Player experience | `art`, `ux` | Drawing, menus, cues, accessibility |
| Independent QA | `qa` | Plays each build and gives the verdict |
| World and look | `environment`, `props`, `effects`, `levels`, `characters`, `animation`, `procgen` | Places, objects, particles, routes, characters, movement, generated content |
| Sound and story | `audio`, `narrative` | Cues, music, dialogue, quests |
| Systems | `npc`, `networking`, `economy` | Enemy behaviour, multiplayer, balance |
| Players and launch | `research`, `localization`, `publishing` | Playtests, languages, store pages and patches |

An agent costs nothing until it is given work, so use only the ones a project needs. To change what a role says or may edit, change `studio/roster.json`, then run `node studio/studio.mjs sync`.

## How the agents know their craft, and keep improving

Every role has a folder in `knowledge/`:

- `playbook.md`: how leading practitioners work, with principles, steps, checks and sources. The agent reads it before every task.
- `topics/`: deeper notes, opened when a task needs them.
- `references.md`: every source, marked READ (opened), PARTIAL (excerpt or summary) or KNOWN (cited from general knowledge). No agent has read every book in its field, and these labels say so.
- `lessons.jsonl`: what the role learned from its own work.

An AI model does not learn between sessions by itself. These files are its memory, and the studio makes using them part of each job:

1. **Before work,** the agent reads its playbook and current lessons.
2. **After work,** it compares the result with its quality checks and records a lesson if it has evidence for one.
3. **A lesson starts on trial.** It is confirmed only after it holds up on a second, different case. Wrong ones are retired, never deleted.
4. **A role that fails a QA review owes a lesson** before it can start another ticket.
5. **Only you approve changes to a playbook.** Lessons that try to loosen the studio's rules are refused.

| Type this | What happens |
|---|---|
| `/study environment how to light interiors` | The agent researches a question and proposes playbook changes for you |
| `/retro DASH_01` | Turns what happened on a ticket into lessons |
| `/audition environment` | Tests a role on a hidden exercise with a separate grader |
| `/team` | Shows each role's test history and lessons |

All 21 roles passed a first blind exam. In four side-by-side comparisons, a plain agent with no playbook scored the same, so the benefit of the playbooks is not proven yet. See `evaluation/README.md`.

Study happens when you ask for it. `knowledge/LEARNING.md` explains the research behind this method.

## How a ticket moves

1. The lead writes a ticket in `tickets/` with one owner, a reviewer, a file scope and checks.
2. `start` reserves the files. A second ticket that needs the same files is refused.
3. The owner agent makes the change. `build` stops if any game file changed outside a reserved scope, or if time ran out.
4. `check` runs the protected suite in a real browser. It saves screenshots, logs and a clip.
5. A new QA agent plays the build and writes a report. `verdict` refuses it if a check or its evidence is missing. A QA pass cannot override a failed protected check.
6. A failure goes back for repair, twice at most, and then to you.
7. When a ticket passes, you decide: `node studio/studio.mjs approve <ID>`.

## What is enforced, and what is not

**Enforced by code:** which files each role can edit, which commands it can run, active tickets, file reservations, time and repair limits, complete evidence, and that no agent can approve work. In the main session, stepping outside the lead's role asks you first.

**Not enforced:**

- **Spending.** The runner does not count tokens. Set usage limits in your Claude account.
- **Scripts.** QA and engineers can run test scripts, and a script could in theory write anywhere. `build` catches changes to the game or its checks, but this is not a security sandbox.
- **Fun and clarity.** Agents cannot judge them. Ask a new player to finish the room without explaining the recharge, and watch the second gap.

## Folders

| Folder | Contents |
|---|---|
| `project/` | Brief, architecture, decisions, asset register |
| `game/` | Source of One Dash. `game/rules/` holds the numbers |
| `tickets/` | Work orders |
| `tests/acceptance/` | Protected checks. Only you approve changes |
| `tests/qa/` | QA scripts, evidence and reports |
| `builds/`, `evidence/`, `release/` | Candidates, proof and packaged games |
| `knowledge/` | Each role's playbook, sources, lessons and study notes |
| `studio/` | Roster, permission guard, lessons and ticket runner |
| `evaluation/` | Auditions, planted defects and results. Hidden from the agents |

## Check the studio itself

```bash
npm test
```

```bash
npm run planted
```

The second command plants eleven known defects in copies of the game and confirms each one is caught. It takes about a minute.
