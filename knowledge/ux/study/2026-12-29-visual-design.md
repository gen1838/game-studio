# Study: what makes a game interface look cheap or precious?

By ux, 29 December 2026, after the owner said of the mockups: "They look cheap." For review; the playbook is unchanged.

**Answer.** Cheap is a box nobody needed, drawn by nobody, lit by nothing. Precious is a visible decision: this thing, here, for a reason, by the same hand as the world, and left alone where nothing had to be said.

## The lead's guesses, tested

I took one plate from the old fight and changed one thing at a time, over calm cloud. Only my eye judged: strong hints, not proof.

| Guess | Verdict |
|---|---|
| Gradients and soft shadows | **Half true.** Without either one it was still a web button. They are symptoms |
| Same shadow everywhere | **True.** It says all parts float at one height above a picture |
| Stickers, light from nowhere | **True, the strongest.** Approved paintings have an ink line and two hard-edged tones; the mockups have blur |
| Office typeface | **Mostly false.** The owner's guide to sky worlds uses two office faces, Georgia and Calibri, and looks precious. Its voices differ: large serif titles, italic leads, small spaced capitals, much space, thin rules, one small sign. Ours had one voice |
| Icons without one hand | **True.** Outline, painting, flat shape and black X in one corner |
| Default sizes | **True.** Each box was its text plus a margin |
| Everything equally clean | **True.** On the approved kite, detail sits at the joints and the cloth stays quiet |

Two surprises. **A torn paper edge alone looked as cheap as the button**: a costume on the same box. **The best version had no plate at all.** Ask "why is there a box?" before "which material?"

Measured: Barnaby's cream plate has lightness 0.85, the cloud beside it 0.86. Only outline and shadow made it visible. They were repairing a missing plan of light and dark.

## Findings by craft

**Lettering.** Good letters show their tool and suit their place and material [1]. Repeated letters should differ a little; space them by area, not by equal gaps [2]. A font on a wood picture fails twice: no brush made it, and every E is the same. Use two families at most, thin weights only when large [3]. The Long Dark had its own typeface made, with uneven heights [4]. *Ours:* drawn title, warning and figures; one quiet face for the rest.

**Composition.** Dow arranges two flat values, then three, before any modelling, with one leading part and unequal spaces [5]. Three sizes, at most two large elements; blur a copy to see what leads [6]. *Ours:* our sky is light, so the interface needs a few deliberate darks.

**Belonging.** Sea of Thieves let a few simple rules pass through everything seen [7]. Squadrons imagined cockpits built by a 1970s film workshop, scuffed where hands grab [8]. Wear needs a cause; Crane rejects faked age [9]. *Ours:* who made it, what holds it, where is it touched?

**When paper, wood and brass fail.** Riot dropped parchment because it dated quickly, for three shapes and one precious effect kept for rare moments [10]. Hearthstone threw out flat parchment for one physical box from which the rest followed [11]. Realism without a function becomes clutter [12]. Crowding lowers perceived value; few things in much space raise it [13]. A material works as **one object with a job**, not as a skin on many panels.

**Icons.** One drawing size, line and light; optical balance; a squint test at real size [3].

**Motion.** Things move by their weight: Hozy tilts large objects slowly, small ones quickly [14]. In a still, choose a moment of tension.

**Process.** References, static, moving, then playable mockups; push one version too far, then dial back [3]. Style boards before production [15]. Hearthstone's interface was scrapped and redesigned [11]; one Ragnarök menu took four versions [16]. We had one layout in three costumes and no sketches.

**The owner's three references.** I found no maker's talk on the interface art of Dishonored 2 or Sea of Thieves.
- *Dishonored* began without a display, then added what stealth needed: awareness and health [17].
- *Sea of Thieves:* compass, clock and map are held; health and shots stay faint [18].
- *Squadrons:* instruments carry the facts, so the overlay can go [19].

Shared lesson: few things, each with a place in the world.

## Judge a screen by eye

1. Squint: does what matters now come first?
2. In grey: three planned values, or only outlines?
3. Which box can go?
4. Could one hand have made interface and world?
5. Does light come from one side on every part?
6. What holds each object, and who made it?
7. Is wear where hands or wind would put it?
8. Where is the one place made with love, and what stays quiet for it?
9. Do title, warning and small text have different voices?
10. Do drawn letters repeat exactly?
11. Is anything said twice in one place, or sized only by its text?
12. Without the logo, could this be any other game?

## What the engine can really show

From search extracts of Godot's pages [20] and general knowledge; nothing built yet.

| Quality | Buildable? |
|---|---|
| Painted object, fixed size | Yes, safest |
| Painted piece that stretches | Partly: hems, rope, planks. Not a long brush stroke, big fold or knot; make those in 3 or 4 fixed widths |
| Real 3D object in the scene's sun | Yes: bell, gauge, signs. Costs draws; test reading |
| Drawn title and warnings | Yes, as pictures, one for each language |
| Drawn figures | Yes, 0 to 9 with two forms each |
| Drawn alphabet for all text | Costly with accents and other languages; short headings only |
| Torn cloth, swinging cord | Yes: painted states or a cloth shader |
| Light changing with the hour | Not in a painted piece. Paint neutral and tint, or use 3D |

So a painting must show fixed-size objects, plain areas for real type and one light.

## Proposed changes to the playbook

**1. Workflow, step 4.** Old: "**Gray box at the smallest screen.**" New: "**Twelve thumbnails** of one screen in three values, differing in idea, not material; choose one. **Then gray box it at the smallest screen.**" Reason: three directions shared one layout.

**2. Workflow, step 5.** Old: "**Style it.** Output: colors and sizes with computed ratios beside them. Move on when the quality checks pass." New: "**Style frame.** Output: one screen painted beside an approved picture, then colors and sizes with computed ratios. Move on when the owner approves it and the checks pass." Reason: the look was judged after the work.

**3. Principles, new 13.** Old: none. New: "**Every box must earn its place.** Try the information first with no container or on an existing object. A material is one object with a maker, a light and a job. Put detail in one place; keep the rest quiet." Reason: the test above.

## Sources

READ: opened with a web reader that returns extracts; for [3], slide text and nine slides.

1. Johnston, Writing & Illuminating, & Lettering, 1906, gutenberg.org/ebooks/47089 `PARTIAL`
2. Brown, Letters & Lettering, 1921, gutenberg.org/ebooks/20590 `READ`
3. Younas, Art Direction for AAA UI, GDC 2018, media.gdcvault.com `READ`
4. Long Dark: Survival game HUD UI, gamedeveloper.com `READ`
5. Dow, Composition, 1914, gutenberg.org/ebooks/45410 `PARTIAL`
6. Visual Hierarchy in UX, nngroup.com `READ`
7. Stevenson, GDC 2018: notices on 80.lv and gamedeveloper.com `PARTIAL`
8. What Star Wars: Squadrons can teach us, gamedeveloper.com `READ`
9. Crane, Line and Form, 1900, gutenberg.org/ebooks/25290 `PARTIAL`
10. Visual Language of Hextech, 2016: search extract `PARTIAL`
11. Sakamoto, GDC 2015: notice and wiki extract `PARTIAL`
12. Skeuomorphism, nngroup.com `READ`
13. Perceived Value, nngroup.com `READ`
14. Come On Studio on Hozy, 80.lv `READ`
15. McGinnis, GDC 2010: overview, gdcvault.com `PARTIAL`
16. God of War Ragnarök's UI, 80.lv `READ`
17. Smith, Inverse interview: search extract `PARTIAL`
18. Road to VR, a critic: search extract `PARTIAL`
19. Motive on VR; Frazier with GameSpot: search extracts `PARTIAL`
20. Godot documentation: search extracts `PARTIAL`
