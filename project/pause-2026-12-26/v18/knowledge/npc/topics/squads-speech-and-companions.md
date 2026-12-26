# Squads, speech and companions

Read this when several characters should look as if they work together, when nobody notices what an enemy does, or when the player has a helper. Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. Players miss what you do not show

In one study, 12 design students played a turn-based game against 22 opponents. 83% did not recognise the one that moved at random, and honest opponents were accused of cheating [30]. A small sample, but a useful warning: spend the first day on showing a decision, not on improving it.

A solo shooter developer aims for the same: easy to read, slightly unpredictable, not intelligent [32].

## 2. Roles, handed out one at a time

The Last of Us uses one coordinator that owns roles such as flanker, approacher and investigator [24]:

```
character asks for a role  ->  coordinator picks the best candidate now  ->  yes or no
character confirms         ->  works  ->  gives the role back
```

- Each role has a limit, often one. One flanker is a threat; three leave nobody in front.
- Give the flank to the cheapest route, not to whoever asked first. Give an open shot to the first who asks, because speed matters more there [24].
- Judge "behind the player" against a **steady** direction of the fight. The team first used a map of what the player could see, which changed with every step, so flank routes changed too [24].
- Reject cover if the way there runs towards the player [24].

## 3. A front line and confidence

Days Gone, for groups in the open [28]:

- **Confidence** in five levels, from the strength of both sides, kills and losses. It decides press, hold or retreat, and spreads between friends. Losing two friends then changes behaviour visibly.
- **A line** between the sides with a gap in the middle. Each member gets a lane, so they do not bunch up. Move the line only past a set threshold and limit its speed.
- **Retreat in halves**: one half moves while the other shoots.
- **Leave a way out.** Flankers keep the player's rear open.
- **Push against passive players, ease off against aggressive ones.** Otherwise both sides wait, or both charge.

For a small browser game take confidence, one flanker and the open rear. The moving line pays off only with about five or more agents. (Studio judgement.)

## 4. Speech

F.E.A.R. used short exchanges, not single shouts. Two characters talking about the player prove they share a plan [16].

- **Explain doing nothing.** A trapped soldier who says he has nowhere to go looks human; a silent one looks broken [16].
- **Name places.** Tag areas ("the crates") so that lines can point at them [16].
- **A line may promise what players then imagine.** Calls for reinforcements had no code behind them, yet reviews praised it [16]. Do this for colour, never for a warning that the player must act on.
- **Three tiers of detail.** Write the exact line, a looser one and a general one. Fall back when the exact one was just used [19].
- **Cooldowns by line**, longest for the most memorable [29].

## 5. Reactions

Every strong player action gets a reaction, of fitting strength, the same kind each time [29]. Vary the animation and the words, not the meaning. In a group, spread reactions by 0.2 to 0.4 s, or they look like one puppet [29].

Differences between characters look natural on a bell curve, not an even spread: add three random numbers from -1 to 1 for speed, reaction or fire rate [31]. Use the seeded generator.

## 6. Companions

Rules from Ellie in The Last of Us [18]:

1. **Stay near.** Most complaints about helpers start with distance. Candidate places lie on a ring round the player. Reject those without a clear line to the player, facing a wall, or where a step forward leaves the room.
2. **Never run past or in front of the player.** Limit short moves. Change walking speed by up to 25% before switching between walk and run.
3. **Dodge late.** Step aside only at the last moment; early dodging looks nervous.
4. **Do not teleport.** The one exception is rescuing the player, with the camera facing elsewhere.
5. **Hold fire until the player fights** or is in danger.
6. **Do not spoil stealth.** The helper's hiding worked 90 to 95% of the time, and the rest ruined it. So enemies ignore her while the player is hidden. This cheat helps the player and is worth it.
7. **Make help rare.** Ammunition every minute lost its value. Long timers made each gift a moment.
8. **Never report what the player cannot check**, such as an enemy they cannot see.

## 7. Checks

- One flanker at most, and the role comes back on death, stagger and lost target.
- With sound off, an observer can still name what each enemy is about to do. Ask a person.
- No line repeats inside its cooldown over 1,000 seeded fights.
- Reactions in a group never start on the same tick.
- The companion never blocks a doorway for over a second, never stands between player and target, and never triggers an alarm.
