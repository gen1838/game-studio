# Playtest evidence

Read this before writing a test plan, and again before deciding from its results. How to run the session is in the levels topic `passes-and-playtests`.

## Match the tester to the question

| Question | Who can answer | Why |
|---|---|---|
| Do they understand it? | People who have never seen it, once each | Subset Games mainly used fresh players to see what was not understood [29] |
| Does the idea work at all? | Other developers, now and then | They can look past a rough build [29] |
| Is it balanced? | A few people with very many hours, plus arithmetic | Subset thought that newcomers cannot give useful balance advice, because it takes hundreds of hours [29] |
| Is it broken? | QA | Valve keeps playtests apart from bug hunting, balancing and focus groups [20] |

A common waste is to ask first-time players whether something is too strong.

## Order of asking

Valve's order: written survey first, then one to one questions, and the group last [20]. In a group people anchor on the first opinion, bend to pressure and talk about whatever is most vivid. Written answers first save each person's own view.

Reliability, best first (our ranking, built on Valve's rule that behaviour outranks words):

1. What they did, from a recording or log.
2. What they said aloud while doing it.
3. What they answer about a specific moment: "What did you think that light meant?"
4. Why they think they did it. People often do not know [20].
5. What they think you should change. Treat it as a clue to where it hurt.

**Averages hide extremes** [20]. Five people who finish in 40 seconds and five who give up average to nothing useful. List every tester.

## Surveys: a real disagreement

- Valve uses them, with 1 to 7 ratings and forced rankings, to compare options [20].
- Adriaan de Jongh says never: people start designing, or give stars that explain nothing [30].

*Choose:* with fewer than about 20 testers, no scores (studio rule of thumb). A mean of six ratings only looks like evidence. Ask one or two open questions about moments. Use forced ranking ("put these four in order") only when you must choose between finished options.

## From numbers to a decision

Slay the Spire's team grew from 3 graphs to over 90 [18]. What made them useful was not the quantity:

- Start from a question, then filter to answer it.
- Log **what was turned down**, not only what was picked. A pick rate means little without the offers.
- Log damage or time lost per enemy. It points straight at the fight that hurts.
- Numbers show where. People show why. One well argued message is worth more than many that only say "nerf this".
- Make big changes early, so you learn sooner how they work out.

For our size: record start, death place and cause, each use of the main ability, and finish. That answers most questions about one level, with no account or personal data.

**Selection trap** (our reasoning). A thing that is found late appears mostly in runs that already went well, so it looks strong. Compare it only with other runs that reached the same point.

## Write this before the session

1. The question, in one sentence.
2. The build ID.
3. Your prediction, with a number: "at least 4 of 5 wait for the light before the second dash".
4. The result that would change the design, and what you would change first.
5. What you will **not** conclude from this many people.

Afterwards, report counts ("3 of 5"), never percentages, and keep what happened apart from what you think it means.

Numbers in brackets refer to `../references.md`.
