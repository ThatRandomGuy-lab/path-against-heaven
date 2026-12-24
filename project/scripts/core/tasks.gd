class_name Tasks
extends RefCounted
## Everything you have promised or taken on, in one list (playtest 7, note 4): sect and gate missions, wishes of the city,
## bounties. Each row: {kind, title, who, step, place (a location id or ""), days (-1 = no end), ready, pay}.
## It keeps nothing itself: every system still owns its own state.

static func list(l: Life) -> Array:
	var out := []
	for m in MissionHall.data(l).get("active", []):
		var r := MissionHall.reward(m)
		var pay := []
		if int(r.cp) > 0:
			pay.append("+%d contribution" % int(r.cp))
		if int(r.stones) > 0:
			pay.append("+%d spirit stones" % int(r.stones))
		out.append({"kind": "mission", "title": String(m.title), "who": MissionHall._own(l, m), "step": _cap(MissionHall.where_text(l, m)),
			"place": MissionHall.mark_at(l, m), "days": MissionHall.days_left(l, m), "ready": MissionHall.ready_to_hand_in(l, m), "pay": ", ".join(pay)})
	var w := Wishes.mine(l)
	if not w.is_empty():
		var p := Wishes.person(l, w.role)
		var ready := Wishes.ready(l)
		var step := _cap(Wishes.task(w))
		var place := Wishes.PLACE
		if ready:
			step = "Go back to %s in Qinghe City" % p.name
		elif String(w.kind) == "letter":
			place = String(Wishes.LETTERS[int(w.k)][0])
		elif String(w.kind) == "bring":
			var b: Array = Wishes.BRING[w.role][int(w.k)]
			place = source(l, b[0])
			step = "%s: %d / %d in your storage pouch%s" % [b[0], mini(int(l.c.materials.get(b[0], 0)), int(b[1])), int(b[1]), "" if place == "" else ". Beasts at %s carry it" % WorldMap.loc(place).name]
		out.append({"kind": "wish", "title": "A promise to %s" % p.name, "who": "%s, Qinghe City" % Town.job(p), "step": step, "place": place,
			"days": maxi(0, ceili(float(w.until) - l.c.day)), "ready": ready, "pay": "their thanks"})
	var t := BountyHall.taken(l)
	if t != "":
		var at := String(BountyHall.data(l).where)
		out.append({"kind": "bounty", "title": "Bounty: %s" % BountyHall.TARGETS[t].name, "who": "Wanbao Bounty Hall", "step": "Last seen at %s" % WorldMap.loc(at).get("name", "an unknown place"),
			"place": at, "days": -1, "ready": false, "pay": "%d spirit stones" % int(BountyHall.TARGETS[t].reward)})
	out.sort_custom(func(a, b): return a.ready and not b.ready or (a.ready == b.ready and _end(a) < _end(b)))
	return out

static func _end(t: Dictionary) -> int:
	return 100000 if int(t.days) < 0 else int(t.days)

static func _cap(s: String) -> String:
	return s.substr(0, 1).to_upper() + s.substr(1)

## The tasks that point at this place on the map.
static func at(l: Life, loc: String) -> Array:
	return list(l).filter(func(t): return t.place == loc)

## For buttons: "Tasks", "Tasks (2)", and a mark when one can be handed in.
static func label(l: Life) -> String:
	var all := list(l)
	if all.is_empty():
		return "Tasks"
	return "Tasks (%d)%s" % [all.size(), " ✓" if all.any(func(t): return t.ready) else ""]

static func line(t: Dictionary) -> String:
	return "%s · %s%s" % [t.title, t.step, "" if int(t.days) < 0 else " · %d day%s left" % [int(t.days), "" if int(t.days) == 1 else "s"]]

## The nearest open hunting ground whose beasts carry this material ("" if none).
static func source(l: Life, mat: String) -> String:
	var best := ""
	var days := 1e9
	for g in CombatWorld.GROUNDS:
		var some: bool = mat in CombatWorld.COMMON_MATS or (CombatWorld.GROUNDS[g].pop as Array).any(func(e):
			return int(e[1]) >= 20 and String((CombatWorld.BEAST_DROPS.get(String(e[0]), {}) as Dictionary).get("mat", [""])[0]) == mat)
		if not some or not l.ground_open(g):
			continue
		var loc := Life.ground_location(g)
		var d := 0.0 if loc == l.c.location else float(WorldMap.route(l.c.location, loc).get("days", 1e8))
		if d < days:
			days = d
			best = loc
	return best

## Your own way, below the promises: [heading, line, place].
static func way(l: Life) -> Array:
	var out := []
	if Story.has_gem(l) and Story.saw(l, "gem_awakening"):
		out.append(["The Heaven-Mending Gem", Story.pull(l)])
	var need := MissionHall.exam_needs(l)
	if not MissionHall.next_promotion(l).is_empty():
		out.append(["Next rank in the %s" % l.c.sect, "Still needed: %s." % need if need != "" else "You may take the examination at the Mission Hall."])
	out.append(["Next breakthrough", "Your Qi is ready. Break through at a quiet place." if l.c.base >= l.c.needed() else "%d of %d Qi gathered." % [roundi(l.c.base), roundi(l.c.needed())]])
	for p in Souls.living(l):
		if p.has("loan"):
			out.append(["%s owes you" % p.name, "%d spirit stones, lent %d days ago." % [int(p.loan[0]), int(l.c.day - float(p.loan[1]))]])
	return out
