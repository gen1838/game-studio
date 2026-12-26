# Events

Every figure in `counts.csv` is a number of different players. Nobody is counted twice in a row, and only each player's first seven days are included.

| Event | Sent when |
|---|---|
| `given_opening` | The coin is flipped, on first launch |
| `step_done` | A step of the opening is finished. `detail` is the step number |
| `level_start` | A level is shown for the first time |
| `level_closed` | A level is over and the map moves on to the next one |
| `skip_used` | The Skip button is pressed. The level closes and the map moves on. The button came in with the new opening and is only there |
| `survey_done` | The star question is answered. It appears once, when level 3 is closed |

No player who skipped level 3 went back to it within the seven days.
