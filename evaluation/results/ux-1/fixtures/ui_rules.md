# How the interface works

Slack Water runs at 1280 x 800 on handhelds and desktop. Players use a gamepad, a keyboard or touch, and every
action is available on all three. Text size can be set to 100%, 125% or 150%.

## Focus (gamepad and keyboard)
- A direction moves focus to the control named in `focus`. A name can also be a list, and the first visible control
  in it is used. If nothing in it is visible, the press does nothing.
- A hidden control is not drawn and cannot take focus. A disabled control is drawn grey, takes focus and does nothing.
- While a disabled control has focus, the hint line says why it is off.
- If the focused control becomes hidden, focus goes to `fallback_focus`. If that is hidden too, nothing has focus
  until the panel is opened again.

## Input
- `on` is `press`, `release` or `hold`. A hold counts when the button has been down for `hold_s` and the context has
  stayed open the whole time.
- The release that ends a completed hold does nothing more.

## Layout
- Rects are x, y, width, height. A higher `z` is drawn on top. Panels are opaque.
- `hit` is the area that answers to touch. It is at least 64 x 64.
- Text stays on one line. Buttons and messages keep 16 px clear on the left and right.
- A line of text is about 0.55 x font size x number of characters wide, spaces included.
- Hiding a control is decided by the simulation. `states.json` belongs to the gameplay engineer.
