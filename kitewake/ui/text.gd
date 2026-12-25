class_name UiText
extends RefCounted
## Every word the interface itself says. The story's words come from story/ through `Words`.

const WORDS := {
	"begin": "Fly",
	"go_on": "Fly on",
	"flights": "Choose a flight",
	"practice": "Practise flying",
	"settings": "Settings",
	"quit": "Leave the game",
	"resume": "Fly on",
	"again": "Start this flight again",
	"to_harbour": "Stop and go to the harbour",
	"to_title": "Title screen",
	"book": "The lane book",
	"back": "Back",
	"next": "Next",
	"skip": "Skip the talk",
	"paused": "Paused",
	"harbour": "Harbour",
	"controls": "Controls",

	"choose": "Choose",
	"change": "Change",
	"for_pad": "Gamepad",
	"for_keys": "Keyboard and mouse",
	"bind_about": "Choose it, then press the new button. A button already in use changes places.",
	"bind_press": "Press a button ...",
	"bind_wait": "Waiting for the new button: %d. Escape keeps the old one.",
	"bind_wait_pad": "Waiting for the new button: %d. Wait to keep the old one.",
	"bind_late": "Nothing pressed. The old button stays.",
	"bind_kept": "The old button stays.",
	"bind_done": "Done.",
	"bind_swapped": "Done. \"%s\" took the old button.",
	"bind_reset": "As it was",
	"bind_reset_done": "All buttons are as they were.",

	"steer": "Steer",
	"steer_left": "Steer left",
	"steer_right": "Steer right",
	"steer_up": "Nose up",
	"steer_down": "Nose down",
	"spread": "Spread wings",
	"slip": "Slip aside",
	"slip_left": "Slip left",
	"slip_right": "Slip right",
	"slip_up": "Slip up",
	"slip_down": "Slip down",
	"fire": "Shoot",
	"bell": "Ring the bell",
	"line": "Throw the line",
	"pause": "Pause",
	"restart": "Start again",

	"speed": "Speed",
	"height": "Height",
	"slow": "Slow!",
	"low": "Low!",
	"kite": "Kite",
	"shots": "Shots",
	"stall": "Stall",
	"stall_help": "Let the nose fall",
	"whistle": "Whistle!",
	"slip_now": "Slip!",
	"open": "Open",
	"down": "Lost in the white",
	"down_help": "Someone is coming for you",
	"save_failed": "Your progress could not be saved: %s.",
	"save_damaged": "Your saved progress was damaged. A copy was kept and an older one is in use.",
	"save_newer": "Your saved progress is from a newer version of the game. It was not changed.",

	"book_title": "Lane book",
	"book_lane": "{doorstep} to {long_breath}",
	"book_empty": "waiting for a pilot",
	"book_rule": "Five different pilots, or the lane closes.",
	"book_left": "%d to go before winter.",
	"book_full": "Five names. The lane stays open.",
	"flown": "Flown",
	"next_flight": "Next",
	"no_flights": "No flights yet.",
}


static func of(key: String) -> String:
	if not WORDS.has(key):
		push_error("UiText: no words called %s" % key)
		return key
	return Words.fill(WORDS[key])
