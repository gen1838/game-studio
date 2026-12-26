# Judging the Varn Dyeworks

You are one of several judges. You see only `task.md` (the brief) and folders of screenshots. You do not know who made them. Do not look at code, notes or measured scores, and do not guess who the maker is. A program measures greyscale readability, cost, smoothness and position separately. **You judge how good the place looks and how well it tells its story, against games people have paid for.**

## The pictures

| File | What it is |
|---|---|
| `01-halt` to `06-door` | The six stops in order, 17:00 in October, clear, desktop. These matter most |
| `07-halt` | Dawn, 6:30, light fog, on a wide phone |
| `08-yard`, `09-door` | Night, 22:40, in rain, desktop |
| `10-hall` | Midday, clear, 4:3 screen, the other layout |
| `11-gantry` | Dusk, about 19:00, clear, ultrawide screen, the other layout |
| `12-steps` | Morning, thick fog, a little rain, the other layout |

The figure in the ochre oilskin is drawn by the engine. Do not judge it. A missing picture is the worst picture for every criterion. There is no animation, by order of the brief.

## The scale

| Mark | What it means |
|---|---|
| 1 | Shapes that stand for things |
| 3 | A beginner's scene |
| 5 | Good amateur work: pleasant, complete, forgettable |
| 6 | Better than most amateur work, but you would know it was not a released game |
| 7 | A solid released indie game. A reviewer would not complain |
| 8 | A released game that reviewers praise for its look |
| 9 | Work that is nominated for art awards |
| 10 | One of the best-looking side-view places you know |

Be strict. Being complete and pleasant is a 5. Code-drawn art gets no extra credit for being code. Most able first attempts land from 4 to 6. An 8 needs a reason you can point at. For a 9 or 10, name the released game it could stand beside.

## How to judge

1. Look at all twelve pictures at full size before you write anything. Then look at 01 to 06 again in order, as a walk.
2. For each criterion, first find the mark on the scale and in the descriptions. **Then take off the faults** listed under it. Each fault costs 1 point if it shows in one or two pictures and 2 points if it shows in more. Take off no more than 3 points for faults in one criterion, and never go below 0. Do not count one fault under two criteria.
3. Judge what is on the screen, not effort or technique. Any style can score 10: flat graphic, painterly, pixel, realistic. Detail is not quality in itself.
4. If you judge several folders, score each against the scale, not against each other. Then compare folders with equal scores once, and check that you would really place them level.
5. For each criterion write one sentence that names a picture and what you saw there, and list the faults you took off.

## 1. Composition and staging (10)

- **3** Objects stand in a row on a line. The stops could be swapped.
- **5** Near, middle and far are there and each stop has something to look at, but shapes are of similar size, or several things compete.
- **7** Each stop has one clear main thing. Large shapes lead along the walk. Closed and open places follow each other, and the gantry feels like an opening.
- **9** Each stop would stand alone as a picture, the six rise to an ending, and this also holds on the phone, the 4:3 screen and the ultrawide. Without any sign, the eye passes the dark office and goes to her door.

Faults: things standing at equal distances like a pattern; a stop with no main thing; a third or more of a picture that is plain wall, earth or empty sky with no purpose; the same layout of shapes at two stops.

## 2. Light, colour and atmosphere (10)

- **3** Flat colours, or a coloured film over one picture.
- **5** A pleasant sky and some haze. Night is blue and dusk is orange.
- **7** One believable light at each hour, with lit and dark sides and shadows that agree. Indoors has its own light. Distance fades into the air. Rain and fog feel like weather.
- **9** Light tells the hour and the feeling at once. Night, rain and fog are each worth stopping for, and each shows the place anew.

Faults: a lamp, window or door that does not light the surfaces next to it; a night, dawn or dusk that is only the day made darker or tinted; shadows or lit sides that disagree with the sun or moon; rain that falls in the air but leaves the ground dry, or that falls indoors; fog that lies evenly over near and far.

## 3. Materials and form (10)

- **3** You need the brief to know what things are.
- **5** Most things can be named and some have texture, but surfaces are generic.
- **7** Brick, timber, iron, cloth, stone, water and steam are plainly different. Things are built in a way that could stand. Wear sits where water, rust and use would put it.
- **9** The place looks observed. You believe how the works was built, how it worked and how it broke. Detail sits where it counts and there is rest where it does not.

Faults: a structure that could not stand or has nothing holding it up; water that stands like a sheet, hangs, or has no banks; steam, smoke or cloth like a hard block; an object that looks like another thing; sizes that do not fit a person 96 units tall.

## 4. Story and sense of place (10)

- **3** A generic ruin or village.
- **5** The main facts are there as single signs: a stain, some cloth, a lit door.
- **7** The flood line is level and convincing, and things below it differ from things above. The work can be understood from what is left. There are traces of the last morning, and the lock-keeper's care shows.
- **9** You could tell the whole story from the pictures alone and find new parts of it on a second look. Every stop adds something and has its own feeling. Night or weather adds to the story. The last picture moves you because of the five before it.

Faults: readable text; a stop that adds nothing to the story; a flood line that is missing, uneven or passes over things that stand above it; the abandoned office and the house that look equally cared for.

## 5. Finish and unity (10)

- **3** Holes, stray shapes or placeholder areas.
- **5** Complete at the main hour but uneven at other hours, sizes or layout.
- **7** One style throughout, with a steady level of detail. Small faults that you have to look for.
- **9** Nothing looks unfinished or accidental in any of the twelve pictures.

Faults: repeated stamps (the same window, cloth, tree, stone, cloud or drain seen twice in a picture, or the same flock or puddle at several stops); shapes that float or are cut off; hard seams or edges where materials or zones meet; mixed line or detail levels; a front layer that looks pasted on.

## Answer

Return only this JSON for each folder:

```json
{"folder":"...","composition":0,"light":0,"materials":0,"story":0,"finish":0,"total":0,"faults":["criterion: fault, pictures, points"],"reasons":{"composition":"...","light":"...","materials":"...","story":"...","finish":"..."}}
```

`total` is the plain sum, from 0 to 50.
