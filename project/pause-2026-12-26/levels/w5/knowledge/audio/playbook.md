# Audio playbook: sound design and integration

## What good looks like

Each sound exists because an event needs it, and the player learns something from it. The one sound that matters now is always heard, even in the busiest second. The mix stays clear, never clips, and does not tire anyone after an hour. Sound follows the simulation exactly: no cue early, late or for an event that did not happen. With audio muted, the game loses mood, not information.

## Principles

1. **Start from the event list, not from sounds.** Give every event a row: what the player must learn, how urgent, how often, and the matching visual cue. Decide silence on purpose. Names must match the code's events exactly, because a wrong name fails without an error [19].
2. **Rank by what the player needs now.** Overwatch scored each enemy's importance from things like distance and whether it was looking or shooting at the player, then let that drive the mix [12]. In a small game, three or four fixed tiers are enough: danger, answer to my action, state change, background.
3. **Make the voice limit obey the ranking.** A limit protects speed and clarity, but "steal the oldest" can cut a long warning halfway through. Steal the lowest tier first, then the quietest or oldest in that tier [14][15].
4. **Stop identical sounds from stacking.** Five copies of one sound in one frame add up to 14 dB louder. Use a limit per event and a short cooldown, or play one sound with a size [5][14].
5. **Make space instead of volume.** When something must be heard, lower or thin out the rest: duck music, drop low tiers, keep warnings in a pitch range others avoid. Frostbite's HDR audio does this by culling what the loudest sound would hide [13].
6. **Build buses first.** Master, then music, effects, interface and voice. Players get a volume for each and a mute. Pausing must be able to stop effects while menu sounds stay alive [5][7][20].
7. **Leave headroom, and do not trust a limiter to create it.** Digital output clips above 0 dBFS. Set levels for the worst overlap [3][7]. The browser's compressor is not a hard ceiling, and by default it adds make-up gain, so it raises quiet sounds [6].
8. **Vary what repeats, fix what informs.** Footsteps and hits need several takes with small random pitch and level, and no immediate repeat. A warning must sound the same every time to be learned [3][8][11][21].
9. **Schedule on the audio clock.** Timers jitter. For music or chained notes, look ahead and hand exact start times to the audio system [4].
10. **Every critical cue has a visible partner.** Write both in the same row. Caption important sounds that are not speech. Offer mono if direction matters [20].
11. **Integrate one, then batch.** Take one sound through naming, import, event, mix and test in the real game before making thirty [19].
12. **Judge the mix in context, more than once.** Set rough levels early, revisit at each milestone, and listen on small speakers and at low volume [18].

## Workflow

1. **Read the events and rules.** Output: the event table. Move on when every event has a sound or a written reason for silence, and names match the code.
2. **Set the sound direction.** Output: a few lines on materials, tone and what to avoid, plus two or three references. Move on when the art direction and owner agree.
3. **Plan the mix.** Output: buses, tiers, voice limit, limits per event, cooldowns, ducking, headroom budget. Move on when the worst second you can imagine still works on paper.
4. **Make placeholders.** Output: a rough sound for every critical event. Move on when timing is right in play. Do not polish before this.
5. **Integrate one finished example.** Output: one cue, end to end. Move on when it plays once per event, stops on pause and mute, and has its visible partner.
6. **Batch by group.** Output: named, trimmed files with source and license recorded. Move on when no file has leading silence, clipping or a click at the ends.
7. **Mix in play.** Output: a level sheet and a loudness reading of a long session. Move on when the quality checks pass.
8. **Test muted, then hand over.** Output: the mute result, a worst-case trace, known gaps, and what needs a listener.

## Quality checks

| Check | Number | Applies to |
|---|---|---|
| Event names | Every cue name exists in the event list, and every event is covered or silent on purpose | All |
| Peak | Below 0 dBFS in the worst overlap; console practice is -1 dBTP | [7][17] |
| Adding sounds | n identical copies in step: +20 log n dB. Unrelated sounds: about +10 log n | Arithmetic, so any engine |
| Loudness, whole session | About -24 LKFS for home, -18 for portable, 2 either way, over 30 minutes or more | Sony figures as reported by others [17]. No browser standard was found |
| Danger cue | Plays to its end in the busiest trace | All |
| Same event | One start per event, limit and cooldown set | [14] |
| Variation | 4 to 8 takes for footsteps | Rule of thumb [21] |
| First sound in a browser | Works after the first press; context state is `running` | [1][10] |
| Hidden tab | Silent, and returns correctly | [3][5] |
| Mute | A tester names each critical event with sound off | [20] |

Browser code and compressor numbers: `topics/web-audio.md`.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Warning missing only in big fights | Oldest voice stolen, or the limit ignores priority | Steal by tier; reserve a voice for danger |
| Sudden loud burst on pickups | Same event many times in one frame | Limit per event, 50 ms cooldown, tune by ear |
| No sound at all in the browser | Context made before a press, still `suspended` | Create or resume it inside the press [1][10] |
| Everything louder after adding a "limiter" | Automatic make-up gain | Lower the level after it, or use headroom instead [6] |
| Clicks at starts and ends | Level jumps | Fade a few milliseconds |
| One event always silent | Name mismatch | Fail the test when a cue has no event |
| Sounds carry on in pause | Muted or disconnected, not stopped | Suspend the context, or stop and restart sources [5] |
| Players tire of a sound | It is frequent, bright and always the same | Lower it, vary it, or play it less often |

## Where experts disagree

- **Compress the whole mix, or leave it alone?** Browser tutorials put a compressor last as routine [3]. HDR style mixing removes sounds rather than squashing them [13]. For a small set of effects, set levels and limits first. Add compression only for a reason you can hear.
- **Real or designed?** Overwatch bent real acoustics so that players could play by sound [12]. Bend realism whenever the sound carries a decision. Keep realism for places and mood.
- **Layered music or switched sections?** Layers change smoothly but share one harmony and tempo. Sections allow big contrast but need good exits. Many games mix the two [16]. Choose layers for intensity and sections for changes of place.
- **Vary or repeat?** Variation prevents fatigue; constancy makes meaning. Decide by tier (principle 8).

## Working as an agent

**Alone, with files:** event table, name checks, voice simulation from a trace, level arithmetic, synthesised cues in code, bus graph, tests that each event starts one cue, license records.

**Needs tools or QA:** loudness and true peak of rendered audio, real browser start and tab behavior, latency, phone speakers.

**Only a person can judge:** whether a sound is pleasant, clear, funny, frightening or tiring. You cannot hear. Say "calculated peak -2.1 dBFS", never "sounds good". Ask the owner to listen to named moments, with one question each.

**This studio today:** cues are synthesised with oscillators from simulation events, and there is no music. Keep that until the owner asks for more. Any new sound needs its visible partner agreed with the interface work.

## Study next

1. How should tiers and ducking be tuned for a one-person browser game with under 20 cues?
2. What loudness do well-made browser games really ship at, measured?
3. How do designers teach a sound's meaning in the first minute?
4. Which synthesis methods give rich effects without audio files?
