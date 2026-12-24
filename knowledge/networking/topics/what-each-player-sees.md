# What each player sees

Read this when players say an online game is unfair ("I was behind the wall") or laggy although the ping is fine. Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. Two screens, two times

You see yourself now and others in the past. So the player who moves sees the one who waits first. No setting removes this; you decide who pays, for each action, and check it on screen.

## 2. The lesson from Call of Duty

Players called Black Ops III laggy. The camera showed enemies appearing 60 ms later than in the best earlier game. The network code turned out to be *faster* than before. With animation switched off, the delay was gone [27].

The cause was a pose. Strafing left, the head trailed behind the synchronised position, so an enemy's head came round the corner late. Fixing the animations gained about 100 ms, more than any work on packets could.

What to take from it:

- Measure **what is visible**, such as the head or the front edge, not the stored position.
- Test each direction and each stance separately. An average hid the fault.
- Drawing the leading part slightly ahead of the position hides some delay. They found about 35 ms before it looked wrong [27].
- In a 2D game look for the same thing in sprite origins, turn animations, easing, and shadows or name tags that give a player away early.

## 3. Measure it

1. Two identical screens side by side, one client on each. Different screens measure the screens.
2. Show tick, client time and server time in large figures, changing between black and white.
3. Film both with one camera, at 200 frames a second or more if possible. Two recordings lined up by clock would test your clock with itself.
4. Count frames from the action on one screen to its effect on the other, at mid-height.
5. Repeat about 50 times. Report average, lowest, highest and spread, with build, network settings and devices [27].

Measure at least: movement starts, attack starts, hit shown to attacker, hit shown to victim, coming round a corner, stopping behind cover.

Then build an automatic test, confirm it once with the camera, and run it on every build. Differences between builds are reliable; absolute numbers less so. An agent can write the overlay and the automatic test. The filming needs a person: mark it NOT_RUN.

## 4. Rewinding must include the pose

The server kept only position and direction for its hit check. A player who changed stance while being shot at was judged in the new stance at the old place, and shots missed. In the test, a stance change on the tick of the shot made **every** shot miss once there was a little delay. Storing the animation state was costly and worth it [27].

Store everything that changes the hit shape: size, stance, shield, invulnerability. Test it by firing automatically on the tick of each change.

## 5. Time to react

- The attacker sees a kill take one server tick and one round trip longer than it does [27]. If enemies seem to survive too long, check this before changing damage.
- Late damage feedback robs the victim of time to answer. Late hit marks make hits feel wrong. Send both early, ahead of the full snapshot, but only after the server has decided.
- Look at the share of odd cases, not the average. Put results in groups and count the strange ones [27].

## 6. Before you release a change

Black Ops III used three kinds of proof for its new hit check: an automatic test, a camera test, and players comparing both versions without knowing which was which [27]. For a small game: automatic test, one filmed session, and three pairs of friends with the order hidden.
