class_name Techniques
extends RefCounted
## Prototype technique library (free collection: every learned art lives here; loadouts pick 6).
## cat follows the Tale-of-Immortal-style categories: art, ultimate, movement, mind, sword.
## Numbers are first-pass and get tuned by the balance bot in M1.

const DEFS := {
	"fan":        {"name": "Sword Qi Fan", "short": "Fan",          "cat": "art",      "qi": 15, "ds": 0,  "cd": 3.0,  "range": 650, "cast": 0.30},
	"rain":       {"name": "Falling Sword Rain", "short": "Rain",    "cat": "art",      "qi": 25, "ds": 0,  "cd": 6.0,  "range": 600, "cast": 0.45},
	"fire_palm":  {"name": "Scorching Palm", "short": "Palm",        "cat": "art",      "qi": 20, "ds": 0,  "cd": 5.0,  "range": 230, "cast": 0.35},
	"ice_ring":   {"name": "Frost Lotus Ring", "short": "Frost",      "cat": "art",      "qi": 20, "ds": 0,  "cd": 7.0,  "range": 240, "cast": 0.40},
	"thunder":    {"name": "Nine Heavens Thunder", "short": "Thunder",  "cat": "ultimate", "qi": 60, "ds": 0,  "cd": 20.0, "range": 900, "cast": 0.90},
	"cloud_step": {"name": "Cloud Step", "short": "Step",            "cat": "movement", "qi": 5,  "ds": 0,  "cd": 4.0,  "range": 0,   "cast": 0.0},
	"spike":      {"name": "Divine Sense Spike", "short": "Spike",    "cat": "mind",     "qi": 10, "ds": 10, "cd": 8.0,  "range": 900, "cast": 0.25},
	"swords":     {"name": "Flying Swords: Strike", "short": "Swords", "cat": "sword",    "qi": 0,  "ds": 5,  "cd": 5.0,  "range": 900, "cast": 0.15},
	"qi_shield":  {"name": "Qi Barrier", "short": "Barrier",            "cat": "art",      "qi": 30, "ds": 0,  "cd": 12.0, "range": 0,   "cast": 0.25},
	"heal":       {"name": "Restore Vitality", "short": "Heal",      "cat": "art",      "qi": 35, "ds": 0,  "cd": 15.0, "range": 0,   "cast": 0.40},
	# beast skills
	"pounce":     {"name": "Pounce", "short": "Pounce",                "cat": "art",      "qi": 0,  "ds": 0,  "cd": 4.0,  "range": 520, "cast": 0.25},
	"howl":       {"name": "Moon Howl", "short": "Howl",             "cat": "art",      "qi": 0,  "ds": 0,  "cd": 14.0, "range": 0,   "cast": 0.60},
}

const PLAYER_LOADOUTS := [
	["fan", "rain", "thunder", "cloud_step", "spike", "swords"],
	["fire_palm", "ice_ring", "thunder", "cloud_step", "spike", "swords"],
	["qi_shield", "fan", "heal", "cloud_step", "spike", "swords"],
]

static func get_def(id: String) -> Dictionary:
	return DEFS.get(id, {})
