# Mixing so the right sound is heard

Read this when setting levels, ducking, voice limits or loudness. Browser details are in `web-audio.md`. Numbers in brackets are those in `references.md`.

## 1. Rank before you touch a level

Find the loudest and the quietest sound the game needs, then order everything between by asking "may X cover Y?". *Fable II* set its ends as a troll slam and the player's footsteps. While the troll slams, even a legendary gun is quieter [18]. Write the list down. It settles arguments and shows what may be dropped.

Check the extremes again when two things happen at once: the biggest danger with the busiest player action.

## 2. Loudness is not importance

Frostbite's HDR audio gives every sound a loudness as heard at the listener. The loudest one moves a window, and what falls below the window is not played [13][25]. It is culling, not compression. The team found loudness a good stand-in for importance "especially in FPS" [13], and kept manual priorities and extra headroom for exceptions such as speech [25].

In a small game the vital sound may be a quiet warning. So:

- Use fixed tiers for importance, and loudness only to choose within a tier.
- The highest tier is never culled. Use it for very few cues, or it means nothing [25].
- The price of any automatic mix is that no other sound is guaranteed to be heard [25]. List which ones you accept losing.

## 3. What to skip, and when

- **One-shots:** decide before starting. If it would be out of range, near silence, or over its own limit, never start it [27].
- **Loops:** fade over 0.25 to 0.5 seconds, stop, and check regularly whether to bring them back [27].
- **Crowds:** past two of the same source nobody tracks single steps. Play one group sound instead [27][30].
- **Long loops:** let them speak, then step back. *LittleBigPlanet* lowered some loops after about 15 seconds, over about 30 [18].
- **Footsteps:** matter when the player sets off, less ten seconds later. If nobody would miss them, leave them out [27].

## 4. States: menu, pause, big moment

Give each state a priority, and let the highest active one set the buses. When it ends, the next one down applies. Nothing has to remember "the levels before". *Heavenly Sword* used this for pause during a special move [18].

Do not let ducks multiply. *Prototype 2* had bugs and audible bumps when a menu duck and a speech duck overlapped [18]. For each bus, use the strongest duck only.

Three duck strengths covered nearly everything there: a slight one for calm scenes, a normal one, and an extreme one for chaos [18].

## 5. Order of work

1. Turn everything down first. During development every sound creeps up to be noticed [18].
2. Make each group consistent with itself: all speech, all effects, all music. That was about three quarters of the job on *Prototype 2* [18].
3. Then mix moments, in play, not sound by sound.
4. Mix all through production. *Battlefield: Bad Company* did, and needed only a couple of days at the end [25].
5. Split the final pass over at least two days, because ears tire [18].
6. Listen again on a poor speaker, and ask someone who did not make it.

## 6. Loudness numbers

Sony's audio director gave these in 2013: -23 LUFS on a home console, -18 on a portable, true peak at most -1 dBTP, loudness range at most 20 LU. Measure at least 30 minutes that represent all kinds of play, with splash screens and credits apart [26]. Later reports of the same standard say -24 [17]. A change of 1 LU is 1 dB [26].

One average hides a lot. *Prototype 2* aimed for -23 everywhere and found action too timid. It shipped near -19 overall, with -23 for story scenes and up to -13 for the wildest missions [18]. That is one loud action game from 2012, not a target.

For a short browser game: measure calm play, the busiest minute and menus separately, and report all three.

## 7. Sound can give secrets away

Danger music that starts because an enemy exists, not because the player noticed it, reveals the ambush. Trigger on "seen or heard". Log which rule started each sound, so odd choices can be traced [28].

## 8. Music, if the owner asks for it

- **Sections** show progress and make a change dramatic. One level used an intro, a main loop, a short loop before a big leap, a new section on landing, and an ending [16].
- **Layers** in step show rising progress or tension without cutting the piece [16].
- A short reward melody can sit on its own layer. It must fit every section's harmony, so write it first [16]. Writing it first is this studio's advice.
