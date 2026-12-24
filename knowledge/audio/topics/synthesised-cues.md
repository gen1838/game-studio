# Making varied cues without audio files

Read this when writing or repairing a synthesised sound. Numbers in brackets are those in `references.md`. The recipes are starting points worked out from the sources, and nobody has listened to them. A person must.

## 1. Is synthesis the right tool?

Good candidates repeat often, must follow a changing value, or come in too many forms to record: footsteps, impacts, wind, whooshes, rolling [29]. Poor ones are speech and anything players know well from life. Costs: more code, uneven processor use, and faults that are "sounds wrong" instead of "does not play", which testers find hard to report [29].

## 2. Work from the sound, not the physics

1. Collect a few examples of the sound you want.
2. Describe what they share: length, attack, noise or pitch, how brightness moves.
3. Pick the simplest synthesis that gives those traits.

This needs less processing and less expert knowledge than simulating the cause. Wind can be a noise source through band-pass filters, with no airflow model [29].

## 3. Building blocks

| Sound | Source and shape | Control from the game |
|---|---|---|
| Dash, whoosh | Noise through a band-pass filter. Centre rises, then falls, with the level | Speed moves centre and level |
| Drop, bubble, soft pickup | One sine that decays quickly. A small bubble is higher [29] | Size sets pitch |
| Landing, step | Short noise burst for contact, short low sine for body | Fall speed sets level and body length |
| Hard impact | Three to five decaying sines at unrelated pitches, with a click | Material sets pitches and decay |
| Warning | Fixed pitches and rhythm | Nothing. It stays the same |

Separate three jobs in code: when it happens, what makes the sound, and what shapes it over time [29]. Then each can be tested alone.

## 4. Few controls, short ranges

Every parameter looks free and is a trap. Allow two or three for each cue, clamp each one, and test the corners early [29]. A sound that works at normal speed often whistles or vanishes at the extremes.

## 5. Variation

Two speakers at GDC agree on what to vary for footsteps: source, volume, pitch and low-pass filter. One adds small offsets in time [27][30]. One says to be extreme, because it is the sound played most [27]. Start small, widen until someone notices, then step back.

- With synthesis, vary brightness and noise seed before pitch. Pitch changes sound like a tune.
- Do not repeat the last choice.
- Use a seeded random source, separate from the game rules, so a bad sound can be made again.
- Cues that carry a warning do not vary.

The published "4 to 8 takes" could not be traced to a strong source [21]. Judge by repetition in play instead.

## 6. Checks by script

Render each cue with `OfflineAudioContext`, at the lowest, middle and highest value of each control and with 20 seeds. Record:

- highest peak, and spread of loudness between seeds. More than about 3 dB is worth a look
- length, and that the last samples are near zero
- first and last sample near zero, to avoid clicks
- no invalid numbers
- how far the brightest part sits from the warning's pitch range

The 3 dB and the 20 seeds are this studio's rules of thumb.

Then hand a person one page of buttons, one question for each: "Which of these is danger?" A cue that scores well by script and is misread by a person has failed.
