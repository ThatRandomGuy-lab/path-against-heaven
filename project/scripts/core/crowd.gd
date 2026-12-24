class_name Crowd
extends RefCounted
## DESIGN/38 (L4e): the people behind the people. Every place has its crowd as numbers: mortals, qi (Qi Condensation) and
## found (Foundation Establishment). A stranger you speak to steps out of the crowd and becomes a soul; the forgotten step back.
## State: life.world.crowd = {place: [mortals, qi, found]}; life.world.stranger = {place: day}.

const OLD_START := {"qinghe_city": [48000, 160, 14], "willow_ferry": [900, 6, 0], "qinghe_outskirts": [300, 8, 0], "hunters_camp": [260, 45, 3], "cloudmist_town": [11000, 90, 8],
	"puppet_village": [2300, 40, 3], "wanbao_city": [42000, 420, 46], "qingxu_sect": [700, 430, 32], "xuanji_sect": [900, 690, 58], "xuesha_sect": [600, 520, 44]}
static var START := OLD_START.duplicate(true)   # and the seats of new sects (OwnSect.sync)
const ROOTED := 0.001      # mortals who find a root in a year
const CAP := 320           # cultivators in full, at most
const WAIT := 10.0         # days between two strangers in one place

static func state(l: Life) -> Dictionary:
	if not l.world.has("crowd"):
		var d := {}
		for id in START:
			d[id] = (START[id] as Array).duplicate()
		l.world["crowd"] = d
	OwnSect.sync(l)
	for id in START:
		if not l.world.crowd.has(id):
			l.world.crowd[id] = (START[id] as Array).duplicate()
	return l.world.crowd

static func at(l: Life, loc: String) -> Array:
	return state(l).get(loc, [0, 0, 0])

static func total(l: Life) -> int:
	return state(l).values().reduce(func(a, x): return a + int(x[1]) + int(x[2]), 0)

static func of_sect(l: Life, sect: String) -> int:
	var x := at(l, Souls.SECTS.get(sect, ""))
	return int(x[1]) + int(x[2])

## How full a sect is compared with its first year: its fields and tribute grow with it.
static func size(l: Life, sect: String) -> float:
	var x: Array = START[Souls.SECTS[sect]]
	return clampf(of_sect(l, sect) / float(int(x[1]) + int(x[2])), 0.3, 2.0)

# ---------------------------------------------------------------- a year
static func year(l: Life, r: RandomNumberGenerator) -> void:
	var s := state(l)
	var new_ones := {}   # region: people with a root
	for id in START:
		var x: Array = s[id]
		var burned := World.burned(l, id)
		x[0] = maxi(20, roundi(lerpf(float(x[0]), float(START[id][0]), 0.05) * r.randfn(1.0, 0.01) * (0.8 if burned else 1.0)))
		var reg := String(WorldMap.loc(id).region)
		new_ones[reg] = float(new_ones.get(reg, 0.0)) + float(x[0]) * ROOTED
	for id in START:
		var x: Array = s[id]
		var full := float(START[id][1])
		var sect = Souls.SECTS.find_key(id)
		if sect != null:   # a good name and a full treasury draw people, a dark name and hunger drive them away
			full *= clampf(1.0 + float(Sects.state(l)[sect].name) / 160.0 + {"rich": 0.2, "poor": -0.3, "steady": 0.0}[Sects.mood(l, sect)], 0.4, 1.7)
		var come := float(new_ones.get(String(WorldMap.loc(id).region), 0.0)) * (0.6 if sect != null else 0.4 * float(x[0]) / maxf(1.0, float(new_ones.get(String(WorldMap.loc(id).region), 1.0)) / ROOTED))
		var q := float(x[1])
		var up := q * r.randf_range(0.001, 0.004)
		q += come * 0.3 + (full - q) * 0.08 - q * r.randf_range(0.0, 0.03) - up
		if World.tide_active(l) and String(WorldMap.loc(id).region) == "qinghe" or World.burned(l, id):
			q *= 0.88
		x[1] = maxi(4, roundi(q))
		x[2] = maxi(0, _round(float(x[2]) + up - float(x[2]) * 0.012 + (float(START[id][2]) - float(x[2])) * 0.03, r))
	fold(l)

static func _round(v: float, r: RandomNumberGenerator) -> int:
	return floori(v) + (1 if r.randf() < v - floorf(v) else 0)

## Too many to follow: those you never met, without a close friend or an office, step back into the crowd.
static func fold(l: Life) -> void:
	var live := Souls.living(l)
	var over := live.size() - CAP
	if over <= 0:
		return
	var busy: Array = (Contest.data(l).get("field", []) as Array).duplicate()
	busy.append_array(Sects.state(l).values().map(func(x): return x.head))
	var dull := live.filter(func(p): return float(p.met) < 0.0 and int(p.realm) <= 2 and not p.get("star", false) and not p.has("fix") and not p.has("bet") and not busy.has(p.id) and not (p.bonds as Dictionary).values().any(func(n): return absi(int(n)) >= 45))
	dull.sort_custom(func(a, b): return Souls.power(a) < Souls.power(b))
	for p in dull.slice(0, over):
		var home := String(p.home)
		if state(l).has(home):
			state(l)[home][int(p.realm)] = int(state(l)[home][int(p.realm)]) + 1
		(l.world.souls.list as Dictionary).erase(p.id)

# ---------------------------------------------------------------- a stranger
static func waits(l: Life) -> float:
	return maxf(0.0, float((l.world.get("stranger", {}) as Dictionary).get(l.c.location, -1000.0)) + WAIT - l.c.day)

static func can_speak(l: Life) -> bool:
	return int(at(l, l.c.location)[1]) > 4

## Somebody steps out of the crowd. Always an adult.
static func stranger(l: Life) -> Dictionary:
	if not can_speak(l) or waits(l) > 0.0:
		return {}
	var loc := l.c.location
	var x: Array = state(l)[loc]
	var r := Souls.dice(l, "stranger|%s|%d" % [loc, floori(l.c.day)])
	var sect = Souls.SECTS.find_key(loc)
	var up := int(x[2]) > 0 and r.randf() < float(x[2]) / float(int(x[1]) + int(x[2]))
	Souls.state(l)
	var p := Souls._add(l, "met|%s|%d" % [loc, floori(l.c.day)], sect if sect != null else "", 2 if up else 1, r.randi_range(0, 2) if up else r.randi_range(1, 12), 45.0 if up else 18.5, 110.0 if up else 48.0, l.c.day)
	p.home = loc
	p.loc = loc
	x[2 if up else 1] = int(x[2 if up else 1]) - 1
	if not l.world.has("stranger"):
		l.world["stranger"] = {}
	l.world.stranger[loc] = l.c.day
	return p

# ---------------------------------------------------------------- words
static func words(l: Life, loc: String) -> String:
	if not START.has(loc):
		return ""
	var x := at(l, loc)
	var known := Souls.where(l, loc).size()
	var cu := int(x[1]) + int(x[2]) + known
	if loc in Souls.SECTS.values():
		return "%s disciples live on this mountain, and %s servants and craftsmen work for them." % [_n(cu), _n(int(x[0])).to_lower()]
	return "%s people live here, and %s of them are cultivators." % [_n(int(x[0]) + cu), _n(cu)]

## "about 48,000"
static func _n(v: int) -> String:
	var k := 1000 if v >= 10000 else 100 if v >= 1000 else 10 if v >= 60 else 1
	var t := str(roundi(v / float(k)) * k)
	return ("About " if k > 1 else "") + (t if t.length() < 4 else t.left(t.length() - 3) + "," + t.right(3))
