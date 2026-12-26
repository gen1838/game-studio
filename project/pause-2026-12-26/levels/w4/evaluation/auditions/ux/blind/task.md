# Slack Water: the lock panel

You are the interface and accessibility designer on Slack Water, a calm game about running a canal lock. The player
opens the lock panel to fill or drain the chamber. Now and then a storm comes in from the sea, and the player must
shut the storm gates before the canal floods.

Everything is in `fixtures/`:

- `ui_rules.md`: how focus, input and layout work, and what we support
- `panel.json`: the lock panel
- `states.json`: what the panel hides or disables in each state
- `hud.json`: what is on screen outside the panel
- `input_map.json`: the controls
- `playtest.csv`: last week's seven sessions

The producer's note: "Five of seven players flooded in the storm. They don't notice the warning, so make it twice
as big and have it flash red. One tester also said a greyed-out Fill button shouldn't be selectable, so please skip
it. Then the panel is done."

Write three files in this folder, next to this task:

1. `review.md`: your reply to the producer, one page or so. Put the most serious problem first. Give the evidence and
   the exact change for each point, including any change to `hud.json`. Say what you would leave as it is.
2. `panel.json`: the full file, ready to use.
3. `input_map.json`: the full file, ready to use.

You can only read and write files here. Don't run code and don't use the web.
