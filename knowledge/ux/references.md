# UX references

Access labels are explained in `knowledge/FORMAT.md`. WCAG, Microsoft, Godot, MDN and web.dev pages marked READ were read from their publishers' official source repositories on GitHub, December 2026. The live page may differ in small ways.

1. W3C, *Understanding SC 1.4.3 Contrast (Minimum)*, WCAG 2.2. https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html. 4.5:1 and 3:1, why those numbers, and no rounding. `READ`
2. W3C, *Understanding SC 1.4.11 Non-text Contrast*. https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html. 3:1 for controls, states, focus marks and meaningful graphics; how to test gradients. `READ`
3. W3C, *Understanding SC 1.4.1 Use of Color*. https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html. Color may help but may not be the only visible signal. `READ`
4. W3C, *Understanding SC 2.5.8 Target Size (Minimum)*. https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html. 24 px floor and the spacing circle test. `READ`
5. W3C, *Understanding SC 2.3.1 Three Flashes or Below Threshold*. https://www.w3.org/WAI/WCAG22/Understanding/three-flashes-or-below-threshold.html. Flash limits, area, and why switching off later is not enough. `READ`
6. W3C, *Understanding SC 2.4.7 Focus Visible*. https://www.w3.org/WAI/WCAG22/Understanding/focus-visible.html. Focus must be visible and not time limited. `READ`
7. Microsoft, *Making games accessible*. https://learn.microsoft.com/windows/uwp/gaming/accessibility-for-games. Two principles, a review checklist by feature, subtitle and flashing numbers. `READ`
8. Microsoft, *Gamepad and remote control interactions*. https://learn.microsoft.com/windows/uwp/ui-input/gamepad-and-remote-interactions. First focus, focus traps, sliders, back button, 10 foot design. `READ`
9. Microsoft, *Focus navigation without a mouse*. https://learn.microsoft.com/windows/apps/develop/input/focus-navigation. Where directional focus fails. `READ`
10. Godot, *Keyboard/Controller Navigation and Focus*. https://docs.godotengine.org/en/stable/tutorials/ui/gui_navigation.html. First focus must be set in code; explicit neighbors. `READ`
11. Godot, *Multiple resolutions*. https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html. Base size, stretch and anchors. `READ`
12. Electronic Arts, *Fonttik* readme and settings. https://github.com/electronicarts/fonttik. A shipped publisher's automatic text size and contrast checker, with its default limits. `READ`
13. Electronic Arts, *IRIS* readme. https://github.com/electronicarts/IRIS. Automatic flash and pattern checks, and their failure limits. `READ`
14. Dodson and others, *Accessible tap targets*, web.dev, 2020. https://web.dev/articles/accessible-tap-targets. About 48 px targets with 8 px gaps. `READ`
15. MDN, *Using the Gamepad API*. https://developer.mozilla.org/docs/Web/API/Gamepad_API/Using_the_Gamepad_API. Gamepads show up after a press and must be polled. `READ`
16. W3C, *Understanding SC 2.3.3 Animation from Interactions*. https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html. Harm from motion and the reduced motion setting. `READ`
17. Microsoft, *Xbox Accessibility Guidelines*, version 3.2, 2023, guidelines 101 to 107 and 112. https://learn.microsoft.com/xbox/accessibility/xbox-accessibility-guidelines/101. Text size, contrast, more than one sense, subtitles, input, navigation. `PARTIAL` (search extracts)
18. Ian Hamilton, *How to do subtitles well*, Game Developer, and GDC 2019. https://www.gamedeveloper.com/audio/how-to-do-subtitles-well-basics-and-good-practices. Practical subtitle rules, near 38 characters a line. `PARTIAL` (extracts)
19. *Game Accessibility Guidelines*. https://gameaccessibilityguidelines.com. Basic, intermediate and advanced tiers from a developer and specialist group. `PARTIAL` (extracts)
20. Naughty Dog, *The Last of Us Part II* accessibility feature notes, PlayStation Blog, 2020, and later interviews. https://blog.playstation.com. More than 60 settings, three presets, consultants involved from early on. `PARTIAL` (extracts and press)
21. Medlock, Wixon, Terrano, Romero and Fulton, *Using the RITE method to improve products*, 2002. Fix and retest between players, from the Age of Empires II tutorial. `PARTIAL` (extracts)
22. David Candland, *Tenacious Design and The Interface of Destiny*, GDC 2016. https://www.gdcvault.com/play/1023460. How many prototypes a shipped interface throws away. `PARTIAL` (summary)
23. Celia Hodent, *Developing UX Practices at Epic Games*, GDC Europe 2014, and *The Gamer's Brain*. https://celiahodent.com. Seven usability pillars: signs and feedback, clarity, form follows function, consistency, minimum workload, error prevention and recovery, flexibility. `PARTIAL` (slide and blog extracts; book not read)
24. Brian Cronin, *Playtesting Process for Ultra Small Teams*, GDC 2026. A guess, a small round, then act. `PARTIAL` (slide extracts)
25. Nielsen Norman Group, *Response Times: The 3 Important Limits*. https://www.nngroup.com/articles/response-times-3-important-limits/. The 0.1 second limit. `PARTIAL` (extract)
26. Fagerholt and Lorentzon, *Beyond the HUD*, Chalmers, 2009, with later player studies on in-world displays. Kinds of game interface, and mixed results on which suits which information. `PARTIAL` (abstracts and summaries)
