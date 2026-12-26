# Movement that answers at once and still looks alive

Read this when animating a run, jump, dash, turn or landing for the player. Numbers in brackets are those in `references.md`.

## The rule under all of it

The body the rules use moves on the first tick. The drawing catches up on top. Weight is shown in the drawing and never charged to the player's control.

*Agents of Mayhem* gave every hero the same numbers: turned by frame 10 to 12, at jog speed by frame 11 to 13. The large hero got up to three frames of squash during the blend into a jump, with the same height and air time. Playtesters still called the small one faster [28].

## Move by move

**Jump.** No wind-up on the player's basic jump. Draw the squash while the body is already leaving the ground [28][29]. Tall stretch and flat squash last a few frames only, and the collider keeps its size [29]. Agents of Mayhem used a plateau instead of an even arc: fast up, long hang. Its first version dropped too hard, players misjudged distances, and the drop was eased [28]. If your drop changes, retest the widest gap.

**Landing.** Do not lock the player in a landing clip. Lay the landing over whatever comes next: add the dip to the run and let the run continue [28][31]. In sprites, shift or squash the drawn body for a few frames and leave the row playing. Reserve a full landing pose for very long falls.

**Turn.** Turn the body in one frame. In a platformer a sliding turn can carry the player off a ledge. Then play a short turn drawing with cross-fade off. Two versions, one for each leading foot, stop the feet popping [31].

**Dash.** One strong line of the body, held. Stretch on the first frame, trail as a separate object. This follows from the sources above and is not taken from one.

**Cancel.** Mark the point where the move has done its job. One team's grapple was finished at half its length, so run, jump and dash were allowed from there, and only at poses that blend well [31].

**Follow-on moves.** Animate from the clip that usually comes before. For a run attack, put one loop of run in front and start from its last pose, so speed carries through [31].

**Run.** Slide a ruler under the character at design speed and line up the planted foot in every contact frame. Then scale playback with real speed [32].

**Idle.** Break it on the first frame of a press and do not ease out of it [26]. A busy repeated idle tires the eye and steals attention from danger [27].

## Order of work

1. Boxes with the right size, timing and reach. Nothing else needs to be right yet [32].
2. Rough keys in the game. Stay here as long as the design may change, since moves get cut [18].
3. Finish the drawings, put them in, and correct again [26].
4. Give scarves, trails and squash to code, so the drawings stay few [27][31].

Measure arm and leg length between frames. Growing limbs are a common slip [27].

## Tests

- Position after each press is identical with the animation off and on
- The collider never changes with squash
- Jump, dash and turn pressed on every frame of a landing all start on the next tick
- At the widest gap and highest ledge, a new player judges the jump from the pose and arc. A person must watch this

The tests are this studio's own.
