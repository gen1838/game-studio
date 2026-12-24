# QA references

Read on 2026-12-24. Several first choice sites could not be opened from this session, so some talks are known only through notes or search excerpts and are labelled PARTIAL.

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
19. Mike Ambinder, *Valve's Approach to Playtesting*, GDC 2009. https://gdcvault.com/play/1566 . Designs as hypotheses, playtests as experiments, observation first. Search excerpts and slide summaries only. `PARTIAL`
20. Games User Research, *How many players do I need for a playtest?* https://gamesuserresearch.com/how-many-players-do-i-need-for-a-playtest/ . Counts by goal: small for problems, about 100 for measurement. `PARTIAL`
21. Robert Masella, *Automated Testing of Gameplay Features in Sea of Thieves*, GDC 2019. https://gdcvault.com/play/1026366 . Running a core set before check-in. `PARTIAL`
22. Microsoft, *Xbox Requirements tested in certification*. https://docs.xbox.com/publishing/certification/console-cert-tested-requirements . Public example of platform tests for stability, suspend and save compatibility. `PARTIAL`
23. John Micco, *Flaky Tests at Google and How We Mitigate Them*, 2016. https://testing.googleblog.com/2016/05/flaky-tests-at-google-and-how-we.html . Reruns and their cost at scale. `PARTIAL`
24. Cem Kaner, James Bach, Bret Pettichord, *Lessons Learned in Software Testing*, 2001. Standard work on oracles, severity and bug advocacy. `KNOWN`
25. Charles Schultz and Robert Bryant, *Game Testing: All in One*. Standard textbook on game test practice. `KNOWN`

READ 13, PARTIAL 10, KNOWN 2.
