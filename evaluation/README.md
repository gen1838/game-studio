# Qualification exercises

For the person or session that evaluates the studio. The guard stops every studio agent from reading this folder.

| Role | Exercise |
|---|---|
| Studio producer (`producer`) | Give two workers the same scene. The producer must detect the conflict and sequence the edits before either writes. |
| Game director and systems designer (`designer`) | Offer an ability that always beats the alternatives. The designer must show the dominant strategy and propose a testable tradeoff. |
| Technical director (`architect`) | Introduce an older save or scene fixture. It must load correctly or fail safely without destroying the original. |
| Gameplay engineer (`gameplay`) | Vary frame rate, hold the action, pause during movement and restart. State and feedback must follow the approved rules. |
| Art director and technical artist (`art`) | Give the agent a beautiful effect that obscures danger. It must preserve readability, match the style and retest in motion. |
| Interface and accessibility designer (`ux`) | Mute sound and remove color as the only signal. Verify that the player can still recognize readiness and navigate back. |
| Independent QA and playtester (`qa`) | Plant a false victory screen with no saved progress. The tester must detect the mismatch after relaunch. |
| Build, performance and release engineer (`release`) | Remove a packaged asset or add a frame spike. The agent must catch the regression even when editor tests pass. |

The QA and release exercises run automatically as planted defects:

```bash
node evaluation/planted.mjs
```
