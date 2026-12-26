# Hoofbeat Post: animation notes

A calm game about carrying letters on horseback, with one busy race at midsummer. Two mounts, the cob and the small
fell pony, share one skeleton and one set of clips.

- `frames` counts the steps from the first key to the last. In a looping clip the last key is the same pose as the
  first, so a loop of 20 frames at 30 a second lasts 20 / 30 of a second at a play rate of 1.
- `stride_m` is how far the mount should travel in one loop for the hooves to stay planted. It was measured on the cob.
  A scaled mount covers a scaled stride.
- `play_rate` is one number for all mounts, or an object with one number for each mount.
- House rule: planted hooves may slide by 3% of the stride at most.
- A clip fires every event it lists, each time it passes that frame, first and last frames included. Each hoof event
  plays one hoof sound and one puff of dust. Each stands for hooves that land together.
- In the jump clip the horse crouches before `takeoff_frame`, is off the ground until `landing_frame`, and then absorbs
  the landing. The game code moves the horse. The clip only poses it. `start_frame` is where the clip begins.
- `max_live_particles` was measured on our slowest phone. It belongs to the performance budget.
