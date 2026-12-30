extends FlightPiece
## Two bells answer, one of them lies: fly to the whole one.
## {"piece": "choose", "true": "reef_1", "false": "lie_1"}. Optional: "within": metres at which one has arrived.
## Both stand in the flight's "bells", with "after" and "until", so that only one pair answers at a time.
## At the wrong one the player is told so and flies on to the other: it costs him the way.
## Whoever comes no nearer to either for a while hears both ring by themselves.
## Lines: {"wrong_bells": n} so many wrong ones so far, {"wrong_now": s} the last so many seconds ago,
## {"guessed": s} arrived without having rung here, {"rings": n} so many answers heard in this step.

const WITHIN := 45.0
## Out of earshot of both nobody can choose: then they ring by themselves this often.
const FAR_EVERY := 6.0

var _nearest := INF
var _since := 0.0
var _alone := 0.0
var _was_wrong := false
## Rings from before this step belong to the last pair.
var _last := 0.0


func begin() -> void:
	facts.rings = 0
	_last = facts.seconds


func tick(delta: float) -> StringName:
	var whole := facts.bells.place(step["true"]).distance_to(player().position)
	var cracked := facts.bells.place(step["false"]).distance_to(player().position)
	var within := float(step.get("within", WITHIN))
	if facts.bells.heard_rang > _last:
		_last = facts.bells.heard_rang
		facts.rings += 1
	if whole <= within:
		if facts.rings == 0:
			facts.guessed_at = facts.seconds
		return DONE
	if cracked <= within and not _was_wrong:
		_was_wrong = true
		_nearest = INF
		facts.wrong_bells += 1
		facts.wrong_at = facts.seconds
	var least := whole if _was_wrong else minf(whole, cracked)
	_since += delta
	_alone -= delta
	if least < _nearest - 15.0:
		_nearest = least
		_since = 0.0
	var deaf := minf(whole, cracked) > Rules.num("later.bell_reach")
	if (deaf or _since > Rules.num("ring.help_after")) and _alone <= 0.0:
		_alone = FAR_EVERY if deaf else Rules.num("ring.help_every")
		facts.bells.ring_alone(step["true"])
		facts.bells.ring_alone(step["false"])
	return &""


func target() -> Vector3:
	return facts.bells.place(step["true"])
