# Testing an idea before building it

Two quick checks on paper. Use the first when a problem keeps coming back after every fix, and the second when a mechanic feels thin or a proposal adds features.

## Check 1: are two promises fighting?

Alex Jaffe separates hard problems, which skill and tuning can solve, from **cursed** ones: two things the player was promised that cannot both be true [26].

1. Write the two promises as the player would say them: "I want to ..." and "I want to ...".
2. For each, write what the game **must** have for it to be true.
3. Compare the lists. If one needs X and the other needs not-X, no tuning will fix it.
4. If they do not contradict each other, the problem is only hard. Go back to numbers.

Examples from the talk [26]:

| Promise | Against | Result |
|---|---|---|
| Finding exciting loot | Trading it freely | Loot turns into money |
| Winning by skill, many players, everyone against everyone | Freedom to pick targets | Politics decides |
| Expressing myself | Progressing towards goals | Goals crowd out play |

**Then give something up on purpose.** Four ways, each with a price [26]:

| Way | What you do | What you usually lose (our summary) |
|---|---|---|
| **Barrier** | Remove the action that causes it | Freedom |
| **Gate** | Make the bad state hard to reach, or hard to notice | Clarity |
| **Carrot** | Reward players for steering away | Purity; some will still ignore it |
| **S'more** | Accept it and make it fun | The game you first meant to make |

*Output:* the two promises, the contradiction, the way chosen and the sacrifice in one sentence, for the decision log. The sacrifice is the owner's choice if it touches the approved promise.

Do not use "cursed" as an excuse. Most troubles, including nearly every dominant option, are ordinary: see `dominance-check.md`.

## Check 2: is there a skill in it?

Mike Stout blames most shallow mechanics on **too many objectives and too few skills** [28]. As a junior on Ratchet & Clank 2 he kept adding things to a block-moving puzzle: bombs, robots, lasers. Every one still meant "carry this from here to there". Players grew confused, and about half the time went on teaching.

1. Write each challenge as: *"I want the player to [skill] in order to [objective]."*
2. Strike out basic actions such as "go there" or "press it". They are not skills.
3. Strike out skills that are the same one in other clothes, then duplicate objectives.
4. Count what is left. Many objectives and one skill is the warning sign.
5. Cut the duplicates **before** adding anything. If it is still thin, add one skill, not one object. Rewrite the sentence, prototype and test.

Be exact. "Use the dash to cross" is vague. "Judge when the dash is ready again, and wait on a small ledge for it" names a skill that can grow: less room, a moving ledge, a reason to hurry.

**Listen to which complaint it is** [28]:

| They say | Likely need |
|---|---|
| "The whole game is repetitive" | More variety |
| "This part is boring", and little more | Better feedback and effects first; cheap, and often enough |
| "Fun at first, then flat" or "too easy" | Depth: a new skill |

Depth is not always the aim. Something small, charming or emotional can be made worse by it [28].

## A last check on finales

The end should test what the game taught. Many players felt that FTL's last fight broke the rules they had learned. For its next game Subset ruled out a tough final enemy in Into the Breach, because some teams there cannot kill things, only delay them [29]. For each way to play that you allow, ask whether the final challenge can be met.

Numbers in brackets refer to `../references.md`.
