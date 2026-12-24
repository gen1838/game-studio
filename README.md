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

| Worker | Agents | What they own |
|---|---|---|
| Studio lead | `producer`, `designer` | Milestones, tickets, rules and scope |
| Technical lead | `architect`, `release` | Shared systems, packaging, performance, rollback |
| Gameplay engineer | `gameplay` | Movement, input, simulation, saving |
| Player experience | `art`, `ux` | Drawing, menus, cues, accessibility |
| Independent QA | `qa` | Plays each build and gives the verdict |

Twelve specialists are written and switched off: `levels`, `audio`, `animation`, `characters`, `narrative`, `npc`, `networking`, `economy`, `procgen`, `research`, `localization` and `publishing`. Turn one on when a project needs it:

```bash
node studio/studio.mjs activate levels
```

To change what a role says or may edit, change `studio/roster.json`, then run `node studio/studio.mjs sync`.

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
| `studio/` | Roster, permission guard and ticket runner |
| `evaluation/` | Exercises that test the studio. Hidden from the agents |

## Check the studio itself

```bash
npm test
```

```bash
npm run planted
```

The second command plants eleven known defects in copies of the game and confirms each one is caught. It takes about a minute.
