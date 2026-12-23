class_name Mood
extends RefCounted
## DESIGN/33 §3: what a feeling does to a face. Lengths are pixels of the 624x912 portrait, angles are radians.
## lid: how far the upper lids are down (0 as painted, 1 closed, below 0 wide open) · low: lower lids up · iris: size
## brow: [angle (plus = the inner end goes down), towards the nose, down, bend up] · brow_r: the same for the right brow if it differs
## up: corners of the mouth up [left, right] · wide · open: an open mouth from the kit · gaze: [right, down]
## extra: {part of the kit: how strong} · pale: 0..1 · glow: eyes that burn

const KEYS := {
	"calm": {},
	"smile": {"low": 0.14, "lid": 0.04, "brow": [0.0, 0.0, -1.0, 1.0], "up": [5.0, 5.0], "wide": 0.04},
	"joy": {"low": 0.4, "lid": 0.2, "brow": [-0.04, 0.0, -4.0, 2.0], "open": "laugh", "extra": {"blush": 0.45}},
	"laugh": {"low": 0.52, "lid": 0.52, "brow": [-0.05, 0.0, -5.0, 2.0], "open": "laugh", "extra": {"blush": 0.5}},
	"moved": {"lid": 0.1, "brow": [-0.16, 0.0, -3.0, 1.0], "up": [2.0, 2.0], "extra": {"well": 1.0, "worry": 0.4}},
	"sad": {"lid": 0.24, "brow": [-0.17, 0.0, -1.0, 0.0], "up": [-5.0, -5.0], "wide": -0.06, "gaze": [0.0, 2.5], "extra": {"worry": 0.6}},
	"weep": {"lid": 0.4, "low": 0.1, "brow": [-0.22, 2.0, -1.0, 0.0], "open": "sob", "extra": {"tears": 1.0, "well": 0.8, "worry": 0.8, "blush": 0.35}},
	"angry": {"lid": 0.16, "brow": [0.2, 3.0, 4.0, 0.0], "up": [-4.0, -4.0], "extra": {"frown": 1.0}},
	"rage": {"lid": 0.0, "iris": 0.84, "brow": [0.3, 4.0, 5.0, 0.0], "open": "shout", "extra": {"frown": 1.0, "gloom": 0.35}},
	"bitter": {"lid": 0.14, "brow": [0.14, 3.0, 3.0, 0.0], "open": "grit", "extra": {"frown": 0.8}},
	"cold": {"lid": 0.3, "brow": [0.08, 1.0, 2.0, 0.0], "up": [-1.5, -1.5], "wide": -0.04, "extra": {"gloom": 0.3}},
	"threat": {"lid": 0.26, "iris": 0.86, "brow": [0.2, 3.0, 4.0, 0.0], "up": [4.0, -1.0], "extra": {"gloom": 0.7, "frown": 0.6}, "glow": 0.55},
	"proud": {"lid": 0.26, "gaze": [0.0, 1.5], "brow": [0.02, 0.0, 0.0, 0.0], "brow_r": [-0.05, 0.0, -5.0, 2.0], "up": [0.0, 7.0]},
	"sneer": {"lid": 0.32, "low": 0.1, "brow": [0.12, 1.0, 3.0, 0.0], "brow_r": [-0.02, 0.0, -4.0, 1.0], "up": [-2.0, 8.0], "gaze": [2.0, 1.0]},
	"fear": {"lid": -0.34, "iris": 0.78, "brow": [-0.2, 2.0, -6.0, 0.0], "up": [-4.0, -4.0], "wide": -0.1, "pale": 0.6, "extra": {"sweat": 1.0, "worry": 1.0}},
	"terror": {"lid": -0.5, "iris": 0.66, "brow": [-0.26, 2.0, -8.0, 0.0], "open": "grit", "pale": 1.0, "extra": {"sweat": 1.0, "worry": 1.0, "gloom": 0.2}},
	"shock": {"lid": -0.46, "iris": 0.76, "brow": [-0.04, 0.0, -9.0, 2.0], "open": "gasp", "pale": 0.4, "extra": {"worry": 0.6}},
	"surprise": {"lid": -0.28, "iris": 0.92, "brow": [-0.03, 0.0, -7.0, 2.0], "up": [-1.0, -1.0], "wide": -0.14},
	"pain": {"lid": 0.72, "low": 0.22, "brow": [0.16, 4.0, 3.0, 0.0], "open": "grit", "pale": 0.5, "extra": {"sweat": 1.0, "frown": 1.0}},
	"hurt": {"lid": 0.34, "brow": [-0.1, 2.0, 1.0, 0.0], "up": [-4.0, -3.0], "pale": 0.6, "extra": {"blood": 1.0, "sweat": 0.8}},
	"tired": {"lid": 0.42, "brow": [-0.07, 0.0, 2.0, 0.0], "up": [-2.0, -2.0], "gaze": [0.0, 1.0]},
	"shame": {"lid": 0.4, "brow": [-0.14, 1.0, 0.0, 0.0], "up": [-3.0, -3.0], "wide": -0.08, "gaze": [-6.0, 4.0], "extra": {"blush": 1.0}},
	"shy": {"lid": 0.22, "brow": [-0.1, 0.0, -2.0, 0.0], "up": [3.0, 3.0], "wide": -0.06, "gaze": [-5.0, 3.0], "extra": {"blush": 1.0}},
	"think": {"lid": 0.08, "brow": [0.04, 0.0, 1.0, 0.0], "brow_r": [-0.02, 0.0, -4.0, 1.0], "up": [-1.0, -1.0], "wide": -0.08, "gaze": [6.0, -4.0]},
	"doubt": {"lid": 0.3, "low": 0.12, "brow": [0.12, 1.0, 3.0, 0.0], "brow_r": [-0.02, 0.0, -4.0, 1.0], "up": [-3.0, -1.0], "gaze": [3.0, 0.0]},
	"resolve": {"lid": 0.1, "brow": [0.13, 2.0, 3.0, 0.0], "wide": -0.05, "extra": {"frown": 0.45}},
	"awe": {"lid": -0.12, "brow": [-0.08, 0.0, -6.0, 2.0], "open": "gasp", "gaze": [0.0, -3.0]},
	"relief": {"lid": 1.0, "brow": [-0.1, 0.0, -1.0, 0.0], "up": [4.0, 4.0]},
	"closed": {"lid": 1.0, "brow": [0.0, 0.0, 1.0, 0.0]},
	"hollow": {"lid": 0.24, "iris": 0.8, "up": [4.0, 4.0], "brow": [-0.08, 0.0, 0.0, 0.0], "pale": 0.8, "extra": {"gloom": 0.35}},
	"love": {"low": 0.26, "lid": 0.2, "brow": [-0.08, 0.0, -1.5, 1.5], "up": [6.0, 6.0], "extra": {"blush": 0.45}},   # DESIGN/40: only between adults who love each other
	"warm": {"low": 0.2, "lid": 0.14, "brow": [-0.08, 0.0, -1.0, 1.0], "up": [5.0, 5.0], "extra": {"blush": 0.2}},
	"greedy": {"lid": -0.06, "low": 0.24, "brow": [0.1, 1.0, 0.0, 2.0], "up": [8.0, 8.0], "wide": 0.1, "glow": 0.2},
	"power": {"lid": 0.06, "iris": 0.95, "brow": [0.18, 2.0, 2.0, 0.0], "up": [1.0, 1.0], "glow": 1.0},
}

## Every number of a mood in one flat list, so that two moods can be mixed.
static func numbers(m: String) -> Dictionary:
	var d: Dictionary = KEYS.get(m, {})
	var b: Array = d.get("brow", [0.0, 0.0, 0.0, 0.0])
	var r: Array = d.get("brow_r", b)
	var g: Array = d.get("gaze", [0.0, 0.0])
	var u: Array = d.get("up", [0.0, 0.0])
	var out := {"lid": d.get("lid", 0.0), "low": d.get("low", 0.0), "iris": d.get("iris", 1.0), "gx": g[0], "gy": g[1],
		"la": b[0], "li": b[1], "ld": b[2], "lb": b[3], "ra": r[0], "ri": r[1], "rd": r[2], "rb": r[3],
		"ul": u[0], "ur": u[1], "wide": d.get("wide", 0.0), "pale": d.get("pale", 0.0), "glow": d.get("glow", 0.0),
		"over": 1.0 if d.has("up") else 0.0}   # the mood decides about the mouth, not the face
	for k in out:
		out[k] = float(out[k])
	return out

static func open_mouth(m: String) -> String:
	return String((KEYS.get(m, {}) as Dictionary).get("open", ""))

static func extras(m: String) -> Dictionary:
	return (KEYS.get(m, {}) as Dictionary).get("extra", {})

## How somebody looks at you who thinks this of you (-100..100), when nothing else is going on.
static func of_opinion(o: float) -> String:
	return "warm" if o >= 60.0 else "smile" if o >= 25.0 else "calm" if o > -15.0 else "doubt" if o > -45.0 else "cold" if o > -75.0 else "angry"

## Your own face at home: wounds first, then what you have reached.
static func of_hero(l: Life) -> String:
	var c := l.c
	if c.injury_days > 60.0:
		return "hurt"
	if c.injury_days > 0.0:
		return "tired"
	if c.declining():
		return "tired"
	if c.bar_full():
		return "resolve"
	return "calm"

## How a villager looks who has nothing special on their mind.
const OF_TRAIT := {"kind": "smile", "gruff": "doubt", "nosy": "surprise", "shy": "shy", "merry": "smile", "proud": "proud"}

## The feeling in a short spoken line. The first list with a word in it wins.
const WORDS := [
	["weep", ["cannot stop crying", "tears"]],
	["fear", ["afraid", "fear", "howl", "wolves", "demon", "monster", "red robes", "tremble", "do not go", "never come back", "never came back", "disappear", "please do not", "have mercy", "beasts have"]],
	["angry", ["thief", "thieves", "robbed", "cheat", "how dare", "get out", "curse", "bandit", "scoundrel", "enough of"]],
	["sad", ["died", "dead", "buried", "grave", "coffin", "lonely", "miss him", "miss her", "poor child", "hungry", "sorry", "alone", "no letter", "sick", "ill ", "widow", "never writes", "burned"]],
	["moved", ["thank", "bless", "saved", "grateful", "never forget"]],
	["laugh", ["ha!", "haha", "laugh", "drunk", "dance"]],
	["greedy", ["bargain", "cheap", "price", "profit", "spirit stones", "coins", "gold"]],
	["proud", ["best in", "finest", "nobody else", "my son", "my daughter", "famous", "the only one", "generations"]],
	["awe", ["immortals", "flying", "heavens", "legend", "treasure", "miracle"]],
	["joy", ["wedding", "festival", "born", "happy", "wonderful", "good harvest", "good news", "beautiful"]],
	["think", ["they say", "people say", "i heard", "have you heard", "i wonder", "strange", "rumour", "secret"]],
	["smile", ["welcome", "good morning", "come in", "sit down", "honour", "friend", "warm"]],
]

static func of_words(t: String, base := "calm") -> String:
	var s := t.to_lower()
	for row in WORDS:
		for w in row[1]:
			if s.contains(w):
				return row[0]
	return base

## One of the twelve at an ordinary moment: the mood of the month first, then what they think of you.
static func of_person(month: String, opinion: float) -> String:
	match month:
		"angry": return "angry"
		"troubled": return "sad" if opinion > -15.0 else "doubt"
		"tired": return "tired"
		"cheerful": return "joy" if opinion >= 25.0 else "smile"
	return of_opinion(opinion)

## After something you did: how much their opinion has changed.
static func of_change(ch: float, base: String) -> String:
	return "joy" if ch >= 8.0 else "smile" if ch >= 3.0 else base if ch > -1.0 else "doubt" if ch > -4.0 else "angry"
