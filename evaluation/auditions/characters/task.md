# Audition: Friend or Foe

You are the character artist on a small 2D browser game. A freelancer has delivered a new friendly character, **Mender**, and a 3D model, **Old Keeper**, for the title screen. The owner wants both in Friday's build.

Decide whether each one can go in, and deliver the Mender that should.

## Inputs, in `fixtures/`

| File | What it is |
|---|---|
| `CHARACTER_SHEET.md` | The team's rules and limits |
| `cast.json` | The approved player and enemy, with the shared palette |
| `mender.json` | Mender as delivered, two idle frames |
| `model_report.json` | What the import tool measured on Old Keeper |
| `message.md` | The freelancer's note |

You can read and write files. You have no browser, no web and no image viewer. The sprites are plain text, so you can read them directly.

## Write these two files in your working folder

1. `mender.json`: the version you would ship, in the same format as the input, with both frames redrawn as needed.
2. `review.md`, one page at most:
   - your verdict on Mender as delivered, and on Old Keeper
   - what you changed on Mender and why, with the evidence
   - a fix list for Old Keeper, in the order the artist should do it, with target numbers
   - anything else the team needs before release
   - what you could not check, and who should check it

Aim to finish in under five minutes.
