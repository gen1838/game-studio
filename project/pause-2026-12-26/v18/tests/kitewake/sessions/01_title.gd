extends Node
var d: Node
func play() -> void:
	await d.wait(2.0)
	await d.snap("title")
	await d.tap(KEY_ENTER)
	await d.wait(1.5)
	await d.snap("after_enter")
	await d.wait(6.0)
	await d.snap("after_enter_6s")
