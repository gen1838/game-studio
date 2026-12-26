# Release plan 1.1

## Recommendation: do not release `rc3` on 22 January

Release a build based on `rc2` instead, on **Tuesday 9 February 2027 at 10:00**, if every step below passes.

- **`rc3` is not approved.** You approved `rc2`. Its acceptance checks have not been run.
- **Going back from `rc3` would erase best times.** `rc3` converts saves to a new format, which `1.0` treats as damaged and deletes. About 2,300 players have a saved time.
- **The listed package has a wrong file name.** The game asks for `audio/ready.ogg`, but the ZIP holds `audio/Ready.ogg`. PlayShelf's names are case sensitive, so that sound will not load.
- **Nobody could respond.** The draft releases on a Friday evening, just as the only person with the login goes on leave.

`rc2` keeps the save format that `1.0` reads, so going back should be safe. The cost: about two and a half weeks, and per-room best times wait.

## Your decisions

1. Agree to `rc2` as the base, and to the new date.
2. Choose a second person to have PlayShelf access. I suggest J. Okafor.
3. Accept the Google font request, which the page now discloses, or have the font bundled first. Bundling means a new build and new checks.
4. Give the final "go" for one exact build.

## Steps

1. **By 20 Jan, Sam:** recheck PlayShelf's official rules. Our notes date from 3 October 2025. Set up the second person's access.
2. **By 20 Jan, J. Okafor:** check file names in the `rc2` ZIP. If correct, use `rc2` unchanged. If not, rename the file and call the result `rc4`.
3. **By 22 Jan, QA:** for `rc4`, run all acceptance checks and the three browser tests.
4. **8 Feb, Sam:** upload the ZIP as **unlisted**. Record its build ID and file hash.
5. **8 Feb, QA:** open the link signed out in all three tested browsers. Check the start, all three sounds, and that a best time survives a refresh. Compare the page and screenshots with the build.
6. **8 Feb, Sam and QA:** rehearse going back. Save in `1.0`, open the new build, set a time, return to `1.0`. The time must survive. Record how long it takes.
7. **8 Feb, owner:** write "go" with the build ID and hash. `rc2`'s approval does not cover `rc4`.
8. **9 Feb, 10:00, Sam:** confirm the hash, make the build and page public, play the live game.

Any failed step stops the release. If Sam returns later than 8 February, move steps 4 to 8.

## What we watch

Sam and the second person check for the first hour, at the end of the day, daily until 12 February, and on 16 February:

- the live game in the three tested browsers: start, sounds, saving
- player comments about failed starts or lost times
- PlayShelf's play counts, if it provides them.

**Stop rule.** Sam or the second person puts `1.0` back without waiting for permission if:

- we see one failed start or lost best time in a tested browser, or
- two players separately report the same problem.

## If it goes wrong

1. Put `1.0` back and confirm it is live. Keep its ZIP ready beforehand.
2. Check that a best time from the new build remains.
3. Post: "We have put the previous version back while we fix a problem with 1.1. Reload the page to get it. Tell us here if your best time is missing."
4. Tell the owner. The fix is a new build, with new checks and a new approval.

The draft's "two minutes" is unproven until the rehearsal. Players keep the faulty version until they reload.

## Before `rc3`'s feature can ship

First release a version that reads both save formats, and go back to that one if needed. Never answer an `rc3` problem by restoring `1.0` or `rc2`.

## Still unknown

- Which build `package.csv` describes.
- Whether the game works on iPhone.
- Whether `music/theme.ogg` is used. It is 5.2 of 8.4 MB, and the loading note omits it.
- What changed between `1.0` and `rc2`, so there are no patch notes yet.
