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
##
## M1b.2c 2.10a world profiles (DESIGN/15 §11): live(..., profile, panel) with profile "typical" (each optional
## activity is taken half the time) or "full" (always) also plays stage 2 content through the game's own
## functions and EventPanel (class Run below). Profile "" (the default) is the bot above, unchanged. Content
## draws its randomness from its own streams; l.rng is swapped for one of them around content actions.
## M1b.3: lives start in the six homes. The bot waits for the recruiter, takes the letter, walks to the sect and
## sits the examination (half show their root, half press it down; the test's outcome is its own stream), then
## lives from the sect's room. Sent home, it stays where it was born.
## M1b.3 D: every bot collects the allowance when it is at its hall (free; a bully is paid off by the plain bot).
## The content profiles also run task trips, hand them in and sit the promotion tests.
## Not modelled: outsider tasks (the bot joins young or stays out), loot from human foes in event fights (auto fights give no stones or spoils), the dark path,
## gear and attribute pills. The Blood Altar is never entered in Qi Condensation.

static var LIVES_PER_START := int(OS.get_environment("LIVES")) if OS.get_environment("LIVES") != "" else 20   # LIVES=4: a quick look
const SEC_FIGHT := 120.0      # real seconds per fight
const SEC_SECLUDE := 22.0     # per seclusion (dialog + time-lapse)
const SEC_BREAK := 8.0
const SEC_TRIB := 240.0
const SEC_MISC := 10.0        # store / items visits, a rest
const SEC_LEG := 4.0          # one road leg on the map
const STARTS := ["qinghe_city", "willow_ferry", "hunters_camp", "cloudmist_town", "puppet_village", "wanbao_city"]
const EXAM_LOSS := 0.2        # the entrance test: lost / passed / passed strongly
const EXAM_STRONG := 0.4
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
# --- world profiles: real seconds per content action (estimates, DESIGN/15 §11)
const SEC_EVENT := 40.0        # reading an event and choosing
const SEC_EVENT_FIGHT := 90.0  # a fight an event starts
const SEC_MISSION := 10.0      # taking or handing in a mission, a chore, a bounty
const SEC_HALL := 10.0         # opening a hall board or the Contribution Exchange
const EVENT_WIN := 0.80        # event fights
const GUARDIAN_WIN := 0.70     # realm guardians and bounty targets
const REALM_LAYER := {"ancient_shrine": 5, "fallen_abode": 8, "blood_altar": 16}   # 16: never in Qi Condensation
const BOUNTY_LAYER := 7
const HALL_EVERY := 90.0       # days between Mission Hall visits
const TAVERN_EVERY := 360.0    # days between tavern trips
const BOUNTY_RETRY := 180.0    # days before tracking down an escaped target again
const SELL_AT := 100           # spare materials worth this many stones are taken to a market
const EXAM_LEAD := 120         # plan for an entrance examination this many days ahead
const SOURCES := ["hunts", "materials", "missions", "allowance", "realms", "bounties", "events", "other"]
## Choices that cost stones (label start -> cost): skipped when paying would eat into the Foundation Pill money.
const PAID_CHOICES := {"Buy a round": 5, "Ask Ma Ju": 30, "Buy your way out": 300, "Pay the three": 3, "Throw them 30": 30,
	"Ransom a family": 80, "Bid on the Foundation Pill": 260, "Bid on the Enlightenment Tea": 200, "Bid on the sealed box": 150,
	"Buy a jar": 3, "Look at the map-seller": 10, "Share tea": 10, "Buy the woman": 8, "Pay the twenty": 20, "Pay fifty": 50,
	"Buy a puppet's eye": 40, "Pay him his price": 15, "Pay him": 3, "“A poor traveller": 40, "“Then write quickly": 40, "Let him name it": 40}
const WALK_AWAY := ["Leave", "Back out", "Back away", "Not today", "Not yet", "Not now", "Turn back", "Retreat", "Refuse", "Give up", "Come back",
	"Thank him", "Bow, and leave", "Look at the puppets", "Put the buckets", "Tell the hall the trail"]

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

## The recruiter, the letter and the examination (M1b.3). Returns {home, secs, hid, rank}.
static func enrol(l: Life, seed_val: int) -> Dictionary:
	var out := {"home": WorldMap.start_location(l.c.start), "secs": 0.0, "hid": "", "rank": ""}
	var at := float(l.c.flags.get("recruit_day", -1.0))
	if at < 0.0:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val * 71 + 13
	l.pass_time(at - l.c.day)
	var ev := SectExam.take_quiet(l)
	if ev == "":
		return out
	var loc := String(Cultivation.HOMES[l.c.start].sect)
	if loc == "":
		loc = SectExam.EXAMS.keys()[rng.randi_range(0, 2)]
	SectExam.recommend(l, loc)
	out.secs = SEC_EVENT + go(l, loc)
	if SectExam.begin(l, loc) == "":
		return out
	var tier := SectExam.true_tier(l)
	var show := tier
	if seed_val % 2 == 0 and tier < 4:
		show = 2 if tier < 2 else 4
	out.hid = SectExam.show_root(l, show)
	if out.hid == "caught":
		if l.c.spirit_stones >= 40:
			l.c.spirit_stones -= 40
			SectExam.exam_silence(l)
		else:
			l.world.flags["root_mark"] = true
	var roll := rng.randf()
	var score := 0 if roll < EXAM_LOSS else (2 if roll > 1.0 - EXAM_STRONG else 1)
	SectExam.exam_result(l, score)
	if loc == "xuesha_sect":
		l.c.injury_days = maxf(l.c.injury_days, [20.0, 6.0, 3.0][score])
	elif loc == "qingxu_sect" and score == 0:
		l.c.injury_days = maxf(l.c.injury_days, 5.0)
	out.secs += SEC_EVENT + SEC_EVENT_FIGHT
	out.rank = l.c.rank
	if l.c.sect != "":
		out.home = loc
	else:
		out.secs += go(l, out.home)
	return out

## The nearest market that sells the Foundation Pill: [location, market id].
static func pill_market(from: String) -> Array:
	var best := ["qinghe_city", "qinghe"]
	var best_d := 1e9
	for id in WorldMap.LOCATIONS:
		var mk := String(WorldMap.LOCATIONS[id].services.get("market", ""))
		if mk == "" or not (WorldMap.MARKETS[mk].stock as Array).has("foundation_pill"):
			continue
		var d := float(WorldMap.route(from, id).get("days", 999))
		if d < best_d:
			best_d = d
			best = [id, mk]
	return best

static func money_ground(l: Life, home_loc := "") -> String:
	## For farming Foundation Pill money: the nearest ground you may enter now (a sensible player does not
	## hike 40 days to a far ground for the same 100 stones).
	var you := l.ladder()
	var home := home_loc if home_loc != "" else WorldMap.start_location(l.c.start)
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

static func hunt(l: Life, g: String, rng_hunt: RandomNumberGenerator, rng_king: RandomNumberGenerator, home: String, w: Run = null) -> float:
	## One hunt (or the ground's king) at ground g: travel, fight, travel home. Returns real seconds.
	## With a world run (w), the roads have events and the beasts drop materials.
	var secs := w.go(Life.ground_location(g)) if w != null else go(l, Life.ground_location(g))
	if w != null and not l.c.alive:
		return secs
	var gd: Dictionary = CombatWorld.GROUNDS[g]
	var king := String(gd.king) != "" and l.ladder() >= float(gd.band[1]) - 1.0 and l.king_alive(g) and rng_king.randf() < 0.5
	var won := rng_hunt.randf() < (0.6 if king else 0.88)
	var kills := {}
	for e in gd.pop:   # ~7 beasts in the ground's mix (3 packs)
		kills[e[0]] = roundi(7.0 * float(e[1]) / 100.0)
	if king:
		kills[gd.king] = 1
	var res := {"fight": ("king:" if king else "hunt:") + g, "result": "victory" if won else "defeat", "kills": kills if won else {},
		"spirit_stones": (250 if king else 40) if won else 0, "cores": 3 if won else 0, "manuals": l.c.manuals,
		"combat_items": l.c.combat_items, "hp_frac": 0.5 if won else 0.0}
	if w != null:
		res["materials"] = w.drops(res.kills)
		w.account("hunts", func(): l.apply_fight(res))
	else:
		l.apply_fight(res)
	return secs + SEC_FIGHT * (1.5 if king else 1.0) + (w.go(home) if w != null else go(l, home))

static func top_up_pills(l: Life, home: String, w: Run = null) -> float:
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
	elif l.c.spirit_stones > l.price("foundation_pill", pill_market(home)[1]) + 120 and not l.c.bar_full():
		var mk := pill_market(home)
		secs += (w.go(mk[0]) if w != null else go(l, mk[0])) + SEC_MISC
		while l.c.spirit_stones > l.price("foundation_pill", mk[1]) + 30 and not l.c.bar_full():
			l.buy("qi_gathering", mk[1])
			l.use_item("qi_gathering")
		secs += w.go(home) if w != null else go(l, home)
	return secs

static func live(start: String, seed_val: int, root_override := {}, plain := false, profile := "", panel: EventPanel = null) -> Dictionary:
	## Run one Qi Condensation life from creation to Foundation (or death). `plain` = neutral attributes and
	## no talents (the tier sweep); otherwise the rolled character a player would get. `profile` "typical" or
	## "full" adds the stage 2 content (needs an EventPanel in the tree with auto = true).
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
	var joined := enrol(l, seed_val)
	home = joined.home
	secs += joined.secs
	s_misc += joined.secs
	var w: Run = null
	if profile != "":
		w = Run.new(l, panel, profile, seed_val, home)
		if l.c.sect != "":
			w.count("entrance_exam")
			w.count("joined_a_sect")
	var allowance := 0
	var joined_day := l.c.day
	var promoted := {}   # rank -> years after joining
	while l.c.alive and l.c.realm < 2 and turn < 3000:
		turn += 1
		if w == null and Allowance.waiting(l) > 0 and MissionHall.hall_here(l):
			var before := l.c.spirit_stones
			if Allowance.collect(l).bully:
				l.c.spirit_stones = maxi(0, l.c.spirit_stones - 3)
			allowance += l.c.spirit_stones - before
			secs += SEC_MISC
			s_misc += SEC_MISC
		var rank_before := l.c.rank
		if w != null:
			w.errands()
			home = w.home
			if not l.c.alive:
				break
		if l.c.rank != rank_before:
			promoted[l.c.rank] = (l.c.day - joined_day) / Cultivation.DAYS_PER_YEAR
		var need_money := false
		if l.can_major() and not l.can_minor():
			# the QC 15 peak: tribulate, buy the pill, or go and earn it (never idle-seclude here)
			if int(l.c.items.get("foundation_pill", 0)) > 0:
				secs += SEC_TRIB
				s_trib += SEC_TRIB
				var won := rng_trib.randf() < 0.75
				l.apply_fight({"fight": "tribulation", "result": "victory" if won else "defeat"})
				continue
			var mk := pill_market(home)
			var store: String = "sect" if l.has_sect_store() else mk[1]
			if l.c.spirit_stones >= l.price("foundation_pill", store):
				if store != "sect":
					var go_s := w.go(mk[0]) if w != null else go(l, mk[0])
					secs += go_s
					s_misc += go_s
				l.buy("foundation_pill", store)
				var buy_s := SEC_MISC + (w.go(home) if w != null else go(l, home))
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
				if w != null:
					w.director("rest")
			else:
				var hf := hunt(l, money_ground(l, home), rng_hunt, rng_king, home, w)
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
			if w != null:
				w.director("rest")
			continue
		# alternate: a hunt at the ground that suits you, then 3 months of seclusion
		var hg := l.home_ground()
		var far := int(WorldMap.route(home, Life.ground_location(hg)).get("days", 0)) > 20
		if turn % 2 == 0 and l.c.injury_days <= 0.0 and (not (SKIP_FAR_HUNTS and far) or rng_far.randf() < 0.5):
			var hg_s := hunt(l, hg, rng_hunt, rng_king, home, w)
			secs += hg_s
			s_fight += hg_s
			fights += 1
		else:
			var sr := l.seclude_step(CHUNK_DAYS)
			if w != null and String(sr.event_id) in ["beast", "visitor"]:
				w.director("seclusion")
			seclusions += 1
			secs += SEC_SECLUDE
			s_secl += SEC_SECLUDE
			var pill_s := top_up_pills(l, home, w)
			secs += pill_s
			s_misc += pill_s
	var out := {"fe": l.c.realm >= 2, "age": l.c.age_years(), "qc_years": l.c.day / Cultivation.DAYS_PER_YEAR, "grade": l.c.foundation,
		"alive": l.c.alive, "stones": l.c.spirit_stones, "minutes": secs / 60.0, "fights": fights, "seclusions": seclusions, "rests": rests,
		"tier": tier_key(cv.root), "seed_base": cv.seed_base, "allowance": allowance, "promoted": promoted, "rank": joined.rank, "hid": joined.hid, "exam_min": float(joined.secs) / 60.0, "secs": {"fight": s_fight, "secl": s_secl, "break": s_break, "trib": s_trib, "misc": s_misc}}
	if w != null:
		w.finish(out, turn >= 3000)
	return out

static func median(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var s := a.duplicate()
	s.sort()
	return float(s[s.size() / 2])

## The outer script, for its static hunt() from inside Run.
const Outer = preload("res://tests/balance_bot.gd")

## One life's stage 2 content (profiles "typical" and "full").
class Run extends RefCounted:
	var l: Life
	var p: EventPanel
	var full := false
	var home := ""
	var rng_pick := RandomNumberGenerator.new()     # whether to take an optional activity
	var rng_content := RandomNumberGenerator.new()  # stands in for l.rng during content
	var rng_choice := RandomNumberGenerator.new()
	var rng_fight := RandomNumberGenerator.new()
	var rng_mat := RandomNumberGenerator.new()
	var rng_mhunt := RandomNumberGenerator.new()    # mission hunts, so the regular hunts keep their luck
	var rng_mking := RandomNumberGenerator.new()
	var keep_rng: RandomNumberGenerator
	var depth := 0
	var settings := []
	var secs := {"events": 0.0, "event_fights": 0.0, "dialogs": 0.0, "content_roads": 0.0, "content_hunts": 0.0}
	var income := {}
	var spent_content := 0
	var cp_earned := 0
	var cp_spent := 0
	var played := {}
	var stalls := []
	var decided := {}
	var last_hall := -1e9
	var last_tavern := 0.0
	var last_bounty := -1e9
	var in_content := false

	func _init(life: Life, panel: EventPanel, profile: String, seed_val: int, start_home: String) -> void:
		l = life
		p = panel
		full = profile == "full"
		home = start_home
		var k := 101
		for r in [rng_pick, rng_content, rng_choice, rng_fight, rng_mat, rng_mhunt, rng_mking]:
			r.seed = seed_val * k + k
			k += 14
		for src in SOURCES:
			income[src] = 0
		GameSettings.load_once()
		settings = [GameSettings.event_density, GameSettings.adult, GameSettings.dark]
		GameSettings.event_density = "normal"
		GameSettings.adult = false
		GameSettings.dark = false

	func finish(out: Dictionary, capped: bool) -> void:
		GameSettings.event_density = settings[0]
		GameSettings.adult = settings[1]
		GameSettings.dark = settings[2]
		if capped and l.c.alive and l.c.realm < 2:
			stalls.append("turn cap")
		var total: float = float(out.minutes) * 60.0
		for k in secs:
			total += float(secs[k])
		var cats: Dictionary = (out.secs as Dictionary).duplicate()
		cats.merge(secs)
		for k in cats:
			cats[k] = float(cats[k]) / 60.0
		var unsold := 0
		for m in l.c.materials:
			unsold += int(Cultivation.MATERIAL_PRICES.get(m, 3)) * int(l.c.materials[m])
		out.merge({"minutes": total / 60.0, "cats": cats, "income": income, "spent_content": spent_content,
			"stones": l.c.spirit_stones, "unsold": unsold, "cp_earned": cp_earned, "cp_spent": cp_spent,
			"played": played, "stalls": stalls}, true)

	# ------------------------------------------------------------ helpers
	func take() -> bool:
		return full or rng_pick.randf() < 0.5

	## The coin for one opportunity, thrown once.
	func want(key: String) -> bool:
		if not decided.has(key):
			decided[key] = take()
		return decided[key]

	func count(what: String) -> void:
		played[what] = int(played.get(what, 0)) + 1

	func swap_in() -> void:
		if depth == 0:
			keep_rng = l.rng
			l.rng = rng_content
		depth += 1

	func swap_out() -> void:
		depth -= 1
		if depth == 0:
			l.rng = keep_rng

	## Run one step and book what it did to the stones and contribution. Mission pay inside it is booked
	## to missions. Never nested.
	func account(source: String, step: Callable) -> void:
		var stones := l.c.spirit_stones
		var cp := l.c.contribution
		var sect := l.c.sect
		var done := int(l.c.stats.get("missions", 0))
		var active: Array = l.world.get("missions", {}).get("active", []).duplicate()
		step.call()
		var paid := 0
		var n := int(l.c.stats.get("missions", 0)) - done
		if n > 0:
			var still: Array = l.world.get("missions", {}).get("active", []).map(func(m): return int(m.id))
			var gone := active.filter(func(m): return not still.has(int(m.id)))
			gone.sort_custom(func(a, b): return float(a.deadline) > float(b.deadline))
			for m in gone.slice(0, n):
				paid += int(MissionHall.reward(m).stones)
				count("mission_" + String(m.get("trip", m.kind)))
		var delta := l.c.spirit_stones - stones - paid
		income["missions"] += paid
		if delta > 0:
			income[source] += delta
		elif source != "shop":
			spent_content -= delta
		if l.c.sect == sect:
			var dcp := l.c.contribution - cp
			if dcp > 0:
				cp_earned += dcp

	func drops(kills: Dictionary) -> Dictionary:
		var out := {}
		for t in kills:
			var bd: Dictionary = CombatWorld.BEAST_DROPS.get(t, {})
			if not bd.has("mat"):
				continue
			for i in int(kills[t]):
				if rng_mat.randf() < float(bd.mat[1]):
					out[bd.mat[0]] = int(out.get(bd.mat[0], 0)) + int(bd.mat[2])
		return out

	# ------------------------------------------------------------ events and roads
	func play(id: String) -> void:
		if id == "" or not l.c.alive:
			return
		var guardian := id.begins_with("realm_") or id.begins_with("bounty_")
		var progress := guardian or id.begins_with("exam_") or id.begins_with("task_") or id in ["mission_escort", "outer_exam", "inner_exam", "core_ceremony"]
		var source := "events"
		if id.begins_with("realm_"):
			source = "realms"
		elif id.begins_with("bounty_"):
			source = "bounties"
		var fights := int(l.c.stats.fights)
		swap_in()
		account(source, func(): _press_through(id, GUARDIAN_WIN if guardian else EVENT_WIN, progress))
		swap_out()
		secs.events += SEC_EVENT
		secs.event_fights += SEC_EVENT_FIGHT * (int(l.c.stats.fights) - fights)

	func _press_through(id: String, odds: float, progress: bool) -> void:
		p.auto_win = 2.0 if rng_fight.randf() < odds else -1.0
		p.play(l, id, Callable())
		for n in 40:
			var btns := p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and not (b as Button).disabled)
			if btns.is_empty():
				stalls.append("no choice in " + id)
				p.visible = false
				return
			if btns.size() == 1 and String(btns[0].text) == "Continue":
				btns[0].pressed.emit()
				return
			p.auto_win = 2.0 if rng_fight.randf() < odds else -1.0
			_pick(btns, progress).pressed.emit()
		stalls.append("endless event " + id)

	func _pick(btns: Array, progress: bool) -> Button:
		var ok := btns.filter(func(b): return _affordable(String(b.text)) and not (progress and WALK_AWAY.any(func(x): return String(b.text).begins_with(x))))
		if ok.is_empty():
			ok = btns
		return ok[rng_choice.randi_range(0, ok.size() - 1)]

	func pill_reserve() -> int:
		if int(l.c.items.get("foundation_pill", 0)) > 0:
			return 0
		return l.price("foundation_pill", "sect" if l.has_sect_store() else Outer.pill_market(home)[1])

	func _affordable(label: String) -> bool:
		for k in PAID_CHOICES:
			if label.begins_with(k):
				if k == "Bid on the Foundation Pill":   # this is the pill money well spent
					return int(l.c.items.get("foundation_pill", 0)) == 0
				return l.c.spirit_stones - int(PAID_CHOICES[k]) >= pill_reserve()
		return true

	## The director's roll for a trigger, played if it fires.
	func director(trigger: String) -> void:
		if not l.c.alive:
			return
		swap_in()
		var ev := Director.pick(l, trigger)
		swap_out()
		if ev != "":
			count("event_" + trigger)
			play(ev)

	## Walk the roads with travel events, then arrive. Returns the road seconds (0 on a content trip, which
	## books them itself).
	func go(dest: String) -> float:
		var t := 0.0
		var legs := 0
		while l.c.alive and l.c.location != dest:
			var rt := WorldMap.route(l.c.location, dest)
			legs += 1
			if rt.is_empty() or legs > 40:
				stalls.append("no road to " + dest)
				break
			var moved := [false]
			account("other", func(): moved[0] = l.travel_leg(rt.path[1]))
			if not moved[0]:
				break
			t += SEC_LEG
			l.news.clear()
			director("travel")
		if legs > 0 and l.c.alive and l.c.location == dest:
			arrive()
		if in_content:
			secs.content_roads += t
			return 0.0
		return t

	func arrive() -> void:
		var arr := [{}]
		swap_in()
		account("other", func(): arr[0] = Director.arrival(l))
		swap_out()
		sell_spares()
		if String(arr[0].event) != "":
			play(String(arr[0].event))
		else:
			director(String(arr[0].trigger))

	func trip(dest: String) -> void:
		var was := in_content
		in_content = true
		go(dest)
		in_content = was

	# ------------------------------------------------------------ errands
	func errands() -> void:
		if not l.c.alive or l.c.injury_days > 0.0:
			return
		swap_in()
		_exam()
		_hall()
		_missions()
		_realms()
		_bounties()
		_tavern()
		_market()
		swap_out()

	func _ready_for_more() -> bool:
		return l.c.alive and l.c.injury_days <= 0.0

	func _exam() -> void:
		if not _ready_for_more() or l.c.sect != "" or l.c.age_years() > SectExam.MAX_AGE:
			return
		var best := ""
		var best_d := 1e9
		for loc in SectExam.EXAMS:
			var until := SectExam.days_to_open(l, loc)
			var road := float(WorldMap.route(l.c.location, loc).get("days", 999)) * l.travel_mult()
			var open_on_arrival := SectExam.is_open(l, loc) and road < SectExam.OPEN_DAYS - (SectExam.day_of_year(l) - float(SectExam.EXAMS[loc].day))
			if SectExam.tried_this_year(l, loc) or not (open_on_arrival or (until <= EXAM_LEAD and until >= road)):
				continue
			if want("exam_%s_%d" % [loc, SectExam.year(l)]) and until < best_d:
				best = loc
				best_d = until
		if best == "":
			return
		trip(best)
		if _ready_for_more() and not SectExam.is_open(l, best) and SectExam.days_to_open(l, best) <= EXAM_LEAD:
			l.pass_time(float(SectExam.days_to_open(l, best)))
			secs.dialogs += SEC_MISSION
		if l.c.alive and SectExam.blocked(l, best) == "":
			count("entrance_exam")
			play(SectExam.begin(l, best))
		if l.c.sect != "":
			count("joined_a_sect")
			home = best
		trip(home)

	func _hall() -> void:
		if not MissionHall.hall_here(l) or not _ready_for_more():
			return
		for m in (MissionHall.data(l).active as Array).duplicate():
			if MissionHall.ready_to_hand_in(l, m):
				account("missions", func(): MissionHall.hand_in(l, int(m.id)))
				secs.dialogs += SEC_MISSION
		if Allowance.waiting(l) > 0:
			var got := [{}]
			account("allowance", func(): got[0] = Allowance.collect(l))
			secs.dialogs += SEC_MISSION
			count("allowance")
			if got[0].bully:
				play("allowance_bully")
		if l.c.day - last_hall < HALL_EVERY or not _ready_for_more():
			return
		last_hall = l.c.day
		secs.dialogs += SEC_HALL
		if MissionHall.can_take_exam(l):
			count("promotion_exam")
			play(String(MissionHall.next_promotion(l).event))
		for m in MissionHall.board(l).duplicate():
			if MissionHall.accept_block(l, m) == "" and String(m.kind) != "raid" and want("mission_%d" % int(m.id)) and MissionHall.accept(l, int(m.id)):
				secs.dialogs += SEC_MISSION
		if take():
			_exchange()

	## Sensible buying: the Foundation Pill when it is near; else save for better quarters, then the manual,
	## then tea. A servant never spends below the contribution the promotion examination asks for.
	func _exchange() -> void:
		var id := "enlightenment_tea"
		var bought: Dictionary = MissionHall.data(l).bought
		if l.c.layer >= 8 and int(l.c.items.get("foundation_pill", 0)) == 0:
			id = "foundation_pill"
		elif not bought.get("quarters", false):
			id = "quarters"
		elif not bought.get("manual", false):
			id = "manual"
		for e in MissionHall.exchange(l):
			if String(e.id) != id or (MissionHall.is_servant(l) and l.c.contribution - int(e.cp) < MissionHall.PROMOTE_CP):
				continue
			var cp := l.c.contribution
			if MissionHall.buy(l, id) != "":
				cp_spent += cp - l.c.contribution
				count("exchange")
				secs.dialogs += SEC_HALL
				if id == "enlightenment_tea":
					l.use_item(id)

	func _missions() -> void:
		if l.c.sect == "" or not l.world.has("missions"):
			return
		for m in (l.world.missions.get("active", []) as Array).duplicate():
			if not _ready_for_more():
				return
			if not (l.world.missions.active as Array).has(m):
				continue
			match String(m.kind):
				"hunt":
					if not MissionHall.ready_to_hand_in(l, m):
						_mission_hunts(m, String(m.ground), 3)
				"gather":
					var g := ""
					for h in MissionHall.sect_info(l).hunts:
						if String(MissionHall.BEAST_MAT.get(String(h[1]), "")) == String(m.mat) and l.ground_open(String(h[0])) and MissionHall._band_ok(l, String(h[0])):
							g = String(h[0])
							break
					if g != "" and not MissionHall.ready_to_hand_in(l, m):
						_mission_hunts(m, g, 4)
				"trip", "escort":
					if not MissionHall.ready_to_hand_in(l, m):
						trip(String(m.dest))   # arriving plays the scene
						if _ready_for_more() and not MissionHall.current_trip(l).is_empty():
							play("task_" + String(MissionHall.current_trip(l).trip))
			if l.c.alive and (l.world.missions.active as Array).has(m) and MissionHall.ready_to_hand_in(l, m):
				trip(home)
				if MissionHall.at_hand_in(l, m):
					account("missions", func(): MissionHall.hand_in(l, int(m.id)))
					secs.dialogs += SEC_MISSION
		if l.c.alive and l.c.location != home:
			trip(home)

	func _mission_hunts(m: Dictionary, g: String, tries: int) -> void:
		if not l.ground_open(g):
			return
		var was := in_content
		in_content = true
		for i in tries:
			if not _ready_for_more() or not (l.world.missions.active as Array).has(m) or (String(m.kind) == "gather" and MissionHall.ready_to_hand_in(l, m)):
				break
			secs.content_hunts += Outer.hunt(l, g, rng_mhunt, rng_mking, home, self)
		in_content = was

	func _realms() -> void:
		for id in SecretRealm.REALMS:
			if not _ready_for_more() or not SecretRealm.is_open(l, id) or l.ladder() < float(REALM_LAYER[id]):
				continue
			var key := "realm_%s_%d" % [id, int(l.c.day / Cultivation.DAYS_PER_YEAR)]
			if decided.has(key) or not want(key):
				continue
			trip(id)
			if l.c.alive and l.c.location == id:
				count("realm_" + id)
				play(String(SecretRealm.REALMS[id].event))
			trip(home)

	func _bounties() -> void:
		if not _ready_for_more() or l.ladder() < float(BOUNTY_LAYER):
			return
		var taken := BountyHall.taken(l)
		if taken == "":
			for id in BountyHall.open_targets(l):
				if want("bounty_" + String(id)):
					trip("wanbao_city")
					if l.c.alive and BountyHall.hall_here(l) and BountyHall.accept(l, id) != "":
						secs.dialogs += SEC_HALL + SEC_MISSION
						taken = String(id)
					break
			if taken == "":
				return
		elif l.c.day - last_bounty < BOUNTY_RETRY:
			return
		last_bounty = l.c.day
		count("bounty_" + taken)
		trip(String(BountyHall.data(l).where))   # arriving plays the target's event
		trip(home)

	func _tavern() -> void:
		if not _ready_for_more() or l.c.day - last_tavern < TAVERN_EVERY:
			return
		last_tavern = l.c.day
		if not take() or l.c.spirit_stones < 3:
			return
		var best := nearest("tavern")
		trip(best)
		if l.c.alive and l.c.location == best and l.c.spirit_stones >= 3:
			account("events", func(): l.c.spirit_stones -= 3)
			l.tavern_rumours()
			count("tavern")
			secs.dialogs += SEC_MISSION
			director("tavern")
		trip(home)

	func nearest(service: String) -> String:
		var best := ""
		var best_d := 1e9
		for id in WorldMap.LOCATIONS:
			if not (WorldMap.LOCATIONS[id].services as Dictionary).has(service):
				continue
			var d := float(WorldMap.route(l.c.location, id).get("days", 999))
			if d < best_d:
				best_d = d
				best = id
		return best

	## Materials not wanted by a gathering mission.
	func spares() -> Dictionary:
		var out: Dictionary = l.c.materials.duplicate()
		for m in l.world.get("missions", {}).get("active", []):
			if String(m.kind) == "gather" and out.has(m.mat):
				out[m.mat] = maxi(0, int(out[m.mat]) - int(m.need))
		return out

	func sell_spares() -> void:
		var store := l.market_here()
		if store == "":
			return
		var sp := spares()
		for m in sp:
			if int(sp[m]) > 0:
				account("materials", func(): l.sell_material(m, int(sp[m]), store))

	func _market() -> void:
		var value := 0
		var sp := spares()
		for m in sp:
			value += int(Cultivation.MATERIAL_PRICES.get(m, 3)) * int(sp[m])
		if not _ready_for_more() or value < SELL_AT:
			return
		trip(nearest("market"))   # arriving sells
		secs.dialogs += SEC_MISC
		trip(home)
