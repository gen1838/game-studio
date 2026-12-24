# Platform rules, checked 24 December 2026

**Do not act on this table alone.** Rules change without notice. Open the official link, confirm the line, and write a new date before submitting. "Opened" means that the page itself was read. "Extract" means a search result quoting the page, so confirm it first. Numbers in brackets refer to `../references.md`.

## Browser: itch.io, GitHub Pages, portals

| Rule | Official page | How checked |
|---|---|---|
| itch.io HTML5 ZIP must include `index.html`. File names are case sensitive | https://itch.io/docs/creators/html5 [24] | Extract |
| itch.io default limits after unzipping: 1,000 files, 240 characters a path, 500 MB in total, 200 MB a file. Support can raise them | Same page | Extract |
| itch.io asks for generative AI output to be declared on the edit page. Pathfinding and procedural levels do not count | https://itch.io/docs/creators/quality-guidelines [24] | Extract |
| butler: `butler push folder user/game:channel --userversion 1.2.0`. After the first push, a person ticks "playable in browser". `push-preview` lists what would change | [25] | Opened |
| GitHub Pages: site up to 1 GB, soft limit of 100 GB traffic a month. Not for running an online business or shop | [26] | Opened |
| CrazyGames and Poki size limits, ads and exclusivity | Their own developer pages | Not confirmed. Third party guides disagreed, so read the source |

## Steam

| Rule | Official page | How checked |
|---|---|---|
| Fee of USD 100 a product. Not refundable, but recouped after USD 1,000 adjusted gross revenue | https://partner.steamgames.com/doc/gettingstarted/appfee [29] | Opened |
| Waiting period between paying and releasing | https://partner.steamgames.com/steamdirect | Opened. 21 days after paying the fee. Identity and tax checks can take 15 to 30 days, so plan for 30 |
| Coming Soon page public for at least two weeks before release. A person presses the release button; nothing goes live by itself | https://partner.steamgames.com/doc/store/coming_soon and `/store/releasing` [5] | Opened |
| Page reviewed first, then the build. Usually 3 to 5 business days each. Submit at least 7 before you need it, and more in late 2026: press reports longer queues | https://partner.steamgames.com/doc/store/review_process [2] | Opened |
| Every listed feature, platform and language is checked in the build. Captions and subtitles are different claims. Cloud saves are tried on two computers. Launch the build through Steam yourself within the 7 days before submitting | Same page | Opened |
| At least five screenshots and at least one trailer marked as gameplay | Same page | Opened |
| Base capsules: art, name and official subtitle only. Short-lived text goes in an Artwork Override, up to 14 days | https://partner.steamgames.com/doc/store/assets/rules [4] | Opened |
| No prices, dates, links or fake Steam buttons in the description. No request for reviews inside the game | `/store/page/description` [3], `/store/reviews` [40] | Opened |
| **Next Fest, February 2027: cancelled.** Next is 14 to 21 June 2027. Register by 25 April; demo and page ready by 10 May for the press preview; everything in review by 24 May. The game must release after the fest. Each game takes part once | https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027 [16][42] | Opened |
| No discount for 30 days after release, a price rise or another discount. Launch discount: 7 to 14 days, 10 to 40%, set before release. The four seasonal sales ignore the wait after another discount, but not the waits after release or a price rise. Changing the price in any currency counts | https://partner.steamgames.com/doc/marketing/discounts [28] | Opened |
| AI: declare content made with AI that ships and that players see or hear, such as art, sound, story and translation. Live-generated content also needs its safeguards described. Efficiency tools behind the scenes are not the focus | https://partner.steamgames.com/doc/gettingstarted/contentsurvey [27] | Opened |
| The default branch is set live by hand. For a released game this needs a code from a phone or authenticator, so that person must be free on the day. Recent builds stay in the list to be set live, but the page does not describe rollback: rehearse it | https://partner.steamgames.com/doc/store/application/builds [30] | Opened |

## Google Play and Android

| Rule | Official page | How checked |
|---|---|---|
| Personal accounts created after 13 November 2023: closed test with at least 12 testers opted in for 14 days in a row before asking for production access | https://support.google.com/googleplay/android-developer/answer/14151465 [23] | Extract |
| Data safety form required even if the app collects nothing. Third party code counts | https://support.google.com/googleplay/android-developer/answer/10787469 | Extract |
| Content rating questionnaire required, and again when content changes | https://support.google.com/googleplay/android-developer/answer/9898843 [31] | Extract |
| Visibility may drop above 1.09% user-perceived crashes or 0.47% ANRs overall, or 8% on one phone model. Memory limits begin to count from 15 February 2027 | [14] | Opened |
| Staged rollout does not rise by itself. A halt leaves existing users on the version they have | https://support.google.com/googleplay/android-developer/answer/6346149 | Extract |
| Developer verification: began 30 September 2026 in Brazil, Indonesia, Singapore and Thailand for participating stores. Wider in 2027. Limited accounts can share with up to 50 devices | [22] | Opened |

## Apple App Store

| Rule | Official page | How checked |
|---|---|---|
| The app must offer more than a repackaged website (4.2). HTML5 mini games are allowed under conditions (4.7) | [1] | Opened |
| Screenshots show the app in use. Name up to 30 characters. Say if shown items cost extra | [1] | Opened |
| Privacy policy link in the store and in the app. Loot box odds shown before purchase | [1] | Opened |
| Tracking players across other companies' apps needs their permission, and the app may not reward or demand it | [20] | Opened |
| Kids Category: no third party analytics or ads except in narrow cases | [1] | Opened |
| Build with Xcode 26 and a version 26 SDK (since 28 April 2026). Updated age rating answers (since 31 January 2026). Trader status needed in the EU | [19] | Opened |
| Phased update: 1, 2, 5, 10, 20, 50, 100% over 7 days. Pauses up to 30 days in total. Anyone can still update by hand | [6] | Opened |
| TestFlight: 100 internal and 10,000 external testers. The first external build is reviewed | [21] | Opened |

## Law that follows the player

These need advice from a qualified person. The agent only raises them.

- **Children.** Changes to the US COPPA rule applied to most operators from 22 April 2026. Ask early if under-13s are an audience. https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule (extract)
- **Storage and tracking.** UK guidance reported as final in April 2026 covers local storage as well as cookies. EU rules are national and differ. https://ico.org.uk/ (law firm summaries)
- **Reviews.** US rule against fake and undisclosed insider reviews, since 21 October 2024 [12] (extract).
- **Fonts and other remote files.** They reveal the visitor's IP address to another company [18].

## How to refresh this file

1. Open each official link. Do not rely on blogs, sellers of "12 testers", or this file.
2. Copy the rule in your own words. Change the date and "how checked".
3. If two official pages disagree, record both, plan for the stricter, and ask the owner to contact the platform.
4. Put the refreshed copy in `study/` for the owner to approve.
