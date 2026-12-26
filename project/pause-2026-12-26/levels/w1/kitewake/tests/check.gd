class_name Check
extends RefCounted
## Handed to every test function. A test passes when it checked something, nothing failed, and no error
## was reported that it did not take with `errors()`.

var tree: SceneTree
var failures: Array[String] = []
var checks := 0
var _watch: Object


func _init(scene_tree: SceneTree, watch: Object) -> void:
	tree = scene_tree
	_watch = watch


func ok(good: bool, what: String) -> void:
	checks += 1
	if not good:
		failures.append(what)


func equal(found: Variant, wanted: Variant, what: String) -> void:
	ok(typeof(found) == typeof(wanted) and found == wanted, "%s: wanted %s, found %s" % [what, wanted, found])


func near(found: float, wanted: float, within: float, what: String) -> void:
	ok(absf(found - wanted) <= within, "%s: wanted %s (within %s), found %s" % [what, wanted, within, found])


## Errors reported since the last call. Use it to check that something is refused.
func errors() -> Array[String]:
	return _watch.call(&"take")


## Lets physics ticks pass: `await t.ticks(60)`.
func ticks(count: int) -> void:
	for i in count:
		await tree.physics_frame
