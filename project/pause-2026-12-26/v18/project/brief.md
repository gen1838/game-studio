# Brief: One Dash

**Promise to the player.** You have one dash. Read the gap, spend it well, and reach the door.

| | |
|---|---|
| Audience | People who like short, precise platform games |
| Genre | Single screen platformer |
| Engine | None. Plain JavaScript and Canvas 2D in the browser |
| Runtime tested | Chromium through Playwright 1.63 |
| Inputs | Keyboard, gamepad, touch buttons |
| Milestone | One room that a player can start, understand, fail, retry and finish |

## Loop

- **Action:** walk to a ledge and dash across the gap.
- **Reward:** solid ground, then the door and a recorded best time.
- **Failure:** you fall into the gap.
- **Recovery:** one press puts you back at the start with the dash ready.

## The question this milestone answers

Can a new player work out when the dash is ready again without being told?
The second gap comes soon after the first, so a player who rushes will press too early.
The title screen lists the controls and deliberately does not explain the recharge.

**What would change our mind:** if new players keep missing the second gap and cannot
say why, change the cue first, then the timing, then add a tutorial line.

## Left out of this milestone, with reasons

| Deferred | Reason |
|---|---|
| Jumping | It would give a second way over the gap and hide whether the dash works |
| Enemies, scoring, more rooms | They add content before the core action is proven |
| Music | Sound cues are enough to test readiness |
| Native desktop packages | A browser build answers the question for less |

## Limits

- No spending and no third party art or audio.
- Two repair rounds per ticket, 60 minutes per ticket.
- The studio owner approves direction, spending and public release.
