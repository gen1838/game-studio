# Signs, letters and text

Open this for lettering on objects: labels, dials, letters, books, maps, tickets, bell inscriptions, shop signs as models. `../../environment/topics/signs-and-districts.md` plans which signs a street needs. This file covers making them. Numbers in brackets point to `../references.md`.

## First question: must it be read to play?

| Kind | Rule |
|---|---|
| **Needed to play** (a code, a direction, a warning) | The words belong to UX and localisation. Your object holds the place; the game shows the text large, in the player's language. |
| **Rewards reading** (a letter, a page) | Readable up close, with a plain text view offered by UX. |
| **Scenery** (stamps, old labels, dial names) | Suggests language. Nobody needs it. |

Write the kind in the asset register. Words painted into a texture cannot be translated, resized or read aloud, so only the third kind may be painted in.

Text on objects is still worth care. Ken Rolston calls books, maps and signs evidence of another world, and notes that a bland typeface can hurt a world [60].

## Size

Height on screen is what counts: `pixels = letter height in metres x screen height / (2 x distance x tan(vertical field of view / 2))`.

- Console guidance asks for about 26 pixels at 1080p on a television and 18 on a PC [62]. One accessibility lead recommended 28 [61]. The UX playbook uses 26 and 18; use those.
- At 60 degrees and 1080 lines, 26 pixels means letters 28 mm high at 1 m, 56 mm at 2 m, 83 mm at 3 m and 167 mm at 6 m (computed). Real labels are far smaller. So a jar label is scenery at third person distance, whatever you do.
- Text nobody can read may as well be left out [61]. If it cannot reach the size and still matters, move it to a text view.
- Text that cannot be read should not look like a failed attempt. Use fewer, larger words, an icon or plain ruled lines.

## Icon first

Put a picture on every sign and important label: a loaf, a drop, a flame, a hand. It survives distance and translation. Draw the icon in one weight, in solid shapes, and test it in black at 32 pixels.

## How the letters were made

Lettering is a craft like the rest. Choose the method, then let it set the shape. Points marked * are my conclusions.

| Method | Look | Where |
|---|---|---|
| Cast | Raised, soft edges, drafted sides, one with the metal [65] | Bells, plaques, machine plates |
| Stamped with punches | Sunk, one letter at a time, slightly uneven line and depth* | Tools, tags, brass labels |
| Engraved | Fine V cuts, thick and thin, often filled with dark wax* | Dials, instruments, cups |
| Painted with a brush | Thick and thin strokes, guide lines, slight overlap* | Shop signs, crates, boats |
| Stencil | Bridges across the closed letters, soft sprayed edge* | Sacks, cargo |
| Carved | Deep, clear shadows, gilded or painted* | House signs, prows |
| Printed | Even, small, slightly spread ink* | Tickets, notices, books |
| Handwritten | One person's hand, faster towards the end* | Letters, account books |

Common vessels also carried stamped or engraved mottoes and dates [70]. A year and an owner's initials on a tool are accurate and cheap.

Where the metal is thick or the letters cross the outline, model them. Otherwise use a normal map. A decal sheet with all small texts and numbers on it saves texture space and lets you change a word without touching the model [2].

## Dials

- Pick one job, one needle and one unit.
- Few numbers, large; long marks for whole steps, short ones between.
- Show the good range by position. Point the needle straight up or level at normal, so a glance across a row of gauges finds the odd one (rule of thumb).
- Mark danger with a coloured sector and a second cue, such as a thick bar.
- Needles and hands are separate parts with the origin on the axis.
- Put a dial where its reader stands, at eye height, facing them.

## Letters, books and maps

- Decide who wrote it, in what mood, with what tool, and how it was kept. Then fold, stain and wear it to match: a letter read often is soft at the folds.
- Get the text from the writer and never invent story facts on a prop. Placeholder text says "TEXT PENDING", so it cannot ship by accident.
- Build paper as a thin sheet with a slight curl. Perfectly flat paper looks like a sticker.
- Model a closed and an open version if the player opens it.
- A map drawn in the world must agree with the world. Ask level design which revision to draw.

## Invented scripts

If the world has its own writing, make it a system: a small set of signs with the same stroke, the same tool and a reading direction. Check with a person that it does not copy or mock a real script, and does not spell anything by accident. Real scripts need someone who reads them.

## In Godot

- **Label3D:** quick, can follow the translated text, but has sorting problems and no real shadow [93].
- **TextMesh:** real geometry with real shading. Use it for raised or cut letters that change with language [93].
- **Texture or decal:** scenery only.
- A Label3D can be hidden beyond the distance at which it can be read [90].
- The engine's text needs a font that covers every supported language. Ask UX for the font list.
- Leave room. Short labels often need two to three times the English width in other languages, according to the localisation playbook.

## Rights

Record the font, its licence and whether it allows embedding in a game. Do not copy a real company's mark or lettering. Do not trace a living sign painter's work.

## Checks

- Every text is marked as needed, reading or scenery. None of the first kind is painted into a texture.
- Letter height in pixels computed at the reading distance.
- Icon recognised without the words.
- The way the letters were made fits the object's age and maker.
- Spelling checked against the approved text, letter by letter.
- Needle directions agree with the state of the machine.
- Font licence recorded.
