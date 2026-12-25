# Machines and clockwork

Open this for engines, boilers, clocks, bells, cranes, pumps and anything that turns. Numbers in brackets point to `../references.md`. Points marked * are my conclusions.

## The chain

Every machine is one chain: **source, transfer, work, control, waste.** Write the five words and name a part for each before drawing.

| Link | Steam | Clockwork | By hand |
|---|---|---|---|
| Source | Fire and boiler | Weight or wound spring | Crank, treadle, rope |
| Transfer | Pipe, piston, crank | Train of gears | Gear, belt, chain |
| Work | Wheel, pump, hammer | Hands, bell hammer | Hook, millstone |
| Control | Valve, governor | Escapement, pendulum | Ratchet, brake |
| Waste | Chimney, exhaust, drain | None | None |

A machine with a missing link looks like a costume. Easy to forget: water going in, ash coming out, and somewhere to stand.

## Boiler

- A round riveted shell. The furnace sits inside it, surrounded by water, and rods called stays hold flat walls apart [66].
- Four fittings make it a boiler [66]:
  1. **Safety valve,** on top. A lever with a sliding weight on a fixed engine; a spring on one that moves.
  2. **Water gauge:** an upright glass tube between two cocks, behind a thick glass guard, where the stoker can see it.
  3. **Steam gauge:** a round dial. Inside, a bent flat tube straightens as pressure rises and turns the needle.
  4. **Feed:** a pump or injector that forces water in.
- Add a fire door, an ash opening, a chimney and a drain.
- Factory boilers reached about 9 m long and 2 m across [66]. Size a house machine by the fire one person can feed*.

## Engine

- Steam pushes a piston. Its rod passes through a packed gland, then a connecting rod turns a crank. A flywheel carries the crank past the two dead points [66].
- A disc set off centre on the shaft, the eccentric, moves the slide valve that lets steam in and out [66].
- A governor has two balls on arms. As speed rises they fly out and close the throttle [66]. Spread arms are the clearest sign of "running fast".
- Crank and piston lengths must agree: piston travel = 2 x crank radius. The connecting rod is about 4 to 6 times the crank radius (rule of thumb).

## Gears

Use sums, not taste.

- Speed ratio = teeth on the driver / teeth on the driven. Neighbours turn opposite ways.
- Two gears mesh only if their teeth are the same size. Pitch diameter = module x teeth; distance between centres = module x (teeth A + teeth B) / 2. (Standard formulas. *Module* is tooth size in the length unit you work in.)
- Example (computed): module 0.01 m, 12 and 36 teeth. Diameters 0.12 and 0.36 m, centres 0.24 m apart, the large one turns at a third of the speed.
- Turn one gear half a tooth when teeth clash, and leave a small gap; gears set tight grind or break [64].
- Early hand-cut gears had round numbers of teeth such as 16, 24 and 40, triangular teeth, and a square hole on a squared shaft [67]. That makes good, cheap geometry for an old village machine.
- One artist set each gear's spin from its tooth count, with a bone on every axis [12]. Give the animator that table.
- Real teeth pay only when they cross the outline or move close to the camera; others can be textured discs (rule of thumb).

## Clocks

- A weight on a line or a wound spring drives a train of wheels. The escapement lets the train go one tooth at a time, and the pendulum sets the beat; it does not drive [66].
- So the escape wheel **jerks**. Smooth motion looks wrong there.
- The hour hand runs at one twelfth of the minute hand, for example 1/3 x 1/4 [66].
- A weight clock needs a drop beneath it and a winding square or crank. A ratchet with a click stops it running back [66].
- A nut under the pendulum bob adjusts the time [66]. The pendulum's length sets its beat: about 1 m for one second each way, 0.25 m for half a second (standard formula, computed).
- Great early clocks were astronomical shows with many dials; the time was almost a side effect [67]. A public clock may be rich.

## Bells

From Beckett [65]:

- Metal about 13 parts copper to 4 of tin: pale, hard and brittle.
- The thickest part, the sound bow where the clapper strikes, is about 1/13 of the mouth width. The waist is about a third as thick as that. Height is up to about three quarters of the width.
- So a bell 0.91 m wide is about 70 mm thick at the lip, at most 0.69 m tall (computed) and about 450 kg.
- Sizes for eight notes, as fractions of the largest: 1, 8/9, 4/5, 3/4, 2/3, 3/5, 8/15, 1/2.
- Letters and rings are raised. Older bells hang by cast loops from a wooden stock with iron pins turning in brass bearings; a wheel carries the rope.
- The clapper hits the sound bow and has a small tail below its ball. The oak frame has diagonal braces and room for the swing.
- Bells crack when struck for years in one place or when the clapper is tied to a rope. A cracked bell is recast, not patched. An old one may have been turned: two worn spots.

## Locks

A key's steps lift tumblers to the right heights [66]. Make the key match the lock: the same number of steps, the same metal, a bow the size of a thumb. Show the lock where players can see it before they find the key [53].

## Making it move cheaply

- Separate only parts that move differently. Name each, and put its origin on its axis (`performance-and-handoff.md`).
- One large slow motion and one small fast one are enough (rule of thumb). A slight idle shake can show that a machine is usable [16].
- Machines keep still when off. Agree one sign for running, such as needle up, governor open, a lamp or steam, and use it everywhere.
- Mark steam, spark and sound points with empty nodes.

## Checks

- The five links are named, with a part for each.
- Every gear pair passes the two formulas; the ratio table is written.
- Nothing collides through one full turn, tested at every tenth of a turn.
- Boiler has its four fittings, a way in for water and a way out for ash.
- Hands, escapement and pendulum agree with one another.
- Off, running and broken can be told apart in a still picture.
