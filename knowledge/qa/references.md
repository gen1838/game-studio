# QA references

Read on 2026-12-24. Talks marked READ were read as slides; no video could be opened. Talks known only through notes or a summary page are PARTIAL.

1. Jonathan Bach and James Bach, *Session-Based Test Management*, 2000. https://www.satisfice.us/articles/sbtm.pdf . Chartered, uninterrupted, reviewable sessions; notes split into testing, bug work and setup. `PARTIAL`
2. Cataclysm: Dark Days Ahead contributors, *Issue triage*, living document. https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/ISSUE_TRIAGE.md . A shipped game's real severity order, with crash and save loss at the top. `READ`
3. Godot contributors, *Bug triage guidelines* (3.5 docs). https://docs.godotengine.org/en/3.5/community/contributing/bug_triage_guidelines.html . Exact meaning of confirmed, regression and high priority. `READ`
4. Godot contributors, *Bug report template*. https://github.com/godotengine/godot/blob/master/.github/ISSUE_TEMPLATE/bug_report.yml . Fields a usable report needs, including versions where the bug does not occur. `READ`
5. Microsoft, Playwright, *Best practices*. https://playwright.dev/docs/best-practices . Test what the user sees, isolate storage, wait on conditions. `READ`
6. Microsoft, Playwright, *Visual comparisons*. https://playwright.dev/docs/test-snapshots . Why screenshots differ by system, and how to keep a fair baseline. `READ`
7. Chromium, *Addressing flaky web tests*. https://chromium.googlesource.com/chromium/src/+/main/docs/testing/web_tests_addressing_flake.md . Ways to reproduce a flake and its usual causes. `READ`
8. MDN, *Page Visibility API* and *visibilitychange event*. https://developer.mozilla.org/en-US/docs/Web/API/Page_Visibility_API . What stops in a hidden tab and which event to trust. `READ`
9. MDN, *Storage quotas and eviction criteria*. https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria . Limits, errors when full, and when browsers delete data. `READ`
10. MDN, *requestAnimationFrame*. https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame . Why speed must not depend on refresh rate. `READ`
11. MDN, *Using the Gamepad API*. https://developer.mozilla.org/en-US/docs/Web/API/Gamepad_API/Using_the_Gamepad_API . A pad is visible to the page only after the player uses it, so test connect and disconnect. `READ`
12. Google, Android, *Core app quality guidelines*. https://developer.android.com/docs/quality-guidelines/core-app-quality . Concrete interruption tests and visual limits. `READ`
13. Cataclysm: Dark Days Ahead contributors, *Testing*. https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/c++/TESTING.md . How shared state and randomness create flakes in a game's tests. `READ`
14. Microsoft, *Code-with-Engineering Playbook: smoke testing*. https://github.com/microsoft/code-with-engineering-playbook/blob/main/docs/automated-testing/smoke-testing/README.md . The smoke test as a shallow gate before deeper work. `READ`
15. Andrew Fray and others, *Automated Testing Roundtables*, GDC 2021. Attendee notes: https://github.com/Kadino/gdconf_notes/blob/main/gdc2021.md . How studios handle flakes, reports, and ranked screenshot differences. `PARTIAL`
16. Henry Golding, *Lessons Learned in Adapting the Sea of Thieves Automated Testing Methodology to Minecraft*, GDC 2021. https://gdcvault.com/play/1027345 . Mid level tests, quarantine and culture change. Read through the notes in 15. `PARTIAL`
17. Fabien Gravot, *Final Fantasy VII Remake: Automating Quality Assurance*, GDC 2021. Notes in 15. Replay finds rare bugs but stays on the recorded path. `PARTIAL`
18. Nicholas Joebgen, *Better Live Game Releases with Persona Based Testing*, GDC 2021. Notes in 15. Player goals replaced a huge checklist. The numbers come from the notes, not the talk itself. `PARTIAL`
19. Mike Ambinder, *Valve's Approach to Playtesting*, GDC 2009. https://gdcvault.com/play/1566 . Designs as hypotheses, playtests as experiments, observation first. Slides: https://media.gdcvault.com/gdc09/slides/GDC09_Ambinder_ValvesApproach.pdf . `READ` (slides)
20. Games User Research, *How many players do I need for a playtest?* https://gamesuserresearch.com/how-many-players-do-i-need-for-a-playtest/ . Steve Bromley, 2022. 6 to find problems, 12 to understand players, 100 to measure within about 10 points. `READ`
21. Robert Masella, *Automated Testing of Gameplay Features in Sea of Thieves*, GDC 2019. https://gdcvault.com/play/1026366 . Slides with full notes: https://media.gdcvault.com/gdc2019/presentations/Masella_Robert_AutomatedTestingOf.pdf . Only tests related to the change run before check-in; the rest run on a loop. Test mix, flake rules and results in numbers. `READ`
22. Microsoft, *Xbox Requirements tested in certification*. https://docs.xbox.com/publishing/certification/console-cert-tested-requirements . Public example of platform tests for stability, suspend and save compatibility. `PARTIAL`
23. John Micco, *Flaky Tests at Google and How We Mitigate Them*, 2016. https://testing.googleblog.com/2016/05/flaky-tests-at-google-and-how-we.html . Reruns and their cost at scale. `PARTIAL`
24. Cem Kaner, James Bach, Bret Pettichord, *Lessons Learned in Software Testing*, 2001. Standard work on oracles, severity and bug advocacy. `KNOWN`
25. Charles Schultz and Robert Bryant, *Game Testing: All in One*. Standard textbook on game test practice. `KNOWN`

26. Alexander Lucas, *The Automation Trap and How BioWare Engineers Quality*, GDC 2012. https://media.gdcvault.com/gdc2012/slides/Production%20Track/Lucas_Alexander_The_Automation_Trap.pdf . Three games' automated play tests that cost more than they found, and the two tools that paid off. `READ` (slides and notes)
27. Ben Hines, *TestMonkey: Automated Testing at Santa Monica Studio*, GDC 2023. https://media.gdcvault.com/gdc2023/Slides/Testmonkey+Automated+Testing_Hines_Ben.pdf . Launch, save and screenshot suites kept by less than half an engineer. `READ` (slides and notes)
28. Amy Phillips, *Tools to Reduce Open Bug Count at Media Molecule*, GDC 2018. https://media.gdcvault.com/gdc2018/presentations/Phillips_Amy_ToolsToReduce.pdf . Reports that fill themselves in, and replays as reproduction steps. `READ` (slides)
29. Jafar Soltani, *Adopting Continuous Delivery*, Rare, GDC 2018. https://gdcvault.com/play/1025318 . Small changes, always shippable, usual causes of flakes. `READ` (slides)
30. Chris Rios, *Testing with Building Blocks*, Bungie, GDC 2023. https://media.gdcvault.com/gdc2023/Slides/TestingWithBuildingBlocks_Rios_Christopher.pdf . A way to invent test cases by combining systems. `READ` (slides)
31. Chuck McFadden, *QA's 10 Commandments: What?! Only 10?*, Sony, GDC 2010. https://media.gdcvault.com/gdc10/slides/McFadden_QA_10_Commandments.pdf . Retest as hard as the first test, and never test a design you championed. `READ` (slides)
32. Philipp Wittershagen, *Creating and fine tuning the save system of Shadow Gambit*, Game Developer, 2023. https://www.gamedeveloper.com/programming/deep-dive-creating-and-fine-tuning-the-save-system-of-_shadow-gambit_ . What broke saves after a patch, and the build checks that caught it afterwards. `READ`
33. Ivan-Assen Ivanov, *A Pre-commit Checklist*, Game Developer, 2011. https://www.gamedeveloper.com/programming/opinion-a-pre-commit-checklist . Questions that show whether a bug was fixed or only hidden. `READ`
34. David Frampton, *Postmortem: The Blockheads*, 2013, https://www.gamedeveloper.com/business/postmortem-the-blockheads , and Kevin Bruner, *The Walking Dead* postmortem, 2013, https://www.gamedeveloper.com/design/classic-postmortem-telltale-games-the-walking-dead-2012 . Two shipped games that lost player saves. `PARTIAL` (the sections on saves)

READ 24, PARTIAL 8, KNOWN 2.
