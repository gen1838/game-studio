# Subtitles and captions

Read this when the game has speech, or a sound that tells the player something. Source numbers refer to `../references.md`.

**Subtitles** give the speech. **Captions** also give the sounds. They are separate features, and stores treat them so. Say which one you built.

## Numbers to start from

| Item | Start here | Source |
|---|---|---|
| Line length | 37 characters on a TV, 40 at most | [18][28] |
| Lines at once | Two. Three only when you must | [18][28] |
| Text height | 3% of screen height: 32 px at 1080p. Treat 28 px as the floor | [28] |
| Time on screen | 0.3 to 0.375 s a word (160 to 180 words a minute), at least 1 s | [18][28] |
| Children | 3 to 3.5 s a line under 13; 4 to 4.5 s under 7 | [18] |
| Gap between two subtitles | About 0.25 s, so the change is seen | [18] |
| Edge margin | 5% of the screen | [28] |

The sources disagree on size: one cites 46 px for broadcast subtitles at 1080p [18]. That is the case for a size option. On a phone, set the size in CSS pixels, as `measuring.md` explains; 3% of a phone held sideways is unreadable.

**Worked check.** "The bridge is gone. We cross at dawn or not at all." is 12 words, so it needs about 3.6 to 4.5 seconds. It has 51 characters, so it needs two lines. Break after "gone." and not inside a phrase.

## Rules

1. **Give it a background.** A thick black outline is the minimum. A drop shadow alone fails on bright scenes. A box at about 50% black is a good default [18].
2. **One sentence for each subtitle** [28]. Never show the line before it is spoken if it gives away a joke or a surprise [18].
3. **Name the speaker** when they are off screen or more than one person talks. Color may help but not replace the name.
4. **Bottom center, and out of the way.** Move the subtitle when a prompt or health bar needs that space [18].
5. **Put sounds in brackets, and describe the sound,** not the action: "[metal creaks overhead]", not "[trap opens]" [28].
6. **Rank the captions.** When several sounds compete, show threats before mood. A short queue with priorities stops the text from flickering [18].
7. **Offer them before the first line of speech.** An option found after the opening scene is too late [18][28].
8. **Avoid italics and all capitals** for long text. Avoid thin type.

## Smallest useful set of options

On or off, small or large, box or no box. Hamilton picks size and box as the two that help most [18]. Add captions as their own switch. Left 4 Dead 2 lets players choose speech only, because full captions overwhelm some people [31].

## What to check

- Longest line in the longest language, at the largest size, on the smallest screen.
- A subtitle over the brightest and darkest scene.
- Every sound that asks for a reaction has a caption or another visible cue. Play one level muted and note each death you could not have seen coming.
- Pause, skip and restart leave no text behind.

**Only a person can judge** whether the text can be read while playing. Ask deaf and hard of hearing players, and ask players who simply play muted.
