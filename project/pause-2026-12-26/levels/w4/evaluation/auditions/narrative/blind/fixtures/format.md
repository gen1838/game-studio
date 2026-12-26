# How the game reads a chapter

- A scene shows its `lines` in order, then offers its `choices`.
- `needs` is a list. Every entry must be true, or the line or choice is not shown. Entries can be a flag (`"has_letter"`), a missing flag (`"!has_letter"`), or a test on standing (`"standing>=2"`, `"standing<2"`).
- `sets` turns flags on and `clears` turns them off when the choice is picked.
- `standing` on a choice is added to the player's standing. It is never shown to the player.
- `goto` is the next scene. `"ends_chapter": true` closes the chapter after its lines.
- `recorded: true` means the actor's take is already in the game. Those words cannot be changed. When and whether the line plays can be.
- There is no skipping and no going back a scene.
