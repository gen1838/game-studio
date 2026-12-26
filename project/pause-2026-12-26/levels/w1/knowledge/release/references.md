# Release references

Read on 2026-12-24. Unity, Steamworks, Riot and Google SRE pages could not be opened from this session and are labelled PARTIAL.

1. Godot contributors, *The profiler*. https://docs.godotengine.org/en/stable/tutorials/scripting/debug/the_profiler.html . Inclusive and self time, finding a spike frame, and the cost of profiling itself. `READ`
2. Godot contributors, *General optimization tips*. https://docs.godotengine.org/en/stable/tutorials/performance/general_optimization.html . Profile, fix the largest bottleneck, measure again; three kinds of slowness. `READ`
3. Google, *Android vitals for games*. https://developer.android.com/games/optimize/vitals . Store thresholds for crashes and freezes. `READ`
4. Google, *Slow sessions*. https://developer.android.com/topic/performance/issues/slow-session . A definition of a slow play session with a worked example. `READ`
5. Google, *Android Frame Pacing library*. https://developer.android.com/games/sdk/frame-pacing . How uneven frame delivery causes stutter at a good average. `READ`
6. Google, *Android Thermal API*. https://developer.android.com/games/optimize/adpf/thermal . Heat limits, headroom and how often to poll. `READ`
7. Google, *Perfetto: frame timeline*. https://github.com/google/perfetto/blob/main/docs/data-sources/frametimeline.md . Jank as the gap between expected and actual presentation; smooth can still mean delayed. `READ`
8. Chromium, *Addressing performance regressions* and *Bisecting performance regressions*. https://chromium.googlesource.com/chromium/src/+/main/docs/speed/addressing_performance_regressions.md . Noise, repeated runs, bisection, and fix, revert or justify. `READ`
9. Chromium, *Properties of a good top level metric*. https://chromium.googlesource.com/chromium/src/+/main/docs/speed/good_toplevel_metrics.md . Good metrics are representative, stable, interpretable and elastic. `READ`
10. Unity, *Performance Testing Package documentation* (public mirror). https://github.com/needle-mirror/com.unity.test-framework.performance . Fixed quality level, sync off where possible, recorded configuration. `READ`
11. Microsoft, *Code-with-Engineering Playbook: CI/CD*. https://github.com/microsoft/code-with-engineering-playbook/blob/main/docs/CI-CD/README.md . Keep main shippable, validate candidates, repeatable rollback. `READ`
12. Microsoft, *Code-with-Engineering Playbook: smoke testing*. https://github.com/microsoft/code-with-engineering-playbook/blob/main/docs/automated-testing/smoke-testing/README.md . Shallow gate on the critical path. `READ`
13. Open Source Security Foundation, *SLSA v1.0 security levels*, 2023. https://slsa.dev/spec/v1.0/levels . What a build must record about its origin, level by level. `READ`
14. Tom Preston-Werner, *Semantic Versioning 2.0.0*. https://semver.org . A released version must not be modified. `READ`
15. Olivier Lacan and others, *Keep a Changelog 1.1.0*. https://keepachangelog.com/en/1.1.0/ . Changelogs for people, with withdrawn versions marked. `READ`
16. itch.io, *butler: pushing builds*. https://github.com/itchio/butler/blob/master/docs/pushing.md . Preview, dry run, channels, and the fact that upload means live. `READ`
17. OpenTTD, *Releasing OpenTTD*. https://github.com/OpenTTD/OpenTTD/blob/master/docs/releasing_openttd.md . A shipped game's actual release checklist, from branch to Steam. `READ`
18. MDN, *Performance budgets* and *PerformanceLongTaskTiming*. https://developer.mozilla.org/en-US/docs/Web/Performance/Guides/Performance_budgets . Warning and error levels to stop regressions; long tasks of 50 ms or more. `READ`
19. Intel, *PresentMon console application*. https://github.com/GameTechDev/PresentMon . Column meanings for frame presentation and display; only the options and column tables were consulted. `PARTIAL`
20. Unity, *Best practices for profiling game performance*. https://unity.com/how-to/best-practices-for-profiling-game-performance . Milliseconds over FPS; about 65% of the budget on mobile. Search excerpts. `PARTIAL`
21. Riot Games, *Legends of Runeterra CI/CD pipeline*. https://www.riotgames.com/en/news/legends-runeterra-cicd-pipeline . A quick build for iteration and a full one for merge readiness. Search excerpts. `PARTIAL`
22. Valve, *Steamworks: uploading, branches and updates*. https://partner.steamgames.com/doc/store/application/branches . Test on a private branch, set live by hand, go back by setting an earlier build live. Search excerpts. `PARTIAL`
23. Google, *Site Reliability Engineering, chapter 8: Release Engineering*, 2016. https://sre.google/sre-book/release-engineering/ . Same revision gives the same build; fixes are picked onto a release branch. Search excerpts. `PARTIAL`
24. Amazon, *Ensuring rollback safety during deployments*, Builders' Library. Two step format changes so old and new versions can read each other's data. `KNOWN`
25. Various studios, *Automated Testing Roundtables*, GDC 2021, attendee notes. https://github.com/Kadino/gdconf_notes/blob/main/gdc2021.md . Last known good values with a hard limit and trend alerts; heat adds noise. `PARTIAL`

READ 18, PARTIAL 6, KNOWN 1.
