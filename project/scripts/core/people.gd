class_name People
extends RefCounted
## M1b.3 E (DESIGN/20): the twelve named people of the three sects, what they think of you, and personality 性情.
## State lives in life.world: "people" {id: {...}}, "persona" {axis: -100..100}, "people_meta" {...}. All of it is
## made when first needed, so older saves work. Uses its own dice: a life's other rolls stay as they were.

## Personality pairs: + is the first word, - the second.
const AXES := ["righteous", "calm", "honest", "proud", "loyal"]
const OPPOSITE := {"righteous": "ruthless", "calm": "hot", "honest": "cunning", "proud": "humble", "loyal": "free"}
const WORD := {"righteous": "Righteous", "ruthless": "Ruthless", "calm": "Calm", "hot": "Hot-blooded", "honest": "Honest",
	"cunning": "Cunning", "proud": "Proud", "humble": "Humble", "loyal": "Loyal", "free": "Free"}
const CN := {"righteous": "正", "ruthless": "狠", "calm": "静", "hot": "烈", "honest": "诚", "cunning": "诡", "proud": "傲",
	"humble": "谦", "loyal": "忠", "free": "逸"}
const KNOWN := 25.0            # a trait this strong is known, and opens special choices

## p: righteous, calm, honest, proud, loyal. at: [realm, layer] when your story starts; cap: how far they get alone;
## years: years per step. spar: encounter kind ("" = never spars). love: gift kinds; tone: +liked / -disliked.
const LIST := {
	"old_liu": {"name": "Old Liu", "zh": "老刘", "title": "Gatekeeper", "sect": "Qingxu Sect", "g": "m", "age": 71, "p": [40, 45, 20, -50, 90],
		"at": [1, 1], "cap": [1, 1], "years": 99.0, "spar": true, "love": ["stones"], "tone": {"plain": 1, "listen": 1, "flatter": -1}, "gate": true,
		"help": "insight", "about": "The gatekeeper of the Qingxu Sect. He drinks from morning to evening, and he is waiting for somebody."},
	"su_wan": {"name": "Su Wan", "zh": "苏婉", "title": "Servant disciple", "sect": "Qingxu Sect", "g": "f", "age": 19, "p": [60, 20, 50, -40, 60],
		"at": [1, 2], "cap": [1, 12], "years": 0.5, "spar": true, "love": ["herb", "pill"], "tone": {"listen": 1, "plain": 1, "challenge": -1},
		"help": "herbs", "about": "A servant girl of the Qingxu Sect. She works for two, and she is looking for her lost brother."},
	"zhou_hao": {"name": "Zhou Hao", "zh": "周豪", "title": "Outer disciple, Elder Fang's nephew", "sect": "Qingxu Sect", "g": "m", "age": 22, "p": [-35, -55, -20, 70, 10],
		"at": [1, 9], "cap": [2, 0], "years": 0.7, "spar": true, "love": ["stones", "pill"], "tone": {"flatter": 1, "challenge": 1, "listen": -1},
		"help": "cp", "about": "A young master of the Qingxu Sect. His uncle is Elder Fang, and he lets nobody forget it."},
	"fang_ji": {"name": "Elder Fang Ji", "zh": "方忌", "title": "Elder of the Law Hall", "sect": "Qingxu Sect", "g": "m", "age": 190, "p": [-70, 60, -80, 35, -30],
		"at": [3, 0], "cap": [3, 1], "years": 30.0, "spar": true, "love": ["trophy"], "tone": {"flatter": 1, "listen": 1, "plain": -1},
		"help": "pill", "about": "The elder of the Law Hall. Everybody praises his justice, and he knows every servant by name.", "elder": true},
	"shen_lan": {"name": "Elder Shen Lan", "zh": "沈岚", "title": "Your master in the sect", "sect": "Xuanji Sect", "g": "f", "age": 60, "p": [60, 65, 35, 20, 40],
		"at": [3, 0], "cap": [3, 2], "years": 15.0, "spar": true, "love": ["herb"], "tone": {"plain": 1, "listen": 1, "flatter": -1},
		"help": "insight", "about": "The greatest formation master of the Xuanji Sect. For eight years she has taken no disciple.", "elder": true},
	"bai_ruxue": {"name": "Bai Ruxue", "zh": "白如雪", "title": "Senior sister", "sect": "Xuanji Sect", "g": "f", "age": 28, "p": [35, 70, 55, 75, 50],
		"at": [2, 2], "cap": [3, 0], "years": 4.0, "spar": true, "love": ["pill"], "tone": {"listen": 1, "plain": 1, "flatter": -1},
		"help": "insight", "about": "The first sword of the inner sect. When she enters the training ground, frost covers the stones."},
	"xiao_chengfeng": {"name": "Xiao Chengfeng", "zh": "萧乘风", "title": "Core disciple", "sect": "Xuanji Sect", "g": "m", "age": 29, "p": [10, -30, 15, 80, -10],
		"at": [2, 1], "cap": [3, 0], "years": 4.0, "spar": true, "love": ["trophy"], "tone": {"challenge": 1, "plain": 1, "flatter": -1},
		"help": "cp", "about": "The greatest genius of the Xuanji Sect, until you came."},
	"qin_wuya": {"name": "Patriarch Qin Wuya", "zh": "秦无涯", "title": "Patriarch", "sect": "Xuanji Sect", "g": "m", "age": 1100, "p": [-60, 85, -85, 30, -40],
		"at": [4, 2], "cap": [4, 2], "years": 99.0, "spar": false, "love": ["herb"], "tone": {"flatter": 1, "listen": 1, "challenge": -1},
		"help": "fine_pill", "about": "The Patriarch of the Xuanji Sect, eight hundred years old. He loves talented children.", "elder": true},
	"granny_mei": {"name": "Granny Mei", "zh": "梅婆婆", "title": "Seamstress of the west yard", "sect": "Xuesha Sect", "g": "f", "age": 400, "p": [45, 40, 10, -20, 70],
		"at": [3, 2], "cap": [3, 2], "years": 99.0, "spar": false, "love": ["herb", "stones"], "tone": {"listen": 1, "plain": 1, "challenge": -1}, "gate": true,
		"help": "heal", "about": "The seamstress of the Xuesha Sect. She lost her legs, and she is kind to everybody."},
	"chi_yao": {"name": "Chi Yao", "zh": "赤瑶", "title": "Puppet mistress", "sect": "Xuesha Sect", "g": "f", "age": 140, "p": [-45, 15, -60, 45, -70],
		"at": [3, 1], "cap": [3, 3], "years": 12.0, "spar": true, "love": ["trophy", "stones"], "tone": {"flatter": 1, "challenge": 1, "listen": -1},
		"help": "stones", "about": "The puppet mistress of the Xuesha Sect. She calls her puppets her children.", "elder": true},
	"xue_lang": {"name": "Xue Lang", "zh": "血狼", "title": "Inner disciple", "sect": "Xuesha Sect", "g": "m", "age": 27, "p": [-75, -70, 25, 65, -30],
		"at": [2, 0], "cap": [2, 3], "years": 5.0, "spar": true, "love": ["trophy"], "tone": {"challenge": 1, "plain": 1, "flatter": -1},
		"help": "cp", "about": "The last one of forty who came to the Xuesha Sect in the same year. People say that he killed his only friend."},
	"ku_rong": {"name": "Sect Master Ku Rong", "zh": "枯荣", "title": "Sect Master", "sect": "Xuesha Sect", "g": "m", "age": 900, "p": [-95, 80, 10, 50, -50],
		"at": [4, 1], "cap": [4, 1], "years": 99.0, "spar": false, "love": ["trophy"], "tone": {"listen": 1, "plain": 1, "challenge": -1},
		"help": "fine_pill", "about": "The lord of the Xuesha Sect. He loves beauty, and he wants to make it eternal.", "elder": true},
}
## DESIGN/27: what they look like, from the same parts as everybody; hair, robe and beard of their own. `show` moves the age
## you see by a share of the lifespan (a cultivator may look older or younger than the years say); it never goes under 18.
const LOOK := {
	"old_liu": {"face": "gentle", "skin": 0.45, "hair": ["liu_knot", "dbdbe0"], "eyes": "4d3320", "robe": ["liu", "a87f6b"], "beard": "full", "mark": "red_nose", "show": 0.25},
	"su_wan": {"face": "plain", "skin": 0.3, "hair": ["suwan_braid", "5c3824"], "eyes": "805a24", "robe": ["village", "dbe0eb"]},
	"zhou_hao": {"face": "rough", "skin": 0.3, "hair": ["zhou_crown", "333040"], "eyes": "4d3321", "robe": ["zhou", "bdd6ff"]},
	"fang_ji": {"face": "calm", "skin": 0.3, "hair": ["fang_cap", "8c8c99"], "eyes": "3a3440", "robe": ["fang", "ffffff"], "beard": "fang", "show": 0.16},
	"shen_lan": {"face": "calm", "skin": 0.2, "hair": ["shen_bun", "2b3338"], "eyes": "6b7a86", "robe": ["shen", "ccf2e0"], "show": 0.26},
	"bai_ruxue": {"face": "proud", "skin": 0.05, "hair": ["bai_pins", "dbe6ff"], "eyes": "4d6b99", "robe": ["bai", "e0f0ff"]},
	"xiao_chengfeng": {"face": "sharp", "skin": 0.15, "hair": ["xiao_crown", "26242e"], "eyes": "80592a", "robe": ["xiao", "fff0d0"]},
	"qin_wuya": {"face": "gentle", "skin": 0.15, "hair": ["qin_long", "f2f2f7"], "eyes": "4d4238", "robe": ["qin", "ffffff"], "beard": "long"},
	"granny_mei": {"face": "gentle", "skin": 0.3, "hair": ["mei_bun", "ccccd1"], "eyes": "805a30", "robe": ["mei", "ffffff"]},
	"chi_yao": {"face": "proud", "skin": 0.0, "hair": ["chi_lilies", "1f1a21"], "eyes": "8c2424", "robe": ["chi", "ffffff"], "show": -0.08},
	"xue_lang": {"face": "rough", "skin": 0.4, "hair": ["xue_mane", "731f1a"], "eyes": "8c5a24", "robe": ["xue", "ffffff"], "mark": "claws", "show": 0.05},
	"ku_rong": {"face": "sharp", "skin": 0.0, "hair": ["ku_thorns", "2e2933"], "eyes": "8c1a1a", "robe": ["ku", "ffffff"], "show": -0.38},
}
const MOODS := ["cheerful", "calm", "tired", "troubled", "angry"]
const MOOD_GAIN := {"cheerful": 1.4, "calm": 1.1, "tired": 0.8, "troubled": 1.0, "angry": 0.5}
const TONES := {"plain": ["Speak plainly", "honest"], "flatter": ["Flatter", "cunning"], "listen": ["Listen", "calm"], "challenge": ["Challenge", "proud"]}
const MONTH := 30.0
const HELP_AT := 45.0
const HELP_EVERY := 360.0
const ENEMY_AT := -60.0
const PEACE_STONES := 60

# ---------------------------------------------------------------- state
static func _own_rng(l: Life, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%s|%s|%.2f" % [l.c.name, salt, l.c.day + l.c.birth_day])
	return r

static func persona_of(l: Life) -> Dictionary:
	if not l.world.has("persona"):
		l.world["persona"] = {}
	return l.world.persona

## Your lean toward a trait, 0..100 or below ("ruthless" is the other end of "righteous").
static func persona(l: Life, trait_name: String) -> float:
	if AXES.has(trait_name):
		return float(persona_of(l).get(trait_name, 0.0))
	for a in AXES:
		if OPPOSITE[a] == trait_name:
			return -float(persona_of(l).get(a, 0.0))
	return 0.0

static func shift(l: Life, trait_name: String, n: float) -> void:
	for a in AXES:
		if a == trait_name or OPPOSITE[a] == trait_name:
			var d := n if a == trait_name else -n
			persona_of(l)[a] = clampf(float(persona_of(l).get(a, 0.0)) + d, -100.0, 100.0)

## The traits you are known for, strongest first: ["cunning", "calm"].
static func known_traits(l: Life) -> Array:
	var out := []
	for a in AXES:
		var v := float(persona_of(l).get(a, 0.0))
		if absf(v) >= KNOWN:
			out.append([absf(v), a if v > 0.0 else OPPOSITE[a]])
	out.sort_custom(func(x, y): return x[0] > y[0])
	return out.map(func(x): return x[1])

static func state(l: Life, id: String) -> Dictionary:
	if not l.world.has("people"):
		l.world["people"] = {}
		l.world["people_from"] = l.c.day
	var all: Dictionary = l.world.people
	if not all.has(id):
		all[id] = {"op": 0.0, "mood": "calm", "scene": 0, "scene_day": -1000.0, "talk": -1000.0, "gift": -1000.0, "spar": -1000.0,
			"help": -1000.0, "mem": [], "said": 0, "met": false}
	return all[id]

static func opinion(l: Life, id: String) -> float:
	return float(state(l, id).op) if LIST.has(id) else 0.0

static func attitude(op: float) -> String:
	if op <= ENEMY_AT: return "Sworn enemy"
	if op <= -25.0: return "Hostile"
	if op < -5.0: return "Cool"
	if op < 20.0: return "Neutral"
	if op < 45.0: return "Friendly"
	if op < 75.0: return "Trusted"
	return "Close"

static func is_enemy(l: Life, id: String) -> bool:
	return opinion(l, id) <= ENEMY_AT

## How well your nature fits theirs: kind acts count ×0.6 .. ×1.4 (insults the other way round).
static func fit(l: Life, id: String) -> float:
	var p: Array = LIST[id].p
	var dot := 0.0
	var sum := 0.0
	for i in AXES.size():
		dot += float(p[i]) * float(persona_of(l).get(AXES[i], 0.0)) / 100.0
		sum += absf(float(p[i]))
	return clampf(1.0 + 1.2 * dot / sum, 0.6, 1.4)

## Change an opinion; returns what it really changed by.
static func like(l: Life, id: String, n: float) -> float:
	if not LIST.has(id):
		return 0.0
	var s := state(l, id)
	var f := fit(l, id)
	var before := float(s.op)
	s.op = clampf(before + n * (f if n > 0.0 else 2.0 - f), -100.0, 100.0)
	return float(s.op) - before

static func remember(l: Life, id: String, text: String) -> void:
	var m: Array = state(l, id).mem
	m.append([l.c.day, text])
	while m.size() > 8:
		m.pop_front()

# ---------------------------------------------------------------- who is where
static func steps(realm: int, layer: int) -> int:
	return layer if realm == 1 else Cultivation.QC_LAYERS + (realm - 2) * 4 + layer + 1

static func realm_of(l: Life, id: String) -> Array:
	var d: Dictionary = LIST[id]
	var years := (l.c.day - float(l.world.get("people_from", l.c.day))) / Cultivation.DAYS_PER_YEAR
	var n := mini(steps(d.at[0], d.at[1]) + int(years / float(d.years)), steps(d.cap[0], d.cap[1]))
	if n <= Cultivation.QC_LAYERS:
		return [1, n]
	n -= Cultivation.QC_LAYERS + 1
	return [2 + n / 4, n % 4]

static func age_of(l: Life, id: String) -> int:
	state(l, id)
	return int(LIST[id].age) + int((l.c.day - float(l.world.get("people_from", l.c.day))) / Cultivation.DAYS_PER_YEAR)

## Their description for the people kit.
static func look(id: String) -> Dictionary:
	var d: Dictionary = LOOK[id]
	return {"gender": "male" if LIST[id].g == "m" else "female", "body": {}, "skin": d.skin, "hair": {"id": d.hair[0], "col": d.hair[1]}, "face": d.face,
		"eyes": {"id": "almond", "col": d.eyes}, "robe": {"id": d.robe[0], "col": d.robe[1]}, "beard": d.get("beard", ""), "mark": d.get("mark", ""), "jewel": "", "own": []}

## Their portrait today: they grow old with the years, as you do.
static func layers(l: Life, id: String) -> Array:
	var span := Cultivation.lifespan(realm_of(l, id)[0])
	return PersonLook.portrait(look(id), maxf(Looks.ADULT_AGE, age_of(l, id) + float(LOOK[id].get("show", 0.0)) * span), span)

static func sect_at(loc: String) -> String:
	return String(SectExam.EXAMS[loc].sect) if SectExam.EXAMS.has(loc) else ""

static func member_here(l: Life) -> bool:
	return l.c.sect != "" and sect_at(l.c.location) == l.c.sect

## The people you can see here: your own sect's four, or only the one at the gate for an outsider.
static func here(l: Life) -> Array:
	var sect := sect_at(l.c.location)
	if sect == "":
		return []
	return LIST.keys().filter(func(id): return LIST[id].sect == sect and (l.c.sect == sect or LIST[id].get("gate", false)) and not l.world.flags.get("away_" + id, false))

static func waiting(l: Life, action: String, id: String) -> int:
	var every := HELP_EVERY if action == "help" else MONTH
	return maxi(0, ceili(float(state(l, id)[action]) + every - l.c.day))

# ---------------------------------------------------------------- what you can do
## Talk in a tone. Returns {text, change}.
static func talk(l: Life, id: String, tone: String) -> Dictionary:
	if waiting(l, "talk", id) > 0:
		return {"text": "", "change": 0.0}
	var s := state(l, id)
	var d: Dictionary = LIST[id]
	s.talk = l.c.day
	s.met = true
	var taste := int((d.tone as Dictionary).get(tone, 0))
	var g: float = {1: 5.0, 0: 2.0, -1: -3.0}[taste]
	if g > 0.0:
		g *= float(MOOD_GAIN[s.mood])
		if float(s.op) <= -25.0:
			g *= 0.4   # words alone do not mend much
	elif s.mood == "angry":
		g *= 1.5
	var ch := like(l, id, g)
	shift(l, TONES[tone][1], 2.0)
	var line := PeopleText.line(id, "cold" if float(s.op) < -5.0 else ("warm" if float(s.op) >= HELP_AT else "plain"), int(s.said))
	s.said = int(s.said) + 1
	return {"text": "%s\n\n%s" % [line, PeopleText.reply(id, taste)], "change": ch}

## What you could give now: [[kind, item, label], ...].
static func gifts(l: Life) -> Array:
	var out := []
	var n := stone_gift(l)
	if l.c.spirit_stones >= n:
		out.append(["stones", "", "%d spirit stones" % n])
	for it in ["qi_gathering", "healing_pill", "layer_pill"]:
		if int(l.c.items.get(it, 0)) > 0:
			out.append(["pill", it, String(Cultivation.HUB_ITEMS[it].name)])
	if int(l.c.items.get("tempering_herbs", 0)) > 0:
		out.append(["herb", "tempering_herbs", "Tempering Bath Herbs"])
	var best := ""
	for m in l.c.materials:
		if int(l.c.materials[m]) > 0 and Cultivation.MATERIAL_PRICES.has(m) and (best == "" or Cultivation.MATERIAL_PRICES[m] > Cultivation.MATERIAL_PRICES[best]):
			best = m
	if best != "":
		out.append(["trophy", best, best])
	return out

static func stone_gift(l: Life) -> int:
	return 20 if l.c.realm <= 1 else 100

static func give(l: Life, id: String, kind: String, item: String) -> Dictionary:
	if waiting(l, "gift", id) > 0:
		return {"text": "", "change": 0.0}
	match kind:
		"stones":
			if l.c.spirit_stones < stone_gift(l):
				return {"text": "", "change": 0.0}
			l.c.spirit_stones -= stone_gift(l)
		"pill", "herb":
			if int(l.c.items.get(item, 0)) <= 0:
				return {"text": "", "change": 0.0}
			l.c.items[item] = int(l.c.items[item]) - 1
		"trophy":
			if int(l.c.materials.get(item, 0)) <= 0:
				return {"text": "", "change": 0.0}
			l.c.materials[item] = int(l.c.materials[item]) - 1
	var s := state(l, id)
	s.gift = l.c.day
	s.met = true
	var loved: bool = (LIST[id].love as Array).has(kind)
	var ch := like(l, id, 9.0 if loved else 4.0)
	var what: String = "spirit stones" if kind == "stones" else (Cultivation.HUB_ITEMS[item].name if Cultivation.HUB_ITEMS.has(item) else item)
	remember(l, id, "You gave them %s." % what)
	return {"text": PeopleText.gift(id, loved), "change": ch}

static func can_spar(l: Life, id: String) -> bool:
	return bool(LIST[id].spar) and waiting(l, "spar", id) == 0 and not is_enemy(l, id) and l.c.injury_days <= 0.0

static func spar_encounter(id: String) -> String:
	return "spar_" + id

## Called by Life.apply_fight for every "spar_<id>" fight.
static func after_spar(l: Life, id: String, won: bool) -> String:
	var s := state(l, id)
	s.spar = l.c.day
	s.met = true
	var pride := float(LIST[id].p[3])
	var n := 4.0
	if won and pride >= 40.0:
		n = -3.0 if id in ["zhou_hao", "xue_lang"] else 6.0   # the vain hate losing; the truly proud respect it
	elif not won:
		n = 3.0
	like(l, id, n)
	remember(l, id, "You sparred, and %s." % ("you won" if won else "they won"))
	return PeopleText.spar(id, won)

static func can_help(l: Life, id: String) -> bool:
	return opinion(l, id) >= HELP_AT and waiting(l, "help", id) == 0

static func ask_help(l: Life, id: String) -> String:
	if not can_help(l, id):
		return ""
	state(l, id).help = l.c.day
	remember(l, id, "They did you a favour.")
	var c := l.c
	var what := ""
	match String(LIST[id].help):
		"insight":
			var b := GoldenCore.lesson_bar(c) * 0.12
			c.base = minf(c.base + b, c.needed() * 1.5)
			what = "Cultivation base +%d." % roundi(b)
		"herbs":
			c.items["tempering_herbs"] = int(c.items.get("tempering_herbs", 0)) + 2
			what = "Tempering Bath Herbs ×2."
		"cp":
			c.contribution += 30
			what = "Contribution +30."
		"pill":
			c.items["qi_gathering"] = int(c.items.get("qi_gathering", 0)) + 2
			what = "Qi Gathering Pill ×2."
		"fine_pill":
			c.items["pure_heart_pill"] = int(c.items.get("pure_heart_pill", 0)) + 1
			what = "Pure Heart Pill ×1."
		"heal":
			c.injury_days = 0.0
			c.items["healing_pill"] = int(c.items.get("healing_pill", 0)) + 1
			what = "Any injury is healed, and you take a Meridian Healing Pill with you."
		"stones":
			c.spirit_stones += 80
			what = "Spirit stones +80."
	return "%s\n\n%s" % [PeopleText.TEXT[id].help, what]

static func turn_on(l: Life, id: String) -> String:
	var s := state(l, id)
	s.op = minf(float(s.op), -75.0)
	s.met = true
	shift(l, "ruthless", 4.0)
	shift(l, "free", 4.0)
	remember(l, id, "You turned on them.")
	l.c.add_log("Made an enemy of %s." % LIST[id].name, true)
	return PeopleText.TEXT[id].enemy

static func make_peace(l: Life, id: String) -> String:
	if not is_enemy(l, id) or l.c.spirit_stones < PEACE_STONES or waiting(l, "gift", id) > 0:
		return ""
	l.c.spirit_stones -= PEACE_STONES
	var s := state(l, id)
	s.gift = l.c.day
	s.op = -40.0
	shift(l, "humble", 5.0)
	remember(l, id, "You bowed first and paid for the peace.")
	return "You bow first, and you put %d spirit stones on the table. %s looks at them, and at you, for a long time. At last the stones are taken. You are not friends. But for this month nobody will wait for you in the dark." % [PEACE_STONES, LIST[id].name]

# ---------------------------------------------------------------- the month
static func month(l: Life) -> void:
	if l.c.sect == "":
		return
	var seen: Dictionary = l.world.get("people_seen", {})
	var now := {"rank": Cultivation.rank_order(l.c.rank), "realm": l.c.realm, "shown": l.c.shown_root}
	for id in LIST:
		var d: Dictionary = LIST[id]
		if d.sect != l.c.sect:
			continue
		var s := state(l, id)
		var r := _own_rng(l, id)
		var w := {"cheerful": 1.0 + maxf(0.0, float(s.op)) / 50.0, "calm": 1.0 + maxf(0.0, float(d.p[1])) / 40.0, "tired": 0.8, "troubled": 0.7,
			"angry": 0.3 + maxf(0.0, -float(d.p[1])) / 60.0 + maxf(0.0, -float(s.op)) / 60.0}
		var roll := r.randf() * (float(w.cheerful) + float(w.calm) + float(w.tired) + float(w.troubled) + float(w.angry))
		for m in MOODS:
			roll -= float(w[m])
			if roll <= 0.0:
				s.mood = m
				break
		if not seen.is_empty() and s.met:
			_react(l, id, seen, now)
		if is_enemy(l, id) and r.randf() < 0.12:
			_strike(l, id, r)
	l.world["people_seen"] = now

## They notice your rises, and a root that turns out to be better than you said.
static func _react(l: Life, id: String, seen: Dictionary, now: Dictionary) -> void:
	var rival := id in ["zhou_hao", "xiao_chengfeng", "xue_lang"]
	if int(now.rank) > int(seen.rank):
		like(l, id, -4.0 if rival else 3.0)
		remember(l, id, "You rose in rank, and they noticed.")
	if int(now.realm) > int(seen.realm):
		like(l, id, -5.0 if rival else 5.0)
		remember(l, id, "They felt your breakthrough from across the mountain.")
	if int(seen.shown) > 0 and int(now.shown) == 0:
		like(l, id, -8.0 if float(LIST[id].p[2]) >= 30.0 else 2.0)
		remember(l, id, "They learned that you had hidden your root.")

static func _strike(l: Life, id: String, r: RandomNumberGenerator) -> void:
	var nm := String(LIST[id].name)
	if r.randf() < 0.5 and l.c.contribution > 0:
		var n := mini(l.c.contribution, 5 + r.randi() % 11)
		l.c.contribution -= n
		l.news.append("Somebody has slandered you before the Mission Hall. You lose %d contribution points, and when you meet %s, you see a cold smile." % [n, nm])
	else:
		l.c.injury_days = maxf(l.c.injury_days, 10.0)
		l.news.append("At night a step breaks under your foot on the mountain stairs, and you fall. Somebody had loosened it, and %s was seen nearby. You are injured for ten days." % nm)

# ---------------------------------------------------------------- the scenes
static func scene_id(id: String, n: int) -> String:
	return "%s_%d" % [id, n]

## The next scene with this person: {id, title, visit, why} (why "" = it can start now); {} after the last one.
static func next_scene(l: Life, id: String) -> Dictionary:
	var s := state(l, id)
	var sid := scene_id(id, int(s.scene) + 1)
	var e: Dictionary = Director.index().get(sid, {})
	if e.is_empty():
		return {}
	var why := ""
	if l.c.sect != LIST[id].sect and not bool(e.get("open", false)):
		why = "They only speak of it to members of the %s." % LIST[id].sect
	elif is_enemy(l, id) and not bool(LIST[id].get("elder", false)):
		why = "They will not speak to you."
	elif float(s.op) < float(e.get("like", -100)):
		why = "They do not trust you enough yet."
	elif l.c.realm <= 1 and l.c.layer < int(e.get("layer", 0)):
		why = "Not before %s." % Cultivation.realm_label(1, int(e.layer))
	elif int(s.scene) > 0 and l.c.day - float(s.scene_day) < float(e.get("gap", 30)):
		why = "Some time has to pass."
	elif not Director.cond_ok(l, String(e.cond)):
		why = "Not yet."
	return {"id": sid, "title": String(e.title), "visit": bool(e.get("visit", false)), "why": why}

## The event player calls this when a person's scene starts.
static func begin_scene(l: Life, sid: String) -> void:
	var id := sid.substr(0, sid.rfind("_"))
	if not LIST.has(id):
		return
	var s := state(l, id)
	s.scene = maxi(int(s.scene), int(sid.substr(sid.rfind("_") + 1)))
	s.scene_day = l.c.day
	s.met = true
	Director.record(l, sid)
	remember(l, id, "%s." % String(Director.index().get(sid, {}).get("title", "")))

## A visit: someone comes to you at the hub, at most once a month. Returns the scene's id or "".
static func take_visit(l: Life) -> String:
	if not member_here(l) or l.c.day - float(l.world.get("people_visit", -1000.0)) < MONTH:
		return ""
	var ready := []
	for id in here(l):
		var n := next_scene(l, id)
		if not n.is_empty() and n.visit and n.why == "":
			ready.append(n.id)
	if ready.is_empty():
		return ""
	l.world["people_visit"] = l.c.day
	return ready[_own_rng(l, "visit").randi() % ready.size()]

## How many people here have something to say (for the hub button).
static func callers(l: Life) -> int:
	return here(l).filter(func(id):
		var n := next_scene(l, id)
		return not n.is_empty() and not n.visit and n.why == "").size()
