# Audio references

Access labels are explained in `knowledge/FORMAT.md`. MDN, web.dev, Godot, W3C and Valve items marked READ were read from the publishers' official source repositories on GitHub, December 2026. The live page may differ in small ways.

1. MDN, *Web Audio API best practices*. https://developer.mozilla.org/docs/Web/API/Web_Audio_API/Best_practices. Start audio in a user action, check for `suspended`, give the user control. `READ`
2. MDN, *Audio for Web games*. https://developer.mozilla.org/docs/Games/Techniques/Audio_for_Web_Games. Mobile limits, priming, layered tracks, starting on the beat. `READ`
3. Boris Smus, *Developing game audio with the Web Audio API*, 2012. https://web.dev/articles/webaudio-games. Intensity layers, crossfades, pools with random pitch, clipping, tab visibility. `READ`
4. Chris Wilson, *A tale of two clocks*, 2013. https://web.dev/articles/audio-scheduling. A 25 ms timer with a 100 ms look ahead on the audio clock. `READ`
5. Zeb Goddard, *Case Study - A Tale of an HTML5 Game with Web Audio*, 2012. https://web.dev/articles/webaudio-fieldrunners. A shipped port: bus graph, one-shot sources, rapid repeats, and pausing that relied on a browser bug. `READ`
6. W3C, *Web Audio API* specification, `DynamicsCompressorNode` section. https://webaudio.github.io/web-audio-api/#DynamicsCompressorNode. Defaults, curve and the make-up gain formula. `READ` (that section only)
7. Godot, *Audio buses*. https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html. Decibels, bus layout, master under 0 dB. Its "half as loud" for 6 dB is really half the amplitude. `READ`
8. Godot, *Audio streams*. https://docs.godotengine.org/en/stable/tutorials/audio/audio_streams.html. Random choice, pitch and level in the engine; limits on the web. `READ`
9. Godot, *Sync the gameplay with audio and music*. https://docs.godotengine.org/en/stable/tutorials/audio/sync_with_audio.html. Mix chunks and output latency, and how to correct for them. `READ`
10. MDN, *Autoplay guide for media and Web Audio APIs*. https://developer.mozilla.org/docs/Web/Media/Guides/Autoplay. When browsers block sound and how to recover. `READ`
11. Valve, Source SDK 2013 soundscape script, *soundscapes_streetwar.txt*. https://github.com/ValveSoftware/source-sdk-2013. Shipped ambience data: pools, random gaps, small ranges of pitch and level. `READ`
12. Scott Lawlor and Tomas Neumann, *Overwatch: The Elusive Goal: Play by Sound*, GDC 2016. https://www.gdcvault.com/play/1023010. Importance scores, occlusion by path, gameplay information as a mix pillar. `PARTIAL` (summaries and articles)
13. DICE, *HDR audio in Frostbite*, talk slides. https://www.ea.com/frostbite. Loudness as priority; what would be masked is not played. `PARTIAL` (slide extracts)
14. Firelight, *FMOD Studio User Manual 2.03*, event macros. https://www.fmod.com/docs/2.03/studio/. Max instances, stealing modes, cooldown, priority. `PARTIAL` (extracts)
15. Audiokinetic, *How to get a hold on your voices*. https://www.audiokinetic.com/blog/. Limits, virtual voices and their cost. `PARTIAL` (extracts)
16. Winifred Phillips, GDC 2021 articles on layered and resequenced music. https://www.gamedeveloper.com. Trade-offs of each method. `PARTIAL` (extracts)
17. Audiokinetic, *Mastering a Game with Wwise, part 1*, reporting Sony ASWG-R001 loudness targets. https://www.audiokinetic.com/blog/. -24 and -18 LKFS, -1 dBTP, 30 minutes or more. `PARTIAL` (second hand; the Sony document was not opened)
18. Rob Bridgett, articles on game mixing, and *Leading with Sound*. Mixing through production, grouping and ducking. `PARTIAL` (extracts and reviews; book not read)
19. A Sound Effect, game audio pipeline article, and Audiokinetic, *Naming Convention Best Practices*. https://www.asoundeffect.com. Asset list, create, implement, test, repeat. `PARTIAL` (extracts)
20. Microsoft, *Xbox Accessibility Guidelines* 103 and 105, 2023. https://learn.microsoft.com/xbox/accessibility/xbox-accessibility-guidelines/103. More than one sense; separate volumes; mono. `PARTIAL` (extracts)
21. A Sound Effect and similar articles on footstep variation. https://www.asoundeffect.com. 4 to 8 takes and no immediate repeat, as a rule of thumb. `PARTIAL` (extracts, weak evidence)
22. *pyloudnorm* readme. https://github.com/csteinmetz1/pyloudnorm. A free loudness meter to the broadcast standard, with 400 ms blocks. `READ`
23. ITU-R, *BS.1770*, and EBU, *R 128*. How loudness is measured, and the European broadcast target. `KNOWN`
24. Karen Collins, *Game Sound*, MIT Press, 2008. History and theory of sound in games. `KNOWN`
