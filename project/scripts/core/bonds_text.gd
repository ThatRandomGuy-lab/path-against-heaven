class_name BondsText
extends RefCounted
## DESIGN/35: the words of gifts, insults, peace, and of rumours. Style: DESIGN/30 Part 0.

static func _he(p: Dictionary) -> String:
	return "She" if p.g == "female" else "He"

static func _his(p: Dictionary) -> String:
	return "her" if p.g == "female" else "his"

static func gift(p: Dictionary, often: int) -> String:
	if often >= 2:
		return "\"Again?\" %s weighs the spirit stones in %s hand, and doubt appears in %s eyes. \"What do you really want from me?\"" % [_he(p), _his(p), _his(p)]
	return {
		"proud": "%s looks at the spirit stones for a long time. \"I do not need alms,\" you hear. But the hand closes around them. \"I will pay you back. With interest.\"" % _he(p),
		"humble": "\"For me?\" Both hands tremble. %s bows so deeply that you have to look away. \"I will never forget this, benefactor!\"" % _he(p),
		"cunning": "%s smiles and makes the spirit stones disappear in %s sleeve. \"A friend who gives is a good friend,\" %s says softly. \"One who gives often is a treasure.\"" % [_he(p), _his(p), _he(p).to_lower()],
		"ruthless": "%s takes the spirit stones without a word of thanks. But the killing cold in %s eyes has grown a little weaker." % [_he(p), _his(p)],
	}.get(Souls.leaning(p), "\"Fellow Daoist, this is too much!\" %s cups %s fists, and %s ears turn red. \"If you ever need help, you only have to call.\"" % [_he(p), _his(p), _his(p)])

static func healed(p: Dictionary) -> String:
	return "%s stares at the pill in your hand, for it is worth more than everything %s owns. Then %s swallows it, and a warm light runs through %s meridians. Tears appear in %s eyes. \"You have given me back my life,\" %s says hoarsely. \"From today on it also belongs to you.\"" % [
		_he(p), _he(p).to_lower(), _he(p).to_lower(), _his(p), _his(p), _he(p).to_lower()]

static func mocked(p: Dictionary) -> String:
	return {
		"proud": "The blood leaves %s face, and then it comes back twice as red. \"You will regret these words,\" %s says, very quietly. \"I swear it before Heaven.\"" % [_his(p), _he(p).to_lower()],
		"humble": "%s lowers %s head and says nothing. When %s walks away, you see that %s shoulders are shaking." % [_he(p), _his(p), _he(p).to_lower(), _his(p)],
		"hot": "\"You are courting death!\" %s roars, and two others have to hold %s back." % [_he(p).to_lower(), "her" if p.g == "female" else "him"],
		"calm": "%s looks at you as if you were a noisy bird. \"Words are wind,\" %s says. But %s will remember them." % [_he(p), _he(p).to_lower(), _he(p).to_lower()],
		"cunning": "%s laughs as if it were a wonderful joke. The smile stays on %s lips. The eyes do not smile." % [_he(p), _his(p)],
	}.get(Souls.leaning(p), "%s clenches %s fists. \"I have done nothing to you,\" %s says. \"I will not forget this.\"" % [_he(p), _his(p), _he(p).to_lower()])

static func peace(p: Dictionary) -> String:
	return "You bow first, and you lay the spirit stones between the two of you. For ten breaths nobody moves. Then %s bows too. \"The past is a closed book,\" %s says. \"Do not make me open it again.\"" % [p.name, _he(p).to_lower()]

static func no_peace(p: Dictionary) -> String:
	return "%s does not even look at the spirit stones. \"There are debts that one cannot pay with stones,\" %s says. \"This one is paid with blood.\"" % [p.name, _he(p).to_lower()]

static func spar(p: Dictionary, won: bool, sour: bool) -> String:
	if sour:
		return "%s wipes the dust from %s robe, and %s smile is like glass. \"You were lucky,\" %s says." % [p.name, _his(p), _his(p), _he(p).to_lower()]
	if won:
		return "%s laughs and lets %s weapon sink. \"I have lost! There is always a higher mountain. Will you show me that last form again?\"" % [p.name, _his(p)]
	return "%s holds out a hand and pulls you to your feet. \"You are strong,\" %s says. \"You only hold your breath before you strike. Let it go.\"" % [p.name, _he(p).to_lower()]

# ---------------------------------------------------------------- rumours
const TOLD := {
	"rescue": {"true": "%s healed the wounded %s and asked for nothing.", "big": "%s woke %s from the dead, with a single pill! I heard it from somebody who stood beside them!", "small": "%s gave %s some kind of medicine. It was probably old."},
	"insult": {"true": "%s mocked %s in front of everybody.", "big": "%s spat in the face of %s, and called the whole family dogs!", "small": "%s and %s had a few loud words. Nothing more."},
	"duel": {"true": "%s has defeated %s in a duel.", "big": "%s beat %s with one finger, and with closed eyes! The mountain is still shaking!", "small": "%s and %s fought. They say that it was a draw."},
	"robbery": {"true": "%s attacked and robbed %s.", "big": "%s took everything from %s, even the shoes, and then burned down the house!", "small": "%s took some money from %s. Perhaps it was a debt."},
	"murder": {"true": "%s has killed %s.", "big": "%s slaughtered %s and nine others, and the river ran red for a day!", "small": "%s was there when %s died. Nobody knows more."},
	"theft": {"true": "%s broke into the room of %s and tried to steal a secret recipe.", "big": "%s stole all the secrets of %s, and the teapot too!", "small": "%s was seen near the window of %s at night. Who knows why."},
	"craft": {"true": "%s has made something that others can only dream of: a %s of the highest quality.", "big": "%s made a %s, and the heavens opened and sent down three bolts of lightning, out of envy!", "small": "%s has made a %s. It is said to be quite good."},
	"found": {"true": "%s leads a sect now: the %s!", "big": "%s struck the ground with one foot, and the %s grew out of it, with all its towers!", "small": "%s has nailed a board to a tree and calls it the %s."},
	"price": {"true": "%s put a price on the head of %s.", "big": "%s paid a mountain of stones for the head of %s, and wanted it in a box!", "small": "%s is said to have asked in Wanbao after %s. That proves nothing."},
	"contest": {"true": "%s has won %s.", "big": "%s has won %s, and nobody lasted longer than three breaths!", "small": "%s has won %s. They say that the strongest were not there."},
	"rise": {"true": "%s has broken through to %s.", "big": "%s has broken through to %s, and nine dragons danced in the clouds!", "small": "%s is close to %s, they say."},
}

static func rumour(l: Life, e: Dictionary, loc: String) -> String:
	var t := Deeds.told(e, loc)
	var how: String = t.how if t.how in ["big", "small"] else "true"
	var line: String = (TOLD.get(e.kind, TOLD.duel) as Dictionary)[how]
	return line % ["you" if false else String(t.name), String(e.whom)]

## Somebody has heard of you: one line, or "" if nobody here has.
static func known_as(l: Life, loc: String) -> String:
	var f := Deeds.fame(l, loc)
	if f.word == "unknown" or (f.best as Dictionary).is_empty():
		return ""
	var story := rumour(l, f.best, loc)
	match String(f.word):
		"a hero", "a benefactor": return "\"Heavens, it is %s!\" people whisper around you, and some of them bow. \"%s\"" % [l.c.name, story]
		"a kind stranger": return "\"Are you not %s?\" somebody asks shyly. \"People tell good things about you. %s\"" % [l.c.name, story]
		"famous", "promising": return "Heads turn when you pass. \"That is %s!\" \"The one from the story?\" \"Yes. %s\"" % [l.c.name, story]
		"feared", "a demon": return "The street falls silent when you come, and a mother pulls her child behind a door. \"That is %s,\" somebody whispers. \"%s\"" % [l.c.name, story]
	return "People look at you, and then quickly away. \"%s,\" you hear behind your back. \"%s\"" % [l.c.name, story]
