# Environmental storytelling

Open this when a place has to say something: who lived here, what happened, what to expect. Numbers in brackets point to `../references.md`.

## What it is

Smith and Worch describe staging a space with details that add up to a meaningful whole, which the player works out [28]. The player is active. If a sign explains it, that is text. If the player says "oh, they were barricading from the inside", that is environmental storytelling.

Carson brought the idea from theme parks: the space itself carries the story, and visitors arrive with expectations you can use. A player should be able to answer "where am I?" within 15 seconds, and then "what am I to this place?" [27]. Jenkins sorts the ways space can do it [29]:

- **Evocative:** borrows a world people already know. A lighthouse, a fairground.
- **Enacted:** the player's movement is the story. Climbing towards the storm.
- **Embedded:** clues left to be read. This is most set dressing.
- **Emergent:** the place gives means, and players make their own events.

Decide which one the scene uses. Most rooms should do one.

## Build from facts

Write the facts before placing props. Five lines are enough:

1. **Normal.** What was this place on a usual day?
2. **Event.** What changed it? One event per area.
3. **When.** How long ago? This sets the age of everything.
4. **Who.** One person or group, with one want.
5. **After.** Who has been here since? Often nobody.

Dress in that order too: what was always there, then the state of the world, then the story [83]. Then list evidence for each fact. Ask what the event would have touched, moved, broken, wetted or burned, and what it could not have. Keep the facts in the handoff. The writer, level designer and tester need them.

## Evidence hierarchy

Tell it three times at three sizes. Rule of thumb.

- **Far read.** The silhouette. Half a bridge. Seen by everyone.
- **Middle read.** The arrangement. Every chair faces the door. Seen by most.
- **Near read.** The object. A child's drawing of the bridge. Seen by some.

The far read must hold alone. The near read rewards; it never carries anything needed to finish the game.

## Clusters, not sprinkles

One prop is an object; three are a sentence. A chair is a chair. A chair, a rope and an empty birdcage make people talk. The Level Design Book's advice to dress in related clusters helps both reading and story [34].

For each cluster:

- Name the sentence it says, in under ten words.
- Use 3 to 5 props. Remove any that does not change the sentence.
- Set one prop off its expected place. That is the clue.
- Leave quiet space around it.

## Cause and effect must hold

Players act like detectives, and detectives catch errors. Typical ones:

- Flood marks at different heights on level ground.
- Blood with no path to where it came from.
- A door blocked from the side nobody could have left by.
- Fresh food, lit candles or crisp paper in a place abandoned for decades.
- Debris on top of things placed after the collapse.
- Every skeleton in a tidy pose.
- A fire that spared the paper next to it.

Run a timeline check: for each prop, was it there before, during or after the event? Then, is its condition right for that?

## Say it without words

- **Contrast with normal.** Show the normal version once, so the broken one means something.
- **Absence.** Clean rectangles where pictures hung. Empty hooks. Torn paper showing an older pattern [87].
- **A trail.** Marks of someone who came this way before you, found one after another [27].
- **Return.** Bring the player back to a place that has changed [27].
- **Direction.** Things fall away from a blast, lie along a current, and drop towards an exit when people run.
- **Repetition, then a break.** Nine shut doors and one open.
- **Scale.** What did they make big? What did they hide?

FromSoftware gave each area a tone the player should feel; Miyazaki wanted Blighttown to come across as cold and sad as well as disgusting [69]. Write one feeling per area beside the facts. It settles arguments about colour, prop choice and density.

## Tell the player the future

Story can teach as well. Place a harmless version of a hazard before the real one: old thorns behind a fence, then thorns on the route. A body beside a trap says "trap" without text. The view from the start can show the goal, so the journey has a shape. Rogers' lesson from Disneyland is to give people something tall to walk towards [31].

## Respect the game

- Detail costs attention. Put the richest scenes where the player is safe and still: rests, ends, behind the gate. Never on a landing spot. Keep decoration where you want people to go; one lit prop beats a full room [27].
- Do not put story into a generic prop. Arkane found that once dozens are placed it turns into noise. Give generic props mild dirt, and spend days on the few hero ones [87].
- Do not tell the same thing in every area [87].
- If a prop looks usable, it should be, or it should lose the look.
- Do not break the visual language for a joke. If red means danger, the family's red carpet is another colour.
- Reused props wear out. The same rock or tapestry, met again and again, breaks belief [32]. Two identical "one of a kind" paintings kill both.

## Sensitive material

Violence, faith, real disasters and real cultures need a reason and a check. Do not use symbols or scripts whose meaning you do not know. Flag them for the writer and the owner. Never put real people, brands or private details in a scene. For invented shops and signs, see `signs-and-districts.md`.

## In a small 2D game

There may be only one screen. Then:

- The background is the "before" and the play layer is the "after", or the other way round.
- Use one far read and one near read; skip the middle.
- Let the place change after the goal is reached. A lamp comes on. That is a whole story in one asset.
- Hide nothing important at small size. On a phone, a near read under about 24 pixels is lost. Rule of thumb.

## Test it

Show the still to someone who has not read the facts. Ask three questions: what is this place, what happened, how long ago? If two out of three people agree on the first two, it works. An agent cannot run this test alone. It can write down the answers it expects, and ask for a person.

## Checks

- Five facts written, and each has at least one piece of evidence in the scene.
- No prop contradicts the timeline.
- Each cluster has a sentence.
- The far read works in silhouette.
- Nothing needed for play is told only through story detail.
