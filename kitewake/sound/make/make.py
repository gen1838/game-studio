"""Makes every sound and piece of music in the game. Needs Python 3, numpy and ffmpeg. No downloads, no samples.

    python3 kitewake/sound/make/make.py            everything, about two minutes
    python3 kitewake/sound/make/make.py effects    only the effects; add a word to filter: effects bell_
    python3 kitewake/sound/make/make.py music fly  one piece
    python3 kitewake/sound/make/make.py check      measure what was made
    python3 kitewake/sound/make/make.py sampler    project/audio/kitewake-sampler.mp3; with the word steam: kitewake-steam.mp3, climb: kitewake-climb.mp3
The same numpy and ffmpeg give the same bytes: every random number starts from synth.SEED."""
import sys

if __name__ == "__main__":
    what, only = (sys.argv[1:] + ["", ""])[:2]
    if what in ("", "effects"):
        import effects
        effects.make(only)
    if what in ("", "music"):
        import music
        music.make(only)
    if what in ("", "check"):
        import check
        sys.exit(check.main())
    if what == "sampler":
        import sampler
        {"steam": sampler.steam, "climb": sampler.climb}.get(only, sampler.main)()
