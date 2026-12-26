# Smoke, steam and fire

Open this for chimneys, boilers, vents, engines, burning things, explosions' clouds, mist and embers. Numbers in brackets point to `../references.md`. The older physics comes from Faraday [35] and Tyndall [36]; the notes are in `../study/2026-12-25-faraday-tyndall-flame-steam.md`.

## Know which one you are making

| | Steam | Smoke | Dust |
|---|---|---|---|
| What it is | Water drops formed as hot vapour cools | Unburnt specks in hot air | Solid grains thrown up |
| At the source | **Clear gap, then white** [36] | Thick and dark at once | Thick at the ground |
| Movement | Fast jet, then slows and curls | Rises, rolls, leans with the wind | Kicked out, slows, hangs, sinks |
| How it ends | Eaten away, leaves nothing [36] | Spreads into haze | Settles or drifts off |
| Colour | Takes the colour of the light | Own colour, brown to black to pale grey | Colour of that ground |
| Weather | Long plume in damp air, short in dry [36] | Little change | None in rain |

Most weak steam is white smoke. Three details fix it: the gap at the nozzle, high speed at first with strong slowing, and an end by dissolving.

## Smoke

**Movement.** Hot gas pulls in cool air at its edges, so a plume gets wider, slower and paler with height. Copy that with four curves over life:

- size up, fast first then slower
- speed down through damping, never constant
- opacity: quick rise, long fall, never starting at full
- spin: small, both directions, slowing

**Rolling.** Real smoke turns over itself at the edges. A flat card cannot, so suggest it: distort the texture so the inside flows upward while the edges lag, or let light and shade move across the puff.

**Light.** Lighting matters more than detail. Persson's rule from a shipped engine is that particles must fit the light around them, and even one light per corner of the sprite beats none [52].

- Treat a puff as a ball: bend normals outward from its centre [52].
- Let light through from behind, stronger where the smoke is thin [52].
- Do not expect a normal map to do it. Smoke is a volume and has no surface, which is why it often still looks flat [54].
- If you can afford no light, choose dark smoke or keep light and shade close in value. Then missing shadows are hard to see [54].

**Layers.** A steam vent in Ghost Recon Breakpoint needed two emitters: one for the overall column, one for its birth at the ground. Two more, for ground wisps and thin outer steam, appear only close up [19]. Build in that order and stop as soon as it reads.

**Few and large.** A dense cloud of many small faint sprites costs far more than a few large ones with a good moving texture, and usually looks worse [58].

## Fire

**What to copy from a real flame [35]:**

- The root is darker or thinner than the middle. Fuel there is not burning yet.
- It is a skin, not a ball. Brightness sits where fuel meets air.
- A large flame is many separate tongues, each alive for a moment. The shape we remember never exists at one instant.
- Smoke begins where the flame ends. Too little air means more, darker smoke.
- Bigger fires puff more slowly. The rate falls with the square root of the width [37], so four times as wide is about half as fast.

**Build:**

1. Large tongues first: stretched cards or a mesh with noise that scrolls upward, cut by a threshold that rises with height.
2. Colour by heat, not by position: brightest in the lower middle, then yellow, orange, dark red at the torn tips.
3. A few loose tongues that detach and shrink.
4. Smoke that starts at the tips, dark first.
5. Embers: few, uneven, lifted, slowed and pushed sideways.
6. A light that flickers gently. Use slow noise with a small range, so it stays inside the flash limits in `safety-and-review.md`.

**From light to dark in one particle.** With premultiplied alpha, a particle can begin as added light and end as covering smoke. There is no second system and no pop at the change [53] [57]. Use it for explosions, exhaust and torches.

**Scale lies in speed.** Small fire is quick and nervous, large fire slow and heavy. Scaling a torch up to a house without slowing it makes a giant torch.

## Explosion clouds

1. Flash and spikes, one to three frames.
2. Fireball: near full size in the first tenth of its life, then almost still.
3. Heated smoke: dark, with light showing in the cracks and closing.
4. Clearing: holes, thin remains, wind takes over.

The first parts are very fast and the last ones slow [5]. Take something away early: in busy play the lingering smoke is usually what must go. Halo 3 pulled such clouds out for both speed and clarity [51].

## Steam machines

- A valve does not flow, it bursts: a sharp start, a steady jet, a cough at the end.
- Tie pressure to the machine. One value from the machine (speed, load, damage) drives rate, speed and length of the plume.
- Vary the interval by at least a third, or several pipes will pulse together. Bungie builds lightning from random waits for the same reason [61].
- When the machine moves, puffs stay in world space and take only part of its speed.
- Place vents with the props role. A vent without a reason in the machine is decoration.

## Checks

- Freeze at the nozzle: is there a clear gap in the steam?
- Put the plume against bright sky and against dark ground. Does it read on both?
- Turn the sun by 90 degrees. Does the light side follow?
- Does the plume lean with the same wind as leaves and flags?
- Play it for a minute. Can you spot the loop, a repeated puff or two sources in step?
- Fly or walk through it. Is there a hard cut where it meets walls, or a full-screen flash of grey near the camera?

## Sources

[5] [19] [35] [36] [37] [51] [52] [53] [54] [57] [58] [61].
