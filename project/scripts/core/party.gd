class_name Party
extends RefCounted
## DESIGN/39 A (L5): friends who travel and fight beside you. State: life.world.party = [{id, until, said}]; a soul keeps
## `went` (the day the last journey together ended).

const MOST := 2
const DAYS := 60.0
const PAUSE := 30.0
const STRENGTH := 0.75
const SHARE := 0.2          # of the spirit stones, for each of them
const DIES := 0.08
const FORMS := ["sword", "saber", "spear", "fist", "palm", "finger", "spell"]
const ELEMENTS := ["fire", "water", "wood", "metal", "earth", "lightning", "ice", "wind"]
const TECHS := {"sword": ["swords", "fan"], "saber": ["fan", "spike"], "spear": ["fan", "qi_barrier"], "fist": ["sword_wall", "qi_barrier"], "palm": ["frost_ring", "qi_barrier"], "finger": ["spike", "fan"], "spell": ["heal", "frost_ring", "spike"]}

static func list(l: Life) -> Array:
	return l.world.get("party", [])

static func souls(l: Life) -> Array:
	return list(l).map(func(x): return Souls.get_soul(l, x.id)).filter(func(p): return not p.is_empty() and not p.has("died"))

static func has(l: Life, id: String) -> bool:
	return list(l).any(func(x): return x.id == id)

## "" if they come, or the reason why not.
static func blocked(l: Life, p: Dictionary) -> String:
	if has(l, p.id):
		return "already with you"
	if list(l).size() >= MOST:
		return "two companions are enough"
	if not String((p.get("ties", {}) as Dictionary).get("me", "")) in ["sworn", "disciple"] and Bonds.opinion(l, p) < 40.0:
		return "you are not close enough"
	if float(p.inj) > 0.0:
		return "wounded"
	if int(p.realm) > l.c.realm + 1:
		return "far above your fights"
	var w := ceili(float(p.get("went", -1000.0)) + PAUSE - l.c.day)
	return "again in %d days" % w if w > 0 else ""

static func join(l: Life, p: Dictionary) -> String:
	if blocked(l, p) != "":
		return ""
	if not l.world.has("party"):
		l.world["party"] = []
	l.world.party.append({"id": p.id, "until": l.c.day + DAYS})
	p.goal = {"id": "with", "why": "travels with you", "to": "me", "left": 1}
	Souls._note(p, l.c.day, "set out with %s" % l.c.name)
	match Souls.leaning(p):
		"proud": return "\"You need help?\" %s lifts an eyebrow, and then grins. \"Say no more. But when we win, you will tell everybody that it was me!\"" % p.name
		"calm": return "%s finishes the tea, rinses the cup and puts it upside down on the table. \"I am ready,\" you hear. That is all." % p.name
		"cunning": return "\"I get a fifth of the stones, and I choose where we sleep,\" says %s, and has already packed." % p.name
		"humble": return "%s blushes with joy. \"With me? I will not be a burden, I promise!\"" % p.name
	return "\"With you? Any time!\" %s has the weapon on the back before you have finished your sentence. \"Where are we going?\"" % p.name

static func leave(l: Life, id: String, why := "") -> void:
	l.world["party"] = list(l).filter(func(x): return x.id != id)
	var p := Souls.get_soul(l, id)
	if p.is_empty() or p.has("died"):
		return
	p["went"] = l.c.day
	p.loc = l.c.location
	p.goal = {"id": "travel", "why": "on the way home", "to": p.home, "left": 0}
	if why != "":
		l.news.append(why)

## They go where you go. Called when you arrive somewhere and once a month.
static func follow(l: Life) -> void:
	for x in list(l).duplicate():
		var p := Souls.get_soul(l, x.id)
		if p.is_empty() or p.has("died"):
			leave(l, x.id)
		elif l.c.day > float(x.until):
			leave(l, x.id, "%s has to go home. \"Call me when you need me!\"" % p.name)
		else:
			p.loc = l.c.location
			p.goal = {"id": "with", "why": "travels with you", "to": "me", "left": 1}

# ---------------------------------------------------------------- in a fight
## May friends help in this fight?
static func allowed(id: String) -> bool:
	if Life.is_spar(id) or id in ["tribulation", "elder"] or id.begins_with("event:soul_") or id.begins_with("event:exam"):
		return false
	return id.begins_with("hunt") or id.begins_with("king") or id.begins_with("event:")

static func form_of(p: Dictionary) -> String:
	return FORMS[absi(hash("form|" + String(p.id) + String(p.name))) % FORMS.size()]

static func element_of(p: Dictionary) -> String:
	return ELEMENTS[absi(hash("el|" + String(p.id) + String(p.name))) % ELEMENTS.size()]

static func fighters(l: Life) -> Array:
	return souls(l).filter(func(p): return float(p.inj) <= 0.0).map(func(p):
		var s := Cultivation.combat_stats(int(p.realm), int(p.layer))
		return {"id": p.id, "name": p.name, "realm": Cultivation.realm_label(int(p.realm), int(p.layer)), "tier": s.tier, "hp": float(s.hp) * STRENGTH, "power": float(s.power) * STRENGTH, "element": element_of(p), "form": form_of(p),
			"techs": TECHS[form_of(p)], "look": Looks.fighter(p.look, Souls.age(p, l.c.day), Souls.lifespan(p), p.sect, p.rank), "layers": Souls.layers(l, p)})

## After a fight: who fell, who stood. `r.allies` = {id: true if still standing}. Returns lines.
static func after_fight(l: Life, r: Dictionary, stones: int) -> Array:
	var out := []
	var al: Dictionary = r.get("allies", {})
	if al.is_empty():
		return out
	var won: bool = r.get("result", "") == "victory"
	if stones > 0:
		var part := roundi(stones * SHARE)
		for id in al:
			l.c.spirit_stones -= part
			var q := Souls.get_soul(l, id)
			q.stones = int(q.stones) + part
		out.append("Your companions receive their share: %d spirit stones%s." % [part, " each" if al.size() > 1 else ""])
	for id in al:
		var p := Souls.get_soul(l, id)
		if p.is_empty() or p.has("died"):
			continue
		if l.c.day - float(p.get("side_day", -1000.0)) >= 10.0:
			Bonds.remember(l, p, "favour", "me", "You fought side by side.", 0.75)
			p["side_day"] = l.c.day
		if al[id]:
			continue
		if l.rng.randf() < DIES * (0.5 if won else 1.5) and l.c.difficulty != "mortal":
			leave(l, id)
			Souls._die(l, p, l.c.day, "wounds from a fight beside %s" % l.c.name)
			out.append("%s does not get up again. You kneel in the dust and say the name, and say it again. A hand grips your sleeve, and then the grip loosens." % p.name)
			l.c.add_log("%s died fighting beside you." % p.name, true)
			for q in Souls.living(l):
				if int(q.bonds.get(id, 0)) >= 45:
					Bonds.remember(l, q, "harm", "me", "%s died fighting at your side." % p.name, 0.7)
		else:
			p.inj = snappedf(l.rng.randf_range(60.0, 150.0), 0.1)
			leave(l, id)
			out.append("%s is badly wounded and has to be carried home." % p.name)
			Souls._note(p, l.c.day, "was wounded fighting beside %s" % l.c.name)
	return out
