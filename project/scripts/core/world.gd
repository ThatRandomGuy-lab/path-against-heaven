class_name World
extends RefCounted
## M1b world events on the monthly tick. Every world event is announced by rumours first, then happens,
## then leaves an aftermath (Phase 7 §5).

static func month(l: Life) -> void:
	_tide(l)
	_spring(l)

# ---------------------------------------------------------------- Baishou Beast Tide
## About every 4–6 years (the first 2–4 years into a life): rumour 1–2 months ahead, then 2 months of tide.
## While it lasts: hunts on the Qinghe border (Baishou Forest Edge, Iron-Tusk Hills) yield double cores,
## Qinghe City prices rise 20%, and Willow Ferry begs for defenders (an event).
static func _tide(l: Life) -> void:
	var t: Dictionary = l.world.tide
	var d := l.c.day
	match String(t.get("stage", "")):
		"":
			if not t.has("next"):
				t["next"] = d + l.rng.randf_range(2.0, 4.0) * 360.0
			if d >= float(t.next):
				t["stage"] = "rumour"
				t["start"] = d + l.rng.randf_range(30.0, 60.0)
				l.add_rumour("Hunters say the beasts of Baishou Forest are restless. A beast tide is coming to the Qinghe border.")
		"rumour":
			if d >= float(t.start):
				t["stage"] = "active"
				t["end"] = d + 60.0
				l.news.append("The Baishou Beast Tide has begun! Beasts flood the Qinghe border: hunts there yield double cores, and Willow Ferry needs defenders.")
				l.c.add_log("The Baishou Beast Tide broke over the Qinghe border.")
		"active":
			if d >= float(t.end):
				t["stage"] = ""
				t["next"] = d + l.rng.randf_range(4.0, 6.0) * 360.0
				t["count"] = int(t.get("count", 0)) + 1
				var saved := bool(l.world.flags.get("ferry_defended_%d" % int(t.count), false))
				l.add_rumour("The beast tide has ebbed. %s" % ("Willow Ferry still stands, and they speak your name there." if saved else "Willow Ferry counts its dead."))
				l.c.add_log("The beast tide ebbed%s." % (" (you defended Willow Ferry)" if saved else ""))
	l.world.tide = t

static func tide_active(l: Life) -> bool:
	return String(l.world.tide.get("stage", "")) == "active"

static func tide_rumoured(l: Life) -> bool:
	return String(l.world.tide.get("stage", "")) == "rumour"

# ---------------------------------------------------------------- the Spirit Spring
## Some years the hidden spring in Baishou runs with spirit qi for three months (qi density 2.0 there).
static func _spring(l: Life) -> void:
	if l.spring_flowing():
		return
	if l.rng.randf() < 0.012:   # ≈ once every 7 years
		l.world.flags["spring_until"] = l.c.day + 90.0
		l.add_rumour("Hunters swear the hidden Spirit Spring in Baishou runs with qi again. It never lasts long.")
