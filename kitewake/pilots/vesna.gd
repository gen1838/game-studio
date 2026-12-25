class_name Vesna
extends Rival
## Vesna. She wants it over with: no showing off, and her first volley is meant.
## In flight 4 she fights exactly like the first rival, with a hull of her own.
## Not built yet: her long shots of flights 16 and 18. The other numbers of group `vesna` are theirs, so she
## does not use them.


func _init() -> void:
	super()
	introduces_himself = false


func _places_of(key: StringName) -> Array[String]:
	return ["vesna.hull"] if key == &"hull" else super(key)
