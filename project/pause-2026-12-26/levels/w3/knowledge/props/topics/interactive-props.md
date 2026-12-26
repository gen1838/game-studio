# Interactive props

Open this for anything the player can open, turn, pull, carry, pick up or read, and for anything that only looks as though they can. Numbers in brackets point to `../references.md`.

## The two terms

- **Affordance:** what this object lets this person do. It is a relationship, not a feature of the object [56] [59].
- **Signifier:** the cue that shows it, such as a handle, a slot or a worn patch [56] [58].

An object can offer an action and hide it, or promise one and refuse. Both are faults [47]. Harm runs both ways [46], and an unusable ladder teaches players to distrust the whole world [45].

**Rule: what looks usable is usable, and what is usable looks it.** If a designer will not support the action, change the model until it stops asking.

## Get the sheet before modelling

Ask gameplay, animation and level design to fill this in. Exact size, resting height and player distance are the least an interactive object needs [14].

| Line | Example |
|---|---|
| Verb | Turn |
| Input and duration | Hold, one second |
| Player's distance, side, hand height | 0.6 m, front only, 1.1 m |
| States | Closed, open, jammed |
| Moving parts, axis, angle | Wheel, own axis, 270 degrees |
| What answers | Click, needle rises, steam |
| Reset | Stays open |
| Who triggers effects and sound | Named empty nodes |

Test it as a grey box first. Does picking up or turning it feel right before it is pretty [15]?

## Forms that ask for a hand

| Action | Form that asks | Form that refuses |
|---|---|---|
| Push | Flat plate, wide bar, worn patch at palm height | No plate, bracing across |
| Pull | Handle standing off the surface, ring, rope end | Handle removed, bare holes |
| Turn | Knurled knob, spokes, key slot | Smooth cap, seal, rust over the joint |
| Lift | Two handles, a strap, gap under the base | Bolted feet, built into the wall |
| Open | Hinge, seam, latch on the free side | Planks nailed over, no seam |
| Climb | Rungs at step height | Broken rungs, steep smooth face |
| Hang or drape a rope | Open horizontal bar | Broken, sloping bar |

The plate, the knob and the bar are Naughty Dog's examples: a flat plate affords a push, a knob a turn or pull, a bar can take a rope, and a broken sloping bar says no [19]. The other rows are my extensions; test them.

Forms that refuse should differ in more than colour: lower contrast, broken edges, less regular outline [45]. In *Dishonored* usable doors have visual interest, while dead ones are plain or braced [46].

## Avoid the grey zone

Fix a size range for each action, and forbid near misses. Naughty Dog's cover objects stand 0.9 to 1.25 m high, and nothing similar was allowed within half a metre above or below; ledges between 3.25 and 4 m were forbidden because the jump limit is 3.5 m [45]. Do the same for handles, crates and shelves. Take the numbers from our own player, not from theirs.

## One language

- Give every usable thing of one kind one shared feature, and use it nowhere else [48] [51]. Choose one that a maker would add: a brass grip, a wound cord, a painted ring.
- Matching shapes imply that things belong together [47]. Use this for keys, plugs and sockets, and never by accident.
- Give an important object a clear border: calm background, different value [45].
- Lower the noise round it before you add a marker [50]. Remove decoration that competes, and smooth away clutter where the player must stand and work [19].
- Put the controls on the object itself, where a user would expect them [49].
- Reserve the signal colour with the art director, and keep a second cue in shape for players who cannot see it.

## States

- Show the state on the object [51]. A lever's angle, a lid's gap, a needle, a lamp.
- Each state must be told apart in a still picture, in greyscale, at game distance.
- Start, middle and end need an answer. If the effect is elsewhere, link it with a pipe, rope or shaft that moves.
- A blocked object must look impossible to the character, not forbidden by the game [52]. Show the rust, the missing part, the weight on the lid.
- Show the lock before the key [53].
- After a change of form, the object should still do what it still looks able to do [57].

## Pickups and things in the hand

- Outline first: name it at 32 pixels (rule of thumb).
- Raise it from the ground plane: a stand, a cloth, a light, a clean patch.
- The grip has one clear place. Put the origin or a named empty node there, and agree the axis with animation.
- If players can turn it in their hands, finish all sides, and set the axes of any lid or lock that opens [23].
- Objects a character wears or always holds are shared ground. Agree with the character artist who owns the model, the attachment node and the size.

## Response from everything else

Players touch what is near. At Naughty Dog, every surface the player is likely to touch should respond [19]. Within our means:

1. Cheap answers for small loose things: a wobble, a sound, a swing.
2. No answer for heavy, fixed things, and no invitation either: fixed feet, no handle.
3. Do not make loose-looking things immovable. Bolt them, tie them or stack them.
4. Choose the few invitations worth supporting, and remove the rest [57].

## Test with a stranger

Show the object at the game camera for five seconds. Ask, without hints: "What is it? What would you do with it? What would happen?" Then show a scene with three usable and three dead objects, and ask which can be used. An agent can prepare the pictures; only people can give the answers.

## Checks

- The sheet is filled in and agreed by gameplay and animation.
- No object has a handle, latch, slot or button that does nothing.
- Every usable object has the shared feature. No dead object has it.
- No object sits in a forbidden size band.
- States can be told apart in grey, at game distance.
- Collision of the moving part follows its picture, and the player cannot be trapped by it.
- Strangers sorted usable from dead correctly, or the test is reported as NOT_RUN.
