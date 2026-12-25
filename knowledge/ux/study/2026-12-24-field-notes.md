# Interface field notes: what your own tests will not show you

**Status: tested, not in use.** Closed by the owner on 2026-12-25. Agents who read these notes did no better than agents who did not (`evaluation/EXAMS-3D.md`). Kept as a record; do not read before work.

## Do this first
1. **Write a press budget before the layout.** Rows: every action. Columns: pad, keys, phone, phone with large text. Count from where the last action left the selection to that action on a *different* thing. Count swipes, opening and closing. Write a target beside each row before you draw anything: on a phone, one tap for adjustments and two for the rest is reachable.
2. **Build the test that counts this before the art.** `faults.mjs` does it on the live page. It tries every pair, so its pad average runs higher: use it to compare versions and to find the worst action.
3. **Look at four pictures each round:** the busiest moment with your longest words, on a small laptop and a sideways phone; large text on the smallest phone; a calm moment on a television.

## Mistakes you will probably make

**You count presses only for the answer you suggest.** (unproven) Your test bot presses the lit button and reports one or two. Players also follow their own plans, which cost twice as much. Fix: test every action on every other thing. Check: the average per action, not one total.

**You hide everyday adjustments in a panel on phones.** It looks tidy, so no picture shows the extra press. Fix: put the pair, such as minus and plus, on the thing itself. Best is one row per thing: name and state left, buttons right, 44 px or more. A strip kept for alarm answers can hold them too. Not for actions that need a second choice or destroy something. On a pad each extra button is one more stop to cross, so count first. Check: one tap, even with your longest names. A layout that adapts by itself may hide these buttons when anything grows by ten pixels.

**At large text, the answer falls out of the pinned alarm.** Your large-text test looks for overlap and clipping; a button pushed below the fold passes both. Fix: keep the top alarm's answer as a real button in the pinned bar at every text size, not an arrow that jumps to it. Drop gauges and side alarms first. Check: at large text, with any panel open, answering needs no swipe.

**A new alarm sits beside the old alarm's button.** (unproven) You rightly hold a button still so a press cannot change meaning. Now the bar names one place and the button acts elsewhere. Fix: a held button names its own object. Check: raise a second alarm while one is held.

**Long words leave one letter alone on a line.** (unproven) `overflow-wrap: anywhere` passes every overflow test and looks broken. Fix: after layout, find words with under four letters on their first or last line. Add `<wbr>` only inside those, four letters or more from each end. Added to every word, it splits words that fitted.

**Your last fitting step is to cut.** (unproven) The layout tries smaller sizes, then lets an edge slice the last row. Fix: add a step that removes what is said twice, such as a label beside a clear icon. Then measure reserved heights again, or nothing moves.

## Before you stop
1. The press budget holds for any action on another thing.
2. It is also counted at large text on the smallest phone.
3. The top alarm is answered from every panel, without a swipe.
4. No word with one or two letters alone on a line.
5. No button sliced by an edge in the busiest moment.
