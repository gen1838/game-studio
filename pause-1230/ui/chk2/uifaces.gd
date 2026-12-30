class_name UiFaces
extends RefCounted
func has_picture(_w: String) -> bool: return true
func name_of(_w: String) -> String: return ""
func bust_size(_w: String, _t: float) -> Vector2: return Vector2.ZERO
func draw_bust(_o: CanvasItem, _w: String, _a: Vector2, _t: float) -> void: pass
func prepare_busts(_o: CanvasItem, _w: Array, _t: float) -> void: pass
