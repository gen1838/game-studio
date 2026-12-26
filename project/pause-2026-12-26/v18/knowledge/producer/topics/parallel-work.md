# Parallel work and shared files

Read this when two or more tickets might run at the same time.

## Why it goes wrong

Scenes, levels, atlases, spreadsheets and generated data often cannot be merged line by line. Two people can each do good work and still lose one of the results. The Git LFS team put it plainly when they designed locking: the point is to stop *unintended* parallel edits of files that cannot be merged, and one line of edits per file is the safe pattern [10].

The obvious conflict is two tickets naming the same scene. The ones that hurt are hidden:

- **Tools that write back.** Light baking, atlas packing, localisation export, level converters and formatters may rewrite files nobody listed.
- **Shared single files.** The main page, one style sheet, the build script, an input map, a central tuning file.
- **Shared meaning.** Two tickets touch different files but both assume the same number, event name or position. Nothing collides on disk, yet the result is wrong.
- **Identity clashes.** Two people create assets with the same name or ID.

## The scan

Do this before any ticket starts.

1. For each ticket, write the files it *reads*, the files it *writes by hand* and the files its *tools write*.
2. Open the description of every tool named in a ticket. If its outputs are unknown, find out before starting.
3. Compare the write lists in pairs. Any shared path is a conflict.
4. Compare one ticket's writes with another's reads. That is a dependency: the reader goes second.
5. Compare the numbers and names each ticket assumes. If two tickets set the same one, give it one home and one owner.

With five tickets there are only ten pairs. Check them all.

## Choosing a fix, best first

1. **Split the file.** Separate layout, lighting and logic so each worker owns one. Unreal's One File Per Actor does this at engine level, storing placed actors outside the level file [23]. Godot recommends scenes that hold everything they need and know little about their surroundings [11].
2. **Give the file one owner.** Others hand over data or a request; the owner makes every edit.
3. **Sequence.** One finishes, is checked and lands. The next starts from that version. Say which goes first and why: usually the one whose output the other needs.
4. **Hold a lock.** Reserve the path when work begins and release it once the change has landed. Agree how to break a stale lock, and tell the previous holder [10].
5. **Merge tools, last.** Unity's Smart Merge can combine scene and prefab files, but still hands unresolved conflicts to a person, and its documentation notes that teams using exclusive checkout do not need it for those files [22].

"Be careful" and "tell each other" are not fixes.

## Sequencing rules

- Decisions before the work that uses them. Layout before lighting. Rules before level distances. State before the interface that displays it.
- Put the riskiest item early in the chain, not at the end.
- Rerun generated steps after the last upstream change, never before.
- Add the longest chain, not just the total. The total tells you whether the budget fits; the chain tells you the earliest finish.
- One worker with two tickets is a sequence too. Try both orders: starting the ticket that others wait for usually finishes sooner.
- Check the combined build after each landing. Two passing tickets do not prove a passing game.

## Worked example

Three tickets: level layout (60 minutes, writes the cave scene), a new enemy (50 minutes, writes the enemy file and reads its spawn point from the cave scene), and a sprite pass (30 minutes, runs the atlas packer).

- Layout and enemy: the enemy reads what layout writes, so layout goes first.
- Sprite pass: its description says "art only", but the packer also rewrites sprite positions inside every scene. It therefore writes the cave scene and conflicts with layout.
- Order: layout, then the enemy and the sprite pass together. Total work is 140 minutes. The longest chain is 60 + 50 = 110 minutes before testing.

Had all three started together, the plan would have shown 60 minutes and delivered a lost layout.

## In this studio

`node studio/studio.mjs start` refuses a second ticket with an overlapping reserved scope, and `build` stops if a game file changed outside a reserved scope. That catches only what tickets declare. If a tool writes a file, that file belongs in `edit_scope`. For a browser game, look hardest at `game/index.html`, `game/style.css`, `game/build.mjs`, `game/rules/` and any level data.

Numbers in brackets refer to `../references.md`.
