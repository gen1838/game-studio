# Timing and stages

Open this when you plan a new effect, when one feels weak, late or mushy, or when you owe a timing sheet. Numbers in brackets point to `../references.md`. The review method (what to sample, which curve suits which message) is in `knowledge/art/topics/effects-review.md`. Contact, hit stop and shake belong to `knowledge/animation/playbook.md`.

## The three stages

| Stage | Job | Shape of the change | Typical mistake |
|---|---|---|---|
| Build-up | Say that something comes, where, and from whom | Slow start, gathering inward, then a short sharp step | Nothing changes just before release |
| Peak | Say that it happened, exactly here | Largest and brightest within a frame or two | Grows gently, so it has no moment |
| Fade | Say that it is over, and clear the view | Fast at first, long quiet tail | Everything leaves together, or nothing leaves |

Artists use different names (cast, projectile, hit [3]; build-up, launch, projectile, impact [7]; anticipation, attack, dissipation [6]), but they agree on two things: each stage must cause the next, and each must look different from its neighbours. In a four-part effect, one artist made every part bigger than the one before [7].

**Skip the build-up when the player presses the button.** Their own shot answers at once. The build-up is for enemies and for charged moves. If the design has no warning time, do not fake one by delaying the effect.

## Sketch it with your mouth first

Break the reference into parts and take the largest first [18]. Then say the effect aloud: "fffff-TOK-shhh". The sound gives length, peaks and gaps before any art exists, and it is quicker to change [2]. Write it as a line on a time axis. Then write what each part does.

## The timing sheet

Make one per effect. Times in milliseconds from the event, never in frames, because the display rate can change.

| Layer | Starts | Peak | Gone | Size at peak | Driven by |
|---|---|---|---|---|---|
| Flash | 0 | 0 | 80 | 1.2 m | event |
| Main shape | 0 | 50 | 250 | 3 m | event |
| Sparks | 20 | 60 | 400 | 4 m | event |
| Dust | 60 | 300 | 1,200 | 3 m, 20% opaque | event, wind |

The values are an example, not a target. Fill in your own, then measure the running effect against them.

Add three facts under the table:

- **Which game signal starts it, and which one ends it.** A lasting effect ends on the rule's own end signal. It counts no seconds of its own, or picture and rule drift apart.
- **What happens if it is cut short,** by death, a scene change or a second trigger.
- **How often it can repeat,** and what the third copy in a row looks like.

## Drive everything from one number

Keep one value from 0 to 1 for the whole effect, and let size, brightness, count, light and distortion read from it. Riot's artists plan a single intensity curve first [1]. Bungie shares one hand-made curve across every part of an event, even the character's animation, so the length can change late without breaking the match [61].

In code: `t = clamp(age / life, 0, 1)`, then one function per message. Three that cover most needs:

- **Hit:** `pow(1 - t, 3)`. At once at full strength, most of it gone by half way.
- **Growing burst:** `1 - pow(1 - t, 4)` for size. It reaches nearly full size early and then creeps, which lets the player read how big it is [10].
- **Charge:** `t * t * t`, then a hard drop to zero at release.

Straight lines look mechanical, and several artists give the same correction: no value should change at a constant rate [6]. This is slow in and slow out, one of the twelve principles of drawn animation [25]. Anticipation, exaggeration and secondary action carry over just as well [1] [26].

## Rules for the peak

- **Land it on the rule.** The brightest frame and the damage are the same moment. When they cannot be, the picture may lead by a frame, never trail.
- **Show the full shape for long enough to see it.** One League of Legends artist prefers about 0.1 second for the hit frame, then lets flare, sparks and dots leave one after another [3].
- **Put a quiet beat before it.** A brief darkening, a pull inward or a colour change just before release makes the same peak look stronger. One artist's effect had no punch until he added a change of state right before the attack [16].
- **Tie cause to effect.** If shot and explosion look like two events, add a small contact burst between them [4].

## Rules for the fade

- **Stagger the exits.** Main shape first, then glow, sparks, dust. Secondary pieces last longest but are smallest and faintest [3].
- **Lose brightness before size.** Then the space is free although particles are still alive.
- **Let pieces leave in different ways.** Sparks fall, dust slows and spreads, steam is eaten away. A shared fade of opacity looks like a switch being turned down.
- **Make the end able to be hurried.** Riot found that swipes which could not blend out with the attack left clutter and confusion [20]. Give every effect a `finish()` that plays the fade in about 100 to 150 ms (rule of thumb).
- **Do not leave ghosts.** Damage is over while a little fire still lingers: artists and designers argue about this often [16]. Make what lingers clearly weaker, darker and broken up, so it does not look dangerous.

## Rhythm between effects

Danger pulses faster than a heartbeat and safety slower, a rule credited to Diablo's Julian Love [27], known here only second hand [2]. Rank the loudness of all effects before tuning one. DOOM's artist keeps shots and impacts loud and lets embers and mist step back as soon as combat begins [15]. In Prototype 2 a timer allowed one big explosion at a time, and the others nearby played a small version [57]. For a weapon, decide which part is its high point: muzzle, flight or impact. Then quieten the other two [13].

## Block-out test

If the look is still open, paint over a screenshot first [8]. Then, before any texture: plain discs, bars and cones, one flat colour each, at the real camera in the real scene. Record it. Ask someone:

1. What happened, and when exactly?
2. Whose was it?
3. When was it over?

If grey shapes answer all three, continue. If not, no texture will fix it.

## Sources

[1] [2] [3] [4] [6] [7] [8] [10] [13] [15] [16] [18] [20] [25] [26] [27] [57] [61].
