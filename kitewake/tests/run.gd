extends Node
## Runs functions test_*(t: Check) in tests/test_*.gd. Started by the driver's --check.
## `part`: empty for all, a part of a file's name, or a list like "test_core.gd:test_rules,test_core.gd:test_words".


func run(part: String, watch: Object) -> int:
	var chosen := part.split(",", false) if ":" in part else PackedStringArray()
	var failed := 0
	var passed := 0
	for found: String in watch.call(&"take"):
		print("FAIL start: %s" % found)
		failed += 1
	for file: String in ResourceLoader.list_directory("res://tests"):
		if not file.begins_with("test_") or not file.ends_with(".gd") or not _is_wanted(file, part, chosen):
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			print("FAIL %s does not load: %s" % [file, " | ".join(watch.call(&"take"))])
			failed += 1
			continue
		for method: Dictionary in script.get_script_method_list():
			var called: String = method["name"]
			var full := "%s:%s" % [file, called]
			if not called.begins_with("test_") or (not chosen.is_empty() and full not in chosen):
				continue
			var t := Check.new(get_tree(), watch)
			# How long a check takes is about this computer, so here the wall clock is right.
			var start := Time.get_ticks_msec()
			@warning_ignore("redundant_await")
			await script.new().call(called, t)
			t.failures.append_array(t.errors())
			if t.checks == 0:
				t.failures.append("checked nothing")
			if t.failures.is_empty():
				passed += 1
			else:
				failed += 1
				print("FAIL %s\n     %s" % [full, "\n     ".join(t.failures)])
			print("TIME %d %s %s" % [Time.get_ticks_msec() - start, full, "ok" if t.failures.is_empty() else "FAIL"])
	print("CHECKS passed=%d failed=%d" % [passed, failed])
	return 1 if failed > 0 or passed == 0 else 0


func _is_wanted(file: String, part: String, chosen: PackedStringArray) -> bool:
	if chosen.is_empty():
		return part.is_empty() or part in file
	for full: String in chosen:
		if full.begins_with(file + ":"):
			return true
	return false
