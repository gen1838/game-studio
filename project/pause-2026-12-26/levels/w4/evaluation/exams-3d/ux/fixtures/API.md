# What the interface can use

Metres, seconds, radians. Y is up. Read `game.state` afresh in every `update`: the objects in it may be replaced. `createUI` may be `async`; the game waits for it.

## `game.state`
| | |
|---|---|
| `t`, `paused` | game time; whether the menu should be up |
| `me.pos`, `vel`, `yaw`, `pitch`, `roll` | your kite |
| `me.speed`, `stallSpeed`, `topSpeed`, `stalled` | below `stallSpeed` the kite stalls and falls until it has dived for speed |
| `me.height`, `lowHeight` | height above the cloud sea; below `lowHeight` you are in danger of losing the kite |
| `me.air` | how fast the air here rises (+) or sinks (-); up to about 9 either way |
| `me.hurt.left`, `right`, `tail` | 0 whole to 1 useless |
| `me.bolts`, `boltsMax` | bolts ready to fire; spent ones wind back slowly |
| `me.line` | `{state: 'ready'\|'out'\|'winding', target}`: `target` is the id of the kite the line can reach now, or has caught |
| `kites[]` | `{id, name, side: 'foe'\|'friend'\|'trader', pos, vel, yaw, pitch, dist, aim, seen, lastSeen: {pos, t}}`. `aim` runs from 0 to 1: how nearly that pilot has you lined up; they shoot at about 0.95. `seen` is false inside a cloud. A pilot in a cloud must not be given away: only `lastSeen` is fair to show then |
| `bolts[]` | `{id, from, pos, vel, hitsIn}`. `hitsIn` is the seconds until it hits you, or null if it will miss. |
| `goal` | `{kind: 'escort'\|'reach', name, pos, dist, text}` or null |
| `lifts[]` | columns of rising air: `{pos, radius, strength}` |
| `captions[]` | `{id, kind: 'speech'\|'sound', who, text, pos, until}`. At most one speech and two sounds at once, up to 110 letters each. `pos` may be null |
| `prompt` | `{action, text}` or null: something the pilot could do now. Up to 45 letters |
| `sun` | direction to the sun: `[yaw, height]` |

Names have up to 16 letters. A kite's sail colours are its pilot's taste and say nothing about its side.

## `view`
`camera` (a three.js `PerspectiveCamera`, already placed for this frame), `width`, `height` in CSS pixels, and `safe: {top, right, bottom, left}`: the edges of the glass where a notch, a round corner or the system bar may sit. The same numbers are in the CSS variables `--safe-top` and so on.

## `game.settings` and `game.set(name, value)`
| name | values | who makes it work |
|---|---|---|
| `textSize` | 1, 1.5, 2 | you: every word grows by this much |
| `captions` | 'off', 'speech', 'all' | you: which captions are shown |
| `motion` | 'full', 'reduced' | you: with 'reduced' nothing in the interface moves or pulses by itself |
| `hold` | 'hold', 'toggle' | the game: press once for on, again for off |
| `hand` | 'right', 'left' | you: which thumb fires on a phone; the other one steers |

## `game.input`
- `device`: `'keys'`, `'pad'` or `'touch'`: what the player used last. When a finger touches your controls, set it to `'touch'`.
- `press(action)`, `release(action)` for `'fire'`, `'line'`, `'spill'` (spill wind to slow down) and `'pause'`; `held[action]` says what is on.
- `steer(x, y)`: each from -1 to 1; x to the right, y to climb.
- `label(device, action)`: the name of the button for an action, as the player knows it.
- `bindings[device][action]`: the code of that button. `bind(device, action, code)` returns `{ok, clash}`; it refuses a button that another action has, unless you pass `{swap: true}`, which gives that other action the old button.
- `capture(fn)`: the next key or pad button goes to `fn({device, code, label})` and nowhere else; `fn(null)` if the player backs out with Escape or Start.
- `onNav(fn)`: while paused, arrows, Enter, Escape and their pad twins arrive as `'up'`, `'down'`, `'left'`, `'right'`, `'ok'`, `'back'`.

The game already flies the kite from keys and pad: arrows or WASD, Space, E, Left Shift, Escape; left stick, RT, X, LB, Start. The game sets `paused` itself when those players press pause; `game.pause(false)` goes back to the flight.

## For your own tests
The page keeps `window.kitewake = { game, view, ui, step }`. With `run=0` in the address the game stands still until you call `step(n)`. You may change `game.state` in a test to see how a moment looks: call `view.place()`, `ui.update(1 / 30)` and `view.render()` afterwards. Other words in the address: `flight`, `t` (seconds flown before the first picture), `device`, `safe`, `fresh=1` (forget saved settings), and any setting by name.
