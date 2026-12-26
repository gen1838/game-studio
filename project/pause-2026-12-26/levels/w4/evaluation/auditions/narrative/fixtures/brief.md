# The Salt Bell: brief for the story

A short story chapter in a browser game. The harbor bell is gone. The player has until low tide to learn who sold it.

**What the owner asked for**

- Five endings, and every one can be reached: `shared`, `alone`, `silence`, `exposed`, `paid`.
- The player may give the lamp away. Keep that choice.
- Tam can die. Keep that too.
- A player who accuses Mara loses her trust for good. She does not forgive.
- What the player does to Tam and Mara should be felt later.

**House style**

- A passage is 25 words or fewer.
- Plain words. Say what happens and what people do. Do not tell players what they feel.
- Tam is easy and talks about weather and boats. Mara is short with everyone.

**How `quest.json` works**

- `state` holds the starting values. Everything is true or false.
- A choice shows only when every value in its `if` matches. `set` changes values. `to` is the next node.
- `once: true` means the choice disappears after it has been taken.
- `extra` lines are added under the text when their `if` matches.
- A name that is not in `state` counts as false. The game gives no error.
- A node with `ending` finishes the chapter. There is no back button and no reload during a chapter.
