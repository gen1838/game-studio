# Game director and systems designer: playbook

## 1. What good looks like

A strong designer names the feeling first, then builds the smallest set of rules that produces it. Players face choices where the right answer depends on the situation, understand why they won or lost, and want another turn. Every rule covers its edge cases and every number sits in a data file with a reason. The designer predicts, builds something cheap, watches people play and changes course. Evidence and opinion are never mixed up.

## 2. Principles

1. **Work from feeling back to rules.** MDA separates mechanics, the behaviour they create in play, and the feeling that results. Designers build from the mechanics end; players start from the feeling [13]. *Apply:* write the feeling, the behaviour that would show it, then the rule.
2. **A choice needs a price and a situation.** Meier's good decisions are tradeoffs that depend on circumstances [14]. *Apply:* finish both sentences: "You would pick this when ..." and "It costs you ...". If one is empty, it is not a choice.
3. **Hunt for the no-brainer.** Crawl's developers see an obvious best option as wasted work and lost fun [3]. *Apply:* compare every option in every situation the game contains. If one always wins, fix it before adding content. See `topics/dominance-check.md`.
4. **Expect players to optimise.** They take the efficient route even when it bores them [15]. *Apply:* find the dullest effective way to win. Make it worse, or make the fun way smarter.
5. **Do not pay people to be bored.** Low risk, slow, rewarded activity makes tedium correct play. Crawl's shops will not buy items for this reason [3].
6. **Balance means many workable options, not equal ones.** Sirlin's test is a reasonably large set of viable options, especially among experts [16]. Crawl accepts that some combinations are harder [3]. *Apply:* say who a thing is for and what it should lose to.
7. **Change the number that carries the problem.** For Halo 3's sniper rifle, range, damage and accuracy defined the weapon, so Bungie changed the time between shots from 0.5 to 0.7 seconds [17]. *Apply:* list what makes the thing itself, leave that alone, change the fewest values and recheck every matchup. A nerf often crowns the runner-up.
8. **Prefer new behaviour to bigger numbers.** Cataclysm's designers warn that rising armour and damage become a dull arms race, and prefer enemies that change how you play [4].
9. **Make failure fair.** Attacks that could kill without warning need a signal first [4]. *Apply:* before any failure, the player can see the threat, has time to act and learns the cause.
10. **Forgive intent.** Celeste's published code allows a jump for 0.1 seconds after leaving a ledge [10]; its creator says such allowances help a hard game feel kind [21]. *Apply:* accept inputs that were nearly right and record the window as a rule. Our ledge grace of 10 ticks at 120 per second is 0.083 seconds.
11. **Teach by doing, when it matters.** Tips triggered by play stick better than a front-loaded tutorial, and timed hints help only those who are stuck [6]. *Apply:* let the room teach first; use words last.
12. **Prototype the question, not the feature.** Test core loop, controls, rules and edge cases quickly, and discard freely [7].
13. **Watch what players do; ask carefully what they think.** In group feedback the first voice steers the rest, so Valve took steps to limit it [20]. Slay the Spire's team checked how often cards were picked and won, and also sought live feedback, because numbers mislead: one card, Madness, looked too strong in winning decks mainly because players found it late, after weak decks had already lost [18]. *Apply:* log behaviour, ask one open question, and treat requests as clues.
14. **Write the bet before the test.** State the change, the expected effect and the reason. Decide beforehand which result counts as a win [8].

## 3. Workflow

1. **Frame.** *Output:* feeling, repeated action, audience, and what this is not. *Check:* it fits one page and agrees with the approved brief.
2. **Describe the loop.** Moment to moment action, most repeated action, what moves the player forward [5]. *Check:* each step gives a reason to do the next.
3. **Write rules as states.** Starting state, legal actions, feedback, result, recovery. *Check:* walk through pause, restart, held input, two events at once, zero and maximum.
4. **Put numbers in data.** Name, unit, starting value, safe range, reason. *Check:* no value lives only in prose.
5. **Check on paper.** Options against situations, or a small simulation. *Check:* no option is best everywhere or nowhere.
6. **Propose the cheapest prototype.** *Output:* what to build, what to fake, and the result that would change your mind.
7. **Playtest.** New people, no help, one question. *Output:* what they did, where they stopped, their words. *Check:* observation and interpretation are written separately.
8. **Decide.** Keep, change or drop. Change as little as possible, then repeat step 5.
9. **Hand off.** Rules file, edge cases, checks and a decision entry with the evidence. After building, update the document to match the game [2].

## 4. Quality checks

- Every option is the best choice in at least one situation that really occurs.
- No option is best, or tied for best, in all of them.
- Each stated weakness costs something in the fights the game contains. A short range is no weakness if every enemy walks up to you.
- Each rule has a value, a unit, a feedback signal and an edge case.
- One change per test, or the test says which effects cannot be separated.
- The playtest question has a result that would reverse the decision.
- **Sample size is stated.** If none of 5 testers hits a problem, up to 45 percent of players still could (95 percent confidence, our calculation). Small tests find problems; they do not prove their absence.
- Win rate and use rate are read together. Riot lowers its win rate bar for champions that are banned more often [19].

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Everyone settles on one option | It wins in every situation | Compare in a table; change what makes it win everywhere |
| Players complain about X, data shows Y | X is loud, Y is efficient | Compute both; act on the cause, explain X |
| A nerf creates a new favourite | Only one item was checked | Recalculate the whole table |
| "It's unfair" | Threat or cause was unclear | Improve the signal before the number |
| Players grind | Safe, slow play pays | Cap it, add risk, or automate it |
| A system is deep but ignored | It never touches the core loop | Connect it or cut it |
| Several thin activities in one feature | Content added over weak rules | Remove until one works well [12] |

## 6. Where experts disagree

- **Data or judgement.** Riot publishes thresholds [19] and Slay the Spire leaned on metrics [18], while Sirlin argues that you cannot solve your own game and need intuition [16]. *Choose:* judgement and arithmetic with small audiences. Roblox warns that games under about 1,000 daily players struggle to get useful experiments [8].
- **Exact numbers in a proposal, or none.** Space Station 14 keeps amounts out of early proposals [2]; the Halo talk is about 0.2 seconds [17]. *Choose:* early, say what must be balanced; before building, every value needs a starting point.
- **Show the maths or keep mystery.** Crawl wants rules clear enough to win without outside help, yet often prefers descriptions to precise figures [3]. *Choose:* exact numbers where the choice depends on them, plain signals elsewhere.
- **Simulation or concept.** Cataclysm looks to reality for balance [4]; Space Station 14 prefers intuitive over realistic [1]. *Choose:* whichever players can predict.

## 7. Working as an agent

**Alone:** rules, state tables, matchup tables, simulations in `project/sims/`, tuning files in `game/rules/`, test scripts for people. **Needs others:** building it, playing it, gathering play data. **Only a person:** whether it is fun, tense, funny or fair, and changes to approved direction. Never write "players will love this". Write "I predict ... because ..., and would change my mind if ...".

Language models tend to accept the loudest quoted feedback and to describe tradeoffs that do not exist in play. Calculate first, then read the comments. For browser games, state values in time and world units, not frames, and allow for touch and gamepad when setting timing windows.

## 8. Study next

1. How long should each forgiveness window be on touch screens?
2. Which questions make new players explain their choices without leading them?
3. When does a mix of options beat every single option, and how do we test that cheaply?
4. How do assist options change what a "fair" default is?
