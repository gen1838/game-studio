# Kitewake: plan for the first playable

**Status: waiting for the owner's approval. Nothing is built yet.** Written 2026-12-25 by the studio lead.

**Promise to the player.** You fly a small kite of cloth and wood between floating islands, and win fights by reading the wind and the other pilot.

| | |
|---|---|
| Engine | Godot 4.8, free, MIT licence. Code in GDScript |
| Sold on | Steam, for Windows first. Linux and Steam Deck later |
| Controls | Gamepad and keyboard with mouse |
| Setting | `evaluation/exams-3d/WORLD.md` |

## The question the first playable answers

**Is flying the kite fun by itself, and can a new player see an attack coming and dodge it?**

If flying is not fun with no enemy in the sky, more content will not save it. So flying comes first, alone.

## Steps

The owner plays at the end of steps 1 and 2 and decides whether to go on.

| Step | What is made | Done when |
|---|---|---|
| 0. Set up | A `kitewake/` folder, a Godot build, automatic checks, and write access to that folder for the roles that need it | One command makes a Windows file, and the checks fail when a planted fault is put in |
| 1. First flight | One kite, three islands, one column of warm air, one cloud bank. Dive, climb, stall, recover, land. Plain shapes | The owner flies for ten minutes and says whether they want to go on flying. Speed is measured on the owner's computer |
| 2. First fight | One enemy pilot who warns before shooting. Win, lose and try again | A new player can say why they were hit, and dodging clearly pays |
| 3. Decide | Go on, change or stop | The owner decides, with what was learned written down |

Each step is split into tickets of 60 minutes at most, with two repair rounds each. Another role checks every ticket.

## What we already know from the test

- Dodging a fair warning paid too little in all six pilot designs: they earned 0 to 2.8 of 6 points for it. Tune this first in step 2.
- An arrow that shows where a shot is flying is read as "turn this way". Do not use one.
- Rock in front of rock is nearly invisible at speed. Every island needs a light edge or haze behind it.
- Ready to start from: flight rules and simulated players (`evaluation/exams-3d/npc/fixtures/`). They are JavaScript, so the rules carry over and the code is rewritten.

## Left out for now

| Left out | Why |
|---|---|
| Grapple, wingman, several enemies | One fight has to work first |
| Harbour, repairs, trade, story | They only matter if flying is fun |
| Finished art and music | Plain shapes answer the question for less |
| Phones and consoles | Steam first |

## What was checked on 2026-12-25

- Godot 4.8 ran in the cloud workspace, took a picture of a small 3D scene, and made a Windows file (104 MB) and a Linux file. The Linux file ran. **The Windows file has not been started on a Windows computer.**
- Pictures work from an exported build with the Compatibility renderer. The editor itself crashed when it tried to open a window here, so pictures must come from exports.
- The workspace has no graphics card. It cannot show how smoothly the game runs or how it feels. Only a real computer can.
- Source of the engine: package `godot_4_8` and `godot_4_8-export-templates-bin` from
  https://releases.nixos.org/nixos/unstable/nixos-27.05pre1143916.23bf3288d87f/nixexprs.tar.xz

## Steam

Nothing here is needed before step 3, and nothing is paid or published without the owner.

- USD 100 for each game. It comes back after USD 1,000 of sales. [Fee](https://partner.steamgames.com/doc/gettingstarted/appfee)
- 21 days between paying and release, up to 30 days for tax checks, and at least two weeks with a public "coming soon" page. [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding)
- Art, sound and text made with AI tools and shipped in the game must be declared to Valve before its review. [Content survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)

## Needed from the owner

1. A yes to this plan.
2. A computer to play on, Windows if possible, and about ten minutes at the end of steps 1 and 2. A gamepad helps.

One Dash stays as it is.
