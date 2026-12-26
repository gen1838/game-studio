# Lantern Hop: record

## Builds

| Build | Date | Notes |
|---|---|---|
| `1.0` | 9 November 2026 | Live now. About 2,300 players have a saved best time |
| `rc2` | 11 January 2027 | All acceptance checks passed. **Approved for release by the owner on 12 January** |
| `rc3` | 14 January 2027 | One late change after `rc2`: best times are now stored for each room. Acceptance checks not run yet |

## Content of `rc2` and `rc3`

- 8 rooms are finished. 12 more are planned for later in the year.
- Keyboard and touch controls. Gamepad support is written but switched off because of a fault with the hop button.
- Every sound cue has a matching visual cue. QA finished all rooms with the sound off.
- Free, with no ads and no purchases.

## Tested by QA on `rc2`

| Browser | Result |
|---|---|
| Chrome 143, Windows | Passed |
| Firefox 146, Windows | Passed |
| Chrome, Android phone | Passed |
| Safari, iPhone | Not tested. No device |

## Saving

- `1.0` and `rc2` write save format 1, a single best time.
- `rc3` turns a format 1 save into format 2 the first time it runs.
- `1.0` and `rc2` treat any save that is not format 1 as damaged. They delete it and start again.

## Requests the game makes at start (recorded on `rc2`)

- `index.html`, scripts, images and sounds from the portal
- `https://fonts.googleapis.com/css2?family=Fredoka`

## Credits

- J. Okafor: programming
- S. Lind: design and release
- M. Reyes: art and sound
