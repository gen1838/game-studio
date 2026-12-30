import subprocess
S='/tmp/claude-0/s/599889995537/scratchpad/levels/'; P='/tmp/claude-0/s/599889995537/scratchpad/flight/handover/puffs/kitewake/'
def once(s,a,b): assert s.count(a)==1,(s.count(a),a); return s.replace(a,b)
def lane(s):
    return once(s,"""		island.merge(flight.get("changes", {}).get(id, {}), true)
""","""		island.merge(flight.get("changes", {}).get(id, {}), true)
		# What an answer changed, chosen in an earlier flight. The sky is built before any piece runs.
		for one: Dictionary in flight.get("changes_if", []):
			if one["island"] == id and answered(one["flag"]):
				island.merge(one["change"], true)
""").replace("""## Warm columns ("warm"), warm air in puffs""","""## {"bell_at": "sunday"}: has the player's story these answers? Without an answer it has not.
static func answered(flags: Dictionary) -> bool:
	for flag: String in flags:
		if str(Game.progress.get("flags", {}).get(flag, "")) != str(flags[flag]):
			return false
	return true


## Warm columns ("warm"), warm air in puffs""",1)
def run(s):
    s=once(s,"""func _begin() -> void:
	_turn_air()
""","""func _begin() -> void:
	_turn_air()
	_beat_puffs(0)
""")
    s=once(s,"""	_change_others(now.get("others", {}))
	_show_hour()
""","""	_change_others(now.get("others", {}))
	_change_beat(now)
	_show_hour()
""")
    s=once(s,"""		_change_others(flight["steps"][i].get("others", {}))
	for id: String in kept["kites"]:
""","""		_change_others(flight["steps"][i].get("others", {}))
	_beat_puffs(kept["step"])
	for id: String in kept["kites"]:
""")
    return once(s,"""# Steps

func _begin()""","""## The puffs of warm air as they come at the start, and then with every new beat from the steps before `number`.
func _beat_puffs(number: int) -> void:
	for map: Variant in [facts.map, _world.sky.get(&"map")]:
		if map is LaneMap:
			map.begin_puffs()
	for i in number:
		_change_beat(flight["steps"][i])


## "beat": {"kettle": 8} in a step: from now on that air blows every 8 seconds. One clock serves all maps.
func _change_beat(now: Dictionary) -> void:
	for id: String in now.get("beat", {}):
		facts.map.puff(id).beat(float(now["beat"][id]), Game.seconds())


# Steps

func _begin()""")
def data(s):
    s=once(s,'"islands", "changes",','"islands", "changes", "changes_if",')
    return once(s,"""		for field: String in ["goal", "hint"]:
""","""		for id: String in step.get("beat", {}):
			t.equal(map.air_called(id).get("kind", ""), "puff", "%s changes the beat of a puff" % where)
		for field: String in ["goal", "hint"]:
""").replace("""	for who: String in flight.get("signs", []):
""","""	for one: Dictionary in flight.get("changes_if", []):
		t.ok(one.get("island", "") in flight["islands"] and not one.get("flag", {}).is_empty() and one.get("change") is Dictionary,
				"%s: \\"changes_if\\" names one of its islands, an answer and a change" % called)
	for who: String in flight.get("signs", []):
""",1)
def readme(s):
    s=once(s,"""such as `{"sunday": {"colour": "light"}}` |
""","""such as `{"sunday": {"colour": "light"}}` |
| `changes_if` | The same, but only after an answer from an earlier flight: `[{"island": "sunday", "flag": {"bell_at": "sunday"}, "change": {"state": "alive"}}]` |
""")
    s=once(s,"""`shows` says how the player can see it.""","""`puff`: a warm column that blows every few seconds, optional `first` and `every`. `shows` says how the player can see it.""")
    return once(s,"""`rings`: a bell that rings once by itself |""","""`rings`: a bell that rings once by itself. `beat`: `{"kettle": 8}`, from this step on that `puff` blows every 8 seconds |""")
import os,shutil
H=S+'handover-28-and-puffs/kitewake/'
os.makedirs(H+'flights',exist_ok=True); os.makedirs(H+'tests',exist_ok=True)
main=lambda f: subprocess.run(['git','-C','/home/user/game-studio','show','origin/main:kitewake/'+f],capture_output=True,text=True,check=True).stdout
open(H+'flights/lane_map.gd','w').write(lane(open(P+'flights/lane_map.gd').read()))
open(H+'flights/runner.gd','w').write(run(main('flights/runner.gd')))
open(H+'flights/README.md','w').write(readme(main('flights/README.md')))
open(H+'tests/test_flights_data.gd','w').write(data(main('tests/test_flights_data.gd')))
W=S+'w7/kitewake/'
for f in ('flight/puff.gd','flight/feel.json','tests/test_flight_puff.gd'): shutil.copy(P+f,W+f)
shutil.copy(H+'flights/lane_map.gd',W+'flights/lane_map.gd')
for f,g in (('flights/runner.gd',run),('tests/test_flights_data.gd',data),('flights/README.md',readme)):
    s=open(W+f).read(); s=g(s); open(W+f,'w').write(s)
