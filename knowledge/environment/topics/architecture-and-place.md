# Architecture and place

Open this when designing buildings, towns, interiors or the logic of a whole area. Numbers in brackets point to `../references.md`.

## A place has reasons

Players accept invented worlds easily. They do not accept a kitchen with no way for food to get in. Before drawing, answer six questions in one line each:

1. Who built it, and for whom?
2. What came first: the river, the road, the wall, the mine?
3. What is it made from, and how far did that travel?
4. What is the weather, and what does it do to a wall?
5. What happens here on an ordinary day?
6. What changed since it was built?

FromSoftware's artists describe working this way in translation: rough map and layout first, one feeling per area, then real buildings as models where the architecture had to convince [69]. New Londo was based on Mont-Saint-Michel.

## Climate and material

Vitruvius put it plainly two thousand years ago: houses should differ with the climate [23]. The same chapter's claims about peoples are nonsense; keep the building advice.

- Cold: compact, few openings, steep or heavy roof, one warm centre.
- Hot and dry: thick walls, courtyard, small high openings, shaded street.
- Hot and wet: raised floor, deep eaves, walls that let air through.
- Windy coast: low, long side turned from the wind, small doors.

Materials set the size of openings. Stone and brick span short distances, so they need arches or thick lintels. Timber gives bays about as wide as a beam is long. Steel and concrete open the front. If a stone wall has a wide flat hole and no beam, players feel it even when they cannot say why.

## Form, space and order

Ching's contents page is a good drill [16]: form, form and space, organisation, circulation, proportion and scale, ordering principles. Use it as questions.

- **Organisation.** Central, linear, radial, clustered or on a grid? Choose one per building.
- **Circulation.** How does a person enter, move and leave? Does the route pass the interesting things?
- **Hierarchy.** What is the important room? It should differ by size, shape or position. One is enough, two is safer.
- **Proportion.** Repeat one or two ratios. Doors, bays and windows that share a ratio look related.
- **Human measure.** Put a door, step, rail or chair in every view. Without one, scale is a guess.

Set architectural sizes from the game's metrics, not from life. Real corridors feel tight with a third person camera. Fix player height, jump, door and stair sizes with the level designer, then build everything from them.

## Prospect and refuge

Appleton proposed that people like places where they can see without being seen, with some signs of danger [19]. Evidence is mixed: one review counted more studies supporting prospect than refuge, a tally we could not confirm [20]. The Level Design Book rejects the theory outright [34]. Do not claim that it predicts what players feel. Its vocabulary is still handy. Totten turns it into types of space [24]:

- **Narrow space** makes the player feel exposed or trapped.
- **Intimate space** is sized to their reach, so they feel in control.
- **Prospect space** is wide and open. Good for a view, tense when enemies can see too.

Alternate them. A low passage makes the hall behind it larger; Carson and Recktenwald both build on that squeeze and release [27] [89]. Give the player a refuge just before a view, so that they stop where the composition works.

## Finding the way

Lynch asked how people remember a city and found five parts [18]:

| Part | In a level | What to do |
|---|---|---|
| Paths | Streets, corridors | Give the main one a width, floor or light of its own |
| Edges | Walls, shores, drops | Make them read as final |
| Districts | Areas | One material family and one colour family each |
| Nodes | Squares, junctions | Open the space; put the choice in view |
| Landmarks | Towers, statues, trees | Visible from several paths; unique outline |

Test: after one look at a screenshot, could someone say which district it is? If not, two districts share too much. Reused buildings are best told apart by signs and shopfronts: see `signs-and-districts.md`.

## Buildings over time

Brand splits a building into layers that change at different speeds [21]: site, structure, skin, services, space plan, stuff. This is the quickest way to make a building feel used.

- Site and structure stay. Keep these simple and consistent.
- Skin is replaced now and then. New cladding on old walls, a blocked window, a painted-over sign.
- Services come later than structure. Pipes and wires run on the surface of old buildings, not neatly inside.
- Space plan changes often. A partition that cuts across a ceiling pattern tells a story by itself.
- Stuff changes daily. It says who is here now.

Older layers must be interrupted by newer ones, never the other way round. A crack in the plaster does not cross a new poster.

Alexander's patterns help with the lived-in side [17]. Rooms go from public at the entrance to private at the back. People gather where there is light from two sides. A seat needs something behind it. Use them to place furniture and to notice when a plan could not work.

## Ruins

A ruin is a building minus something specific. Decide the cause.

- **Neglect:** roof goes first, then floors, then the tops of walls. Walls stand longest at corners.
- **Fire:** timber gone, masonry stained above openings.
- **Quake or blast:** cracks from the corners of openings, debris at the foot in proportion to what is missing.
- **Robbing:** good stone gone from the lowest reachable courses; nothing on the ground.

The missing volume should be lying somewhere, or have a reason to be gone.

## In a flat side view

Architecture becomes silhouette and rhythm. Vary heights in uneven groups. Set the bay width from the tile grid. Give each district one roof shape. Show depth with one layer of windows lit and one unlit. Keep roofs and ledges in the background away from the style of real platforms.

## Checks

- The six questions have answers, and the scene agrees with each.
- Every opening could stand up.
- There is a human-sized object in each view.
- Each district has its own outline, material and colour.
- Newer layers cover older ones everywhere.
