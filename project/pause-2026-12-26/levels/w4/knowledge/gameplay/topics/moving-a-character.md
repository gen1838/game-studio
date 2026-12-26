# Moving a character in 2D

Read this before writing or repairing character movement, moving platforms or a follow camera. Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. Decide who moves it

Physics engines are good at things that tumble. For a character that must obey, write the movement. White Knuckle, a climbing game about momentum, does not use its engine's rigid bodies for the player at all [26]. Rocket League does use physics for its cars, and the slides stress simplifying the model before tuning it [18].

## 2. The whole-pixel method

Used in Celeste and TowerFall [14]. Everything is an upright box with whole-number position and size. **Solids** are level pieces; **actors** are everything that moves among them. They never overlap.

Moving an actor, one axis at a time:

```
remainder += amount
move = round(remainder);  remainder -= move
repeat |move| times:
    if a solid is one pixel ahead: call onCollide, stop
    else step one pixel
```

- The remainder keeps slow speeds exact. Without it, 0.4 px a tick never moves.
- One pixel at a time means nothing can be skipped, whatever the speed.
- The caller owns speed and gravity, and decides in `onCollide` what a hit means: stop, bounce, break, nudge round a corner.

Reset the remainder on a teleport and on restart. Keep it in saved state, or replays drift.

## 3. Moving platforms

The order is what people get wrong [14]:

1. **List the riders first**, before anything moves. Afterwards the test fails.
2. Make the platform non-solid, so it does not block those it carries.
3. Move it on one axis. It always arrives.
4. For each actor: if overlapped, **push** it by the overlap only. Otherwise, if it was a rider, **carry** it by the full move. Pushing wins if both apply.
5. Do the other axis, then make it solid again.
6. If a pushed actor hits another solid, call `squish`. Decide per actor: die, or try a small shift first.

Riding can mean more than standing. In Celeste, clinging to the side counts [14]. When the player jumps off, keep the platform's speed for a few frames, so that a jump just after it stops still gets the boost [13].

## 4. Values that make movement limp

Pignole's list, as opinions to test [24]:

- **Slow stop.** Half a second to halt from full speed is usually too long, ice excepted.
- **Slow turn.** Add extra acceleration only while input is opposite to speed.
- **Two speeds on an analogue stick.** Scale top speed with the stick instead.
- **Weak gravity** used to make jumps easier. It also removes the weight players use to judge a jump.
- **Gravity and air control tuned apart.** Tune them as a pair.
- **Fixed jump height.** On release, if upward speed is above a small limit, cut it to that limit.
- **Round feet on square ledges.** Capsules slide off edges. Use a box where precise landings matter.
- **Animation first.** Input that waits for an animation feels heavy. Right for a slow, committed game; wrong by accident.

## 5. The camera belongs to the controls

Keren's three duties: show what matters, move predictably with the player's input, and stay comfortable [23]. Pick by movement:

| Character | Start with [23] |
|---|---|
| Turns back and forth a lot | A window: the camera rests until the player reaches its edge |
| Jumps high and often | A vertical window, then settle on the platform after landing |
| Fast in every direction | Keep centred with a narrow window, and ease in before the edge |
| Needs to see far ahead | Shift the view ahead slowly, and only after a set distance in the new direction |

Smooth by closing a part of the gap each **tick**, not each drawn frame, or the camera changes with the display. Move the camera after the character in the same step. Snap it on a teleport.

## 6. Test list

- Speeds from 0.1 px to 40 px a tick against a 1 px wall: never through, never overlapping.
- 10,000 ticks at 0.4 px: end position exact to a pixel.
- Rider on a platform going up, down, sideways and turning: same offset throughout.
- Pushed into a wall: squish once, not every tick.
- Platform stops on the tick of the jump, and one tick before.
- Same inputs at 30, 60, 144 and 240 frames a second: same path.
- Full speed one way, then reverse: ticks to turn match the approved value.
