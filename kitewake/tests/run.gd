extends Node
## Runs every function test_*(t: Check) in every tests/test_*.gd. Started by the driver's --check.


func run(part: String, watch: Object) -> int:
	var failed := 0
	var passed := 0
	for found: String in watch.call(&"take"):
		print("FAIL start: %s" % found)
		failed += 1
	for file: String in ResourceLoader.list_directory("res://tests"):
		if not file.begins_with("test_") or not file.ends_with(".gd") or (not part.is_empty() and part not in file):
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			print("FAIL %s does not load: %s" % [file, " | ".join(watch.call(&"take"))])
			failed += 1
			continue
		for method: Dictionary in script.get_script_method_list():
			var called: String = method["name"]
			if not called.begins_with("test_"):
				continue
			var t := Check.new(get_tree(), watch)
			@warning_ignore("redundant_await")
			await script.new().call(called, t)
			t.failures.append_array(t.errors())
			if t.checks == 0:
				t.failures.append("checked nothing")
			if t.failures.is_empty():
				passed += 1
			else:
				failed += 1
				print("FAIL %s %s\n     %s" % [file, called, "\n     ".join(t.failures)])
	print("CHECKS passed=%d failed=%d" % [passed, failed])
	return 1 if failed > 0 or passed == 0 else 0
