extends RefCounted
## M1b.2c 1.8 balance bot (DESIGN/15 §3): one Qi Condensation life from creation to Foundation, with the real
## play time each action costs. Used by test_life_balance.gd (per start, rolled characters) and
## test_life_balance_tiers.gd (a fixed representative root per tier).
##
## The player it models is sensible, not a cheat:
##  - it breaks through as soon as a bar is full, and takes the Foundation tribulation at the QC 15 peak with
##    a Foundation Pill; a failed tribulation is suffered as the game rules it;
##  - at the QC peak without pill money it hunts the nearest ground it may enter, or rests off an injury:
##    it never sits in seclusion at the peak while short of money;
##  - it secludes 3 months at a time, the same chunk for every root (no 1.5-year shortcut for weak roots);
##  - it buys Qi Gathering Pills only when one 3-month seclusion would not fill the bar and the Foundation
##    Pill money is already safe;
##  - between seclusions it hunts every other action ("fights are the fun part"), at the ground that suits
##    its realm, and fights the ground's king when it is strong enough.
##
## Luck is paired (common random numbers): hunt results, king challenges, far-hunt coin flips and tribulation
## results each draw from their own stream seeded from the life's seed, so for a given seed every root tier
## and every start faces the same streak of luck. Differences between them are root speed and start cost,
## not a lucky tribulation or a lost hunt.

const LIVES_PER_START := 20
const SEC_FIGHT := 120.0      # real seconds per fight
const SEC_SECLUDE := 22.0     # per seclusion (dialog + time-lapse)
const SEC_BREAK := 8.0
const SEC_TRIB := 240.0
const SEC_MISC := 10.0        # store / items visits, a rest
const SEC_LEG := 4.0          # one road leg on the map
const STARTS := ["qingxu", "xuanji", "xuesha", "wanderer"]
const CHUNK_YEARS := 0.25     # 3 months of seclusion between hunts
const CHUNK_DAYS := CHUNK_YEARS * 360.0
const SKIP_FAR_HUNTS := true   # a far ground (>20 road days) is hunted only half the time
const REST_WHEN_INJURED := true   # rest off an injury before secluding (seclusion gains are halved while hurt)
const TIERS := ["Heavenly single", "Earth-grade dual", "Human-grade triple", "Pseudo four", "Pseudo five"]
## One representative root per tier (the middle of its purity band: single 80–100 -> 90, dual 40–90 -> 65,
## triple 20–80 -> 50, four/five 5–100 -> 50).
const TIER_ROOTS := {
	"Heavenly single": {"elements": {"metal": 90}, "fused": []},
	"Earth-grade dual": {"elements": {"metal": 65, "water": 65}, "fused": []},
	"Human-grade triple": {"elements": {"metal": 50, "water": 50, "wood": 50}, "fused": []},
	"Pseudo four": {"elements": {"metal": 50, "water": 50, "wood": 50, "fire": 50}, "fused": []},
	"Pseudo five": {"elements": {"metal": 50, "water": 50, "wood": 50, "fire": 50, "earth": 50}, "fused": []},
}

static func go(l: Life, dest: String) -> float:
	## Walk the roads (the calendar runs; 20% passive cultivation on the way). Returns real seconds spent.
	var rt := WorldMap.route(l.c.location, dest)
	var secs := 0.0
	for i in range(1, rt.get("path", []).size()):
		if not l.travel_leg(rt.path[i]):
			break
		secs += SEC_LEG
	return secs

static func tier_key(root: Dictionary) -> String:
	if Talents.mutation(root) != "":
		return "Mutated root"
	return ["", "Heavenly single", "Earth-grade dual", "Human-grade triple", "Pseudo four", "Pseudo five"][Talents.tier(root)]

static func money_ground(l: Life) -> String:
	## For farming Foundation Pill money: the nearest ground you may enter now (a sensible player does not
	## hike 40 days to a far ground for the same 100 stones).
	var you := l.ladder()
	var home := WorldMap.start_location(l.c.start)
	var best := "baishou"
	var best_d := 1e9
	for g in CombatWorld.GROUNDS:
		if you < float((CombatWorld.GROUNDS[g].band as Array)[0]) or not l.ground_open(g):
			continue
		var d := float(WorldMap.route(home, Life.ground_location(g)).get("days", 999))
		if d < best_d:
			best_d = d
			best = g
	return best

static func hunt(l: Life, g: String, rng_hunt: RandomNumberGenerator, rng_king: RandomNumberGenerator, home: String) -> float:
	## One hunt (or the ground's king) at ground g: travel, fight, travel home. Returns real seconds.
	var secs := go(l, Life.ground_location(g))
	var gd: Dictionary = CombatWorld.GROUNDS[g]
	var king := String(gd.king) != "" and l.ladder() >= float(gd.band[1]) - 1.0 and l.king_alive(g) and rng_king.randf() < 0.5
	var won := rng_hunt.randf() < (0.6 if king else 0.88)
	var kills := {}
	for e in gd.pop:   # ~7 beasts in the ground's mix (3 packs)
		kills[e[0]] = roundi(7.0 * float(e[1]) / 100.0)
	if king:
		kills[gd.king] = 1
	l.apply_fight({"fight": ("king:" if king else "hunt:") + g, "result": "victory" if won else "defeat", "kills": kills if won else {},
		"spirit_stones": (250 if king else 40) if won else 0, "cores": 3 if won else 0, "manuals": l.c.manuals,
		"combat_items": l.c.combat_items, "hp_frac": 0.5 if won else 0.0})
	return secs + SEC_FIGHT * (1.5 if king else 1.0) + go(l, home)

static func top_up_pills(l: Life, home: String) -> float:
	## Qi Gathering Pills: only when one 3-month seclusion would NOT fill the bar, and only with the
	## Foundation Pill money safe. Returns real seconds spent on store trips.
	if l.c.bar_full() or l.speed_here() * CHUNK_DAYS >= l.c.needed():
		return 0.0
	var secs := 0.0
	while int(l.c.items.get("qi_gathering", 0)) > 0 and not l.c.bar_full():
		l.use_item("qi_gathering")
	if l.has_sect_store():
		if l.c.spirit_stones > l.price("foundation_pill", "sect") + 80 and not l.c.bar_full():
			l.buy("qi_gathering", "sect")
			l.use_item("qi_gathering")
	elif l.c.spirit_stones > l.price("foundation_pill", "qinghe") + 120 and not l.c.bar_full():
		secs += go(l, "qinghe_city") + SEC_MISC
		while l.c.spirit_stones > l.price("foundation_pill", "qinghe") + 30 and not l.c.bar_full():
			l.buy("qi_gathering", "qinghe")
			l.use_item("qi_gathering")
		secs += go(l, home)
	return secs

static func live(start: String, seed_val: int, root_override := {}, plain := false) -> Dictionary:
	## Run one Qi Condensation life from creation to Foundation (or death). `plain` = neutral attributes and
	## no talents (the tier sweep); otherwise the rolled character a player would get.
	var rng_char := RandomNumberGenerator.new()
	rng_char.seed = seed_val
	var rng_hunt := RandomNumberGenerator.new()
	rng_hunt.seed = seed_val * 31 + 7
	var rng_king := RandomNumberGenerator.new()
	rng_king.seed = seed_val * 17 + 3
	var rng_trib := RandomNumberGenerator.new()
	rng_trib.seed = seed_val * 53 + 11
	var rng_far := RandomNumberGenerator.new()
	rng_far.seed = seed_val * 13 + 5
	var root: Dictionary = root_override if not (root_override as Dictionary).is_empty() else Cultivation.roll_root(rng_char)
	var talents := {"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()} if plain else {}
	var cv := Cultivator.create("Bot", "male", start, root, "fate", "cultivator", "restart", rng_char, talents)
	var l := Life.new()
	l.c = cv
	l.rng.seed = seed_val
	l.slot = "bot_tmp"
	var home := WorldMap.start_location(start)
	var secs := 0.0
	var fights := 0
	var seclusions := 0
	var rests := 0
	var s_fight := 0.0
	var s_secl := 0.0
	var s_break := 0.0
	var s_trib := 0.0
	var s_misc := 0.0
	var turn := 0
	while l.c.alive and l.c.realm < 2 and turn < 3000:
		turn += 1
		var need_money := false
		if l.can_major() and not l.can_minor():
			# the QC 15 peak: tribulate, buy the pill, or go and earn it (never idle-seclude here)
			if int(l.c.items.get("foundation_pill", 0)) > 0:
				secs += SEC_TRIB
				s_trib += SEC_TRIB
				var won := rng_trib.randf() < 0.75
				l.apply_fight({"fight": "tribulation", "result": "victory" if won else "defeat"})
				continue
			var store := "sect" if l.has_sect_store() else "qinghe"
			if l.c.spirit_stones >= l.price("foundation_pill", store):
				if store == "qinghe":
					var go_s := go(l, "qinghe_city")
					secs += go_s
					s_misc += go_s
				l.buy("foundation_pill", store)
				var buy_s := SEC_MISC + go(l, home)
				secs += buy_s
				s_misc += buy_s
				continue
			need_money = true
		elif l.can_minor():
			if int(l.c.items.get("layer_pill", 0)) > 0:
				l.use_item("layer_pill")
			l.minor_breakthrough()
			secs += SEC_BREAK
			s_break += SEC_BREAK
			continue
		if need_money:
			# short of the Foundation Pill: hunt the nearest ground, or rest off an injury first
			if l.c.injury_days > 0.0:
				l.pass_time(l.c.injury_days)
				rests += 1
				secs += SEC_MISC
				s_misc += SEC_MISC
			else:
				var hf := hunt(l, money_ground(l), rng_hunt, rng_king, home)
				secs += hf
				s_fight += hf
				fights += 1
			continue
		if l.c.injury_days > 60.0 and int(l.c.items.get("healing_pill", 0)) > 0:
			l.use_item("healing_pill")
		if REST_WHEN_INJURED and l.c.injury_days > 0.0:
			# Rest until healed (the Rest action, one trip through the dialog); then seclude at full gain
			l.pass_time(l.c.injury_days)
			rests += 1
			secs += SEC_MISC
			s_misc += SEC_MISC
			continue
		# alternate: a hunt at the ground that suits you, then 3 months of seclusion
		var hg := l.home_ground()
		var far := int(WorldMap.route(home, Life.ground_location(hg)).get("days", 0)) > 20
		if turn % 2 == 0 and l.c.injury_days <= 0.0 and (not (SKIP_FAR_HUNTS and far) or rng_far.randf() < 0.5):
			var hg_s := hunt(l, hg, rng_hunt, rng_king, home)
			secs += hg_s
			s_fight += hg_s
			fights += 1
		else:
			l.seclude_step(CHUNK_DAYS)
			seclusions += 1
			secs += SEC_SECLUDE
			s_secl += SEC_SECLUDE
			var pill_s := top_up_pills(l, home)
			secs += pill_s
			s_misc += pill_s
	return {"fe": l.c.realm >= 2, "age": l.c.age_years(), "qc_years": l.c.day / Cultivation.DAYS_PER_YEAR, "grade": l.c.foundation,
		"alive": l.c.alive, "minutes": secs / 60.0, "fights": fights, "seclusions": seclusions, "rests": rests,
		"tier": tier_key(cv.root), "seed_base": cv.seed_base, "secs": {"fight": s_fight, "secl": s_secl, "break": s_break, "trib": s_trib, "misc": s_misc}}

static func median(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var s := a.duplicate()
	s.sort()
	return float(s[s.size() / 2])
