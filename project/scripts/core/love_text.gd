class_name LoveText
extends RefCounted
## DESIGN/40 (L6): the short lines of courting. Always between adults: they are only shown when Kin.can_love() has said yes.

static func _he(p: Dictionary) -> String:
	return "She" if p.g == "female" else "He"

static func _his(p: Dictionary) -> String:
	return "her" if p.g == "female" else "his"

static func _him(p: Dictionary) -> String:
	return "her" if p.g == "female" else "him"

static func _pick(l: Life, p: Dictionary, a: Array) -> String:
	return a[absi(hash("%s|%d" % [p.id, floori(l.c.day)])) % a.size()]

## A day together, as warm as the heart.
static func walk(l: Life, p: Dictionary) -> String:
	var h := Love.heart(p)
	if Love.alone(p) or h < 12.0:
		return _pick(l, p, ["You walk along the river and talk about sword forms, and then about nothing. It is a good day. %s bows when you part, and goes home without turning around." % p.name,
			"You share a bag of roasted chestnuts on the city wall. %s tells you about a teacher who snored in the lotus position. You laugh until people look." % p.name])
	if h < Love.COURT:
		return _pick(l, p, ["You have been talking for hours when %s suddenly stops in the middle of a sentence. \"What did I want to say?\" You do not know either. You both look at the water." % p.name,
			"The path is narrow, and your sleeves touch. Neither of you makes the path any wider.",
			"%s knows a place from which one can see the whole valley. You have to climb for two hours. \"I have never shown it to anybody,\" %s says, as if it did not matter." % [p.name, _he(p).to_lower()]])
	if Love.bond(p) == "":
		return _pick(l, p, ["%s waits for you at the bridge. %s has been waiting for some time: there is snow on %s shoulders, and none under %s feet." % [p.name, _he(p), _his(p), _his(p)],
			"You do not talk much today. When you part, %s says your name, only your name, and then runs down the stairs." % p.name])
	return _pick(l, p, ["You wake up late, and %s has made breakfast. It is burned. You eat everything, and %s watches you, and in the end you both cannot stop laughing." % [p.name, _he(p).to_lower()],
		"You mend a roof together. It takes the whole day, for one of you is always holding the other one's hand instead of the nail.",
		"%s puts %s head on your shoulder and falls asleep in the middle of your story. You go on telling it, more quietly, to the end." % [p.name, _his(p)]])

static func present(p: Dictionary, soon: bool) -> String:
	if soon:
		return "\"Again?\" %s smiles, but shakes %s head. \"You do not have to buy anything for me, you know. Come and sit down.\"" % [p.name, _his(p)]
	match Souls.leaning(p):
		"proud": return "%s holds the jade against the light and searches for a flaw. There is none. \"Acceptable,\" %s says. %s is wearing it before you have reached the door." % [p.name, _he(p).to_lower(), _he(p)]
		"humble": return "\"For me?\" %s looks behind %s, as if somebody else must be standing there. \"It is much too beautiful. I will be afraid to wear it.\" %s wears it the next day, and the day after." % [p.name, _him(p), _he(p)]
		"cunning": return "\"Now what could you want from me?\" asks %s with narrowed eyes. You say that you want nothing. %s looks at you for a long time, and for once has no answer." % [p.name, _he(p)]
		"calm": return "%s closes %s hand around it and says nothing. But all evening %s thumb runs over the edge of the jade, again and again." % [p.name, _his(p), _his(p)]
	return "\"Heavens, it is beautiful!\" %s laughs, puts it on, takes it off, puts it on again. \"How does it look? No, do not say anything. I can see it in your face!\"" % p.name

static func together(p: Dictionary) -> String:
	return "For thirty days you sit face to face, palm against palm. At first there are two breaths, then one. %s Qi runs through your meridians like warm water through an old riverbed, and yours through %s. When you open your eyes, the cushion between you is covered with flower petals, and all the windows are closed." % [p.name + "'s", _him(p) + "s" if p.g == "female" else "his"]
