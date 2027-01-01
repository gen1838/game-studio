extends RefCounted
## The tin horn says that somebody speaks. A letter that opens in the air is read, and has the sound of paper.


func _horn(text: String) -> bool:
	Sound._it._cue_ready.erase("horn")
	Events.line_spoken.emit("maud", text)
	return Sound._it._cue_ready.has("horn")


func test_a_letter_has_no_horn(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	await t.ticks(3)
	Words.use({"said": {"who": "maud", "text": "Yes."}, "post": {"who": "maud", "text": "Dear Tam", "where": "letter"}}, {})
	t.ok(_horn("said"), "a line of the story is spoken")
	t.ok(_horn("Up here!"), "words that are not in the story are spoken")
	t.ok(not _horn("post"), "a letter is not")
	Words.reload()
	t.equal(t.errors(), [] as Array[String], "no error")
	Game.to_harbour()
