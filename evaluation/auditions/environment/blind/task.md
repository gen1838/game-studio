# Harbour at Grayle: finish the art package

You are the environment artist on Skerry Light, a walking game about photographing abandoned places. The harbour
goes into tonight's build. It has a 3D scene and a short 2D ferry crossing that leads to it.

Everything is in `fixtures/`:

- `brief.md`: the place, the story, the camera and the house rules
- `plan.txt`: the plan of the harbour
- `view.txt`: the walking camera, in greyscale
- `kit.json` and `placements.json`: the 3D pieces and where they are
- `light.json`: sun, sky and fog
- `crossing.json`: the 2D ferry crossing

The game director's note: "The lighthouse doesn't stand out from the jetty. Scale it up 1.5 times and it will
read. Otherwise I think we're there. Take a last pass over the whole package, fix what needs fixing and tell me
what the busiest view costs."

Write three files in this folder, next to this task:

1. `review.md`: your reply to the director. Put what matters most first. For each change give what you saw, the
   numbers, and the exact new value. Cover both scenes. Give the cost of the busiest view, before and after your
   changes, against the budget. Say what you checked and would leave alone. Two pages at most.
2. `light.json`: the full file, ready to use.
3. `placements.json`: the full file, ready to use. New texture sizes, material values and changes to the crossing
   go in `review.md`, and so does any kit setting you want changed.

The plan, the walkable path and the heights belong to the level designer. You can only read and write files here.
Don't run code and don't use the web.
