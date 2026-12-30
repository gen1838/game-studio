def sub(p,prs):
    s=open(p,newline='').read()
    for a,b in prs:
        assert s.count(a)==1,(p,s.count(a),a)
        s=s.replace(a,b)
    open(p,'w',newline='').write(s)
sub('kitewake/pilots/fergus.gd',[
("## - First half: he hides in the nearest cloud, state HIDE.","## - First half: he hides in the nearest cloud that is not beside you, state HIDE."),
("		_go_home()\n		if not _has_habit():\n","		_go_home(0.0 if _has_habit() else number(&\"hide_away\"))\n		if not _has_habit():\n"),
("""## Chooses the cloud nearest to him now.
func _go_home() -> void:""","""## Chooses the cloud nearest to him now whose middle is at least so far from you. If there is none, simply the nearest.
func _go_home(from_you := 0.0) -> void:"""),
("	var nearest := INF\n","	var nearest := INF\n	var found_away := false\n"),
("""		if middle.distance_to(_at) < nearest:
""","""		var away := middle.distance_to(_you) >= from_you
		if away and not found_away or away == found_away and middle.distance_to(_at) < nearest:
			found_away = away
"""),
])
sub('kitewake/pilots/habits.json',[
('''    "hide_radius": { "value": 45, "unit": "m, circling in his cloud", "reason": "Guess" }
''','''    "hide_radius": { "value": 45, "unit": "m, circling in his cloud", "reason": "Guess" },
    "hide_away": { "value": 250, "unit": "m from you to the middle of the cloud he hides in, at least", "reason": "Designer, 30 December: 3.5 s at 34 m/s before lure_near, time to hear the bell and turn away" }
''')])
sub('kitewake/pilots/README.md',[("Hides in the nearest cloud with a false bell;","Hides with a false bell in the nearest cloud at least 250 m from you (`hide_away`);")])
sub('kitewake/tests/test_pilots_fergus.gd',[
("## Whoever goes to the bell and slips cleanly keeps","""## He hides in the nearest cloud that is at least `hide_away` from you. If all are nearer, in the nearest.
func test_does_not_hide_beside_you(t: Check) -> void:
	var him := Fergus.new()
	him._at = Vector3(0.0, 190.0, 0.0)
	him._you = Vector3(60.0, 190.0, 0.0)
	him.warm_air = [100, 400, 300, 350].map(func(x: int) -> Dictionary: return {"kind": "cloud", "at": [x, 190, 0], "size": [220, 160, 220]})
	him._go_home(him.number(&"hide_away"))
	t.equal(him.bell_at.x, 350.0, "the nearest of those far enough from you")
	him._go_home()
	t.equal(him.bell_at.x, 100.0, "on his way home simply the nearest")
	him.warm_air = [200, 100, 150].map(func(x: int) -> Dictionary: return {"kind": "cloud", "at": [x, 190, 0], "size": [220, 160, 220]})
	him._go_home(him.number(&"hide_away"))
	t.equal(him.bell_at.x, 100.0, "none is far enough: the nearest")


## Whoever goes to the bell and slips cleanly keeps""")])
sub('kitewake/tests/test_flights_wrong_note.gd',[
('	_tell("%s %d" % [asked, number], how)\n','	_tell("%s %d" % [asked, number], how)\n	for hiding: Dictionary in trap.hidings:\n		print("HIDING %s %d at %.1f s: %.0f m from the bell, rang %s, sprang %s" % [asked, number, hiding["at"], hiding["far"], "yes" if hiding["rang"] else "no", "yes" if hiding["sprang"] else "no"])\n'),
("	var _was := &\"\"\n	var _clock","	## Each time he hides: when, how far you were from his bell then, whether it rang before he came out, whether you sprang the trap.\n	var hidings: Array[Dictionary] = []\n	var _him: Fergus = null\n	var _clock"),
("		Events.kite_opened.connect(_on_open)\n\n	func stop","		Events.kite_opened.connect(_on_open)\n		Events.bell_answered.connect(_on_ring)\n\n	func stop"),
("		Events.kite_opened.disconnect(_on_open)\n","		Events.kite_opened.disconnect(_on_open)\n		Events.bell_answered.disconnect(_on_ring)\n"),
("			_part = 0\n			_was = &\"\"\n		if _was == Fergus.HIDE and him.state == Rival.GET_BEHIND:\n			_part = 1\n		_was = him.state\n",
"""			_part = 0
		if him != _him:
			_him = him
			him.state_changed.connect(_on_state)
			if him.state == Fergus.HIDE:
				_on_state(&"", Fergus.HIDE, "")

	## His own signal, not a look at every tick: with you already at his bell he hides and strikes within one tick.
	func _on_state(from: StringName, to: StringName, _why: String) -> void:
		if to == Fergus.HIDE:
			hidings.append({"at": _clock / 60.0, "far": Game.world.player.position.distance_to(_him.bell_at), "rang": false, "sprang": false})
		elif from == Fergus.HIDE and to == Rival.GET_BEHIND:
			_part = 1
			hidings.back()["sprang"] = true

	func _on_ring(kite: Node3D, _at: Vector3, _false_bell: bool) -> void:
		if _him != null and _him.state == Fergus.HIDE and kite.name == &"fergus" and not hidings.is_empty():
			hidings.back()["rang"] = true
"""),
])
