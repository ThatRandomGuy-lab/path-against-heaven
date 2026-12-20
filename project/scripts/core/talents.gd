class_name Talents
extends RefCounted
## M1b.2a talents (DESIGN/13-m1b2-identity-world.md §1, §2, §13): spiritual roots with per-element purity, fusion and
## Heaven-born mutations, special physiques (incl. cursed), bones and eyes. Pure data + functions.
## The cultivator stores root = {"elements": {el: purity}, "fused": [parents]} and
## physique / bone / eye = {"id": String, "stage": 0..3, "hidden": bool} (or {} for none).

# ================================================================ roots
const FIVE := ["metal", "wood", "water", "fire", "earth"]
const TIER_NAME := ["", "Heavenly single root", "Earth-grade dual root", "Human-grade triple root", "Pseudo root of four elements", "Pseudo root of five elements"]
const TIER_SPEED := [0.0, 2.0, 1.4, 1.0, 0.6, 0.45]
## Fusion mutations: [id, parents, chance when the root holds every parent]. Illusion (3 parents) is checked first.
const FUSIONS := [
	["illusion", ["water", "wood", "fire"], 0.012],
	["lightning", ["earth", "water"], 0.014],
	["ice", ["metal", "water"], 0.014],
	["wind", ["wood", "water"], 0.014],
	["poison", ["wood", "earth"], 0.014],
	["magma", ["fire", "earth"], 0.014],
	["gravity", ["earth", "metal"], 0.014],
]
## Heaven-born mutations (no parents): replace the strongest element.
const HEAVEN_BORN := [["dark", 0.004], ["light", 0.004], ["space", 0.001], ["time", 0.001]]
const CHAOS_CHANCE := 0.0025          # only a five-element root can fuse whole (~0.05% of all lives)
const MUT_KIND := {"illusion": "fusion", "lightning": "fusion", "ice": "fusion", "wind": "fusion", "poison": "fusion",
	"magma": "fusion", "gravity": "fusion", "dark": "heaven", "light": "heaven", "space": "heaven", "time": "heaven", "chaos": "chaos"}
const MUT_SPEED := {"fusion": 1.1, "heaven": 1.2, "chaos": 1.3}
const MUT_RARITY := {"fusion": "rare", "heaven": "very rare", "chaos": "legendary"}

static func is_mutation(el: String) -> bool:
	return MUT_KIND.has(el)

static func _pick(n: int, rng: RandomNumberGenerator) -> Array:
	var pool: Array = FIVE.duplicate()
	var out := []
	for i in mini(n, 5):
		var k := rng.randi_range(0, pool.size() - 1)
		out.append(pool[k])
		pool.remove_at(k)
	return out

static func _weighted(w: Array, rng: RandomNumberGenerator) -> int:
	var tot := 0.0
	for x in w: tot += float(x)
	var r := rng.randf() * tot
	for i in w.size():
		r -= float(w[i])
		if r <= 0.0:
			return i
	return w.size() - 1

## A root within an origin's limits. mult scales every mutation chance (the genius rolls ×6).
static func roll_root(origin: String, rng: RandomNumberGenerator) -> Dictionary:
	var els := {}
	match origin:
		"mortal":
			# 4–5 elements of trash purity; no mutation at creation (the black seed may change that later)
			for e in _pick(rng.randi_range(4, 5), rng):
				els[e] = rng.randi_range(5, 30)
			return {"elements": els, "fused": []}
		"genius":
			var e: String = FIVE[rng.randi_range(0, 4)]
			var p := rng.randi_range(80, 100)
			# a single root cannot hold two parents: it is born already fused (~6 × 4%)
			if rng.randf() < 0.24:
				var f: Array = FUSIONS[rng.randi_range(0, FUSIONS.size() - 1)]
				return {"elements": {String(f[0]): mini(100, p + 5)}, "fused": (f[1] as Array).duplicate()}
			var r := {"elements": {e: p}, "fused": []}
			_heaven_born(r, rng, 6.0)
			return r
	# demonic + NPCs: fully random (1–5 elements weighted 5/15/30/30/20, purity 5–100 each)
	for e in _pick(_weighted([5, 15, 30, 30, 20], rng) + 1, rng):
		els[e] = rng.randi_range(5, 100)
	var r2 := {"elements": els, "fused": []}
	_mutate(r2, rng, 1.0)
	return r2

static func _mutate(r: Dictionary, rng: RandomNumberGenerator, mult: float) -> void:
	var els: Dictionary = r.elements
	if els.size() == 5 and rng.randf() < CHAOS_CHANCE * mult:
		var top := 0
		for e in els: top = maxi(top, int(els[e]))
		r["elements"] = {"chaos": mini(100, top + 10)}
		r["fused"] = FIVE.duplicate()
		return
	for f in FUSIONS:
		var parents: Array = f[1]
		if parents.all(func(p): return els.has(p)) and rng.randf() < float(f[2]) * mult:
			var top := 0
			for p in parents:
				top = maxi(top, int(els[p]))
				els.erase(p)
			els[String(f[0])] = mini(100, top + 10)
			r["fused"] = parents.duplicate()
			return
	_heaven_born(r, rng, mult)

static func _heaven_born(r: Dictionary, rng: RandomNumberGenerator, mult: float) -> void:
	for h in HEAVEN_BORN:
		if rng.randf() < float(h[1]) * mult:
			var b := best(r)
			var els: Dictionary = r.elements
			els.erase(b[0])
			els[String(h[0])] = mini(100, int(b[1]) + 10)
			r["fused"] = []
			return

## [element, purity] of the strongest element.
static func best(root: Dictionary) -> Array:
	var els: Dictionary = root.get("elements", {})
	var be := ""
	var bp := -1
	for e in els:
		if int(els[e]) > bp or (int(els[e]) == bp and String(e) < be):
			be = String(e)
			bp = int(els[e])
	return [be, maxi(bp, 0)]

static func mutation(root: Dictionary) -> String:
	for e in root.get("elements", {}):
		if is_mutation(String(e)):
			return String(e)
	return ""

static func tier(root: Dictionary) -> int:
	return clampi((root.get("elements", {}) as Dictionary).size(), 1, 5)

## Seclusion speed from the root: tier × purity factor of the best element × mutation bonus.
static func root_factor(root: Dictionary) -> float:
	var b := best(root)
	var f: float = TIER_SPEED[tier(root)] * (0.3 + float(b[1]) * 0.01)
	var m := mutation(root)
	if m != "":
		f *= float(MUT_SPEED[MUT_KIND[m]])
	return f

## The element you fight with: the mutation if you have one, else your strongest element.
static func combat_element(root: Dictionary) -> String:
	var m := mutation(root)
	return m if m != "" else String(best(root)[0]) if best(root)[0] != "" else "fire"

## Art matching: +30% × purity in your root, half that for a mutation's parents, −10% otherwise.
static func match_mult(root: Dictionary, element: String, no_mismatch := false) -> float:
	var els: Dictionary = root.get("elements", {})
	if els.has("chaos"):
		return 1.0 + 0.3 * float(els.chaos) / 100.0
	if els.has(element):
		return 1.0 + 0.3 * float(els[element]) / 100.0
	var m := mutation(root)
	if m != "" and element in root.get("fused", []):
		return 1.0 + 0.15 * float(els[m]) / 100.0
	if no_mismatch:
		return 1.18   # Chaos Body: every element matches at 60 purity
	return 0.9

# ---- M1b.2b (your note 4): the five-element cycle
const GENERATES := {"wood": "fire", "fire": "earth", "earth": "metal", "metal": "water", "water": "wood"}
const OVERCOMES := {"wood": "earth", "earth": "water", "water": "fire", "fire": "metal", "metal": "wood"}
const COMBO_TEXT := {"wood_fire": "Wood feeds Fire: your burns last 50% longer", "fire_earth": "Fire feeds Earth: Earth hits leave burning ground",
	"earth_metal": "Earth bears Metal: armour-break lasts twice as long, +5% crit", "metal_water": "Metal carries Water: Water shots pierce one more foe",
	"water_wood": "Water nourishes Wood: Wood's heal-on-hit doubled"}

## Every element the root counts as (its own elements, plus a mutation's parents; Chaos counts as all five).
static func root_set(root: Dictionary) -> Array:
	var out: Array = (root.get("elements", {}) as Dictionary).keys()
	for p in root.get("fused", []):
		if not out.has(p):
			out.append(p)
	return out

static func cycle_combos(root: Dictionary) -> Array:
	var st := root_set(root)
	var out := []
	for a in GENERATES:
		if st.has(a) and st.has(GENERATES[a]):
			out.append("%s_%s" % [a, GENERATES[a]])
	return out

static func clashes(root: Dictionary) -> int:
	var st := root_set(root)
	var n := 0
	for a in OVERCOMES:
		if st.has(a) and st.has(OVERCOMES[a]):
			n += 1
	return n

## Purity the root has in an element (a mutation's parents at half its purity).
static func purity_of(root: Dictionary, el: String) -> float:
	var els: Dictionary = root.get("elements", {})
	if els.has(el):
		return float(els[el])
	if els.has("chaos"):
		return float(els.chaos)
	var m := mutation(root)
	if m != "" and el in root.get("fused", []):
		return float(els[m]) * 0.5
	return 0.0

## Elements the cultivator may switch the basic attack to (Arts tab).
static func switchable(root: Dictionary, chaos_body := false) -> Array:
	var out: Array = (root.get("elements", {}) as Dictionary).keys().filter(func(e): return Arts.ELEMENTS.has(e))
	if chaos_body:
		for e in FIVE:
			if not out.has(e):
				out.append(e)
	return out

static func el_name(e: String) -> String:
	return String(Arts.ELEMENTS[e].name) if Arts.ELEMENTS.has(e) else e.capitalize()

## Short name: "Human root (Fire 82, Wood 41, Water 18)" / "Lightning root (fused from Earth + Water) 78".
static func root_name(root: Dictionary) -> String:
	var m := mutation(root)
	var els: Dictionary = root.get("elements", {})
	var bars := root_bars(root)
	if m != "":
		var fused: Array = root.get("fused", [])
		var how := ""
		if m == "chaos":
			how = "all five fused"
		elif fused.size() > 0:
			how = "fused from " + " + ".join(fused.map(func(x): return el_name(x)))
		else:
			how = "Heaven-born"
		var rest := bars.filter(func(b): return b[0] != m).map(func(b): return "%s %d" % [el_name(b[0]), b[1]])
		return "%s root %d (%s)%s" % [el_name(m), int(els[m]), how, (" + " + ", ".join(rest)) if rest.size() > 0 else ""]
	return "%s: %s" % [TIER_NAME[tier(root)], ", ".join(bars.map(func(b): return "%s %d" % [el_name(b[0]), b[1]]))]

static func tier_name(root: Dictionary) -> String:
	var m := mutation(root)
	if m != "":
		return "Mutated %s root (%s)" % [el_name(m), MUT_RARITY[MUT_KIND[m]]]
	return TIER_NAME[tier(root)]

## [[element, purity], ...] strongest first.
static func root_bars(root: Dictionary) -> Array:
	var els: Dictionary = root.get("elements", {})
	var out := []
	for e in els:
		out.append([String(e), int(els[e])])
	out.sort_custom(func(a, b): return a[1] > b[1] or (a[1] == b[1] and a[0] < b[0]))
	return out

# ================================================================ physiques, bones, eyes
## Mods (all additive): attributes by name; cult (+cultivation speed), cult_qc (QC only), hp, power, dr, qi, crit,
## crit_dmg, bt (+breakthrough chance), life (+lifespan), demon (heart demon −), attention (+gain), trib (−tribulation
## lightning), pill, poison_res, kb_res, regen (HP %/s), insight (battle insight), kill_power / kill_cap, el_<element>
## (+damage of that element), mastery, inspect, illusion_immune, no_mismatch, higher_realm, same_realm_dr, range,
## far_crit, demonic, impurity_gain, impurity_cap, graft, purge, loot.
## gp = added at Great Perfection (stage 2), ult = added at Ultimate (stage 3). Skill unlocks at Awakened (stage 1).
const PHYSIQUES := {
	"war_body": {"name": "Primordial War Body", "cn": "大荒战体", "tier": "minor", "col": Color(0.75, 0.45, 0.25),
		"mods": {"kill_power": 0.02, "kill_cap": 0.2, "insight": 0.2}, "gp": {"kill_cap": 0.1}, "skill": "tk_frenzy",
		"txt": ["Each kill in a fight +2% power (max +20%); battle insight +20%.", "Stacks to +30%; Frenzy heals per kill."]},
	"vajra": {"name": "Vajra Body", "cn": "金刚不坏体", "tier": "minor", "col": Color(0.95, 0.8, 0.35),
		"mods": {"body": 6, "dr": 0.08, "injury": 0.3}, "gp": {"dr": 0.04}, "skill": "tk_vajra",
		"txt": ["Body +6; damage taken −8%; injuries 30% shorter.", "−12% damage taken; Shell reflects 20%."]},
	"medicine_king": {"name": "Medicine King Body", "cn": "药王体", "tier": "minor", "col": Color(0.45, 0.85, 0.45),
		"mods": {"pill": 0.25, "poison_res": 0.5}, "gp": {"pill": 0.15, "poison_res": 0.5}, "skill": "tk_herb_heart",
		"txt": ["Pill effects +25%; poison resistance 50%.", "Pills +40%; immune to poison."]},
	"thunder_body": {"name": "Thunder Body", "cn": "雷电之体", "tier": "minor", "col": Color(0.7, 0.7, 1.0),
		"mods": {"trib": 0.25, "el_lightning": 0.15}, "gp": {"trib": 0.15}, "skill": "tk_thunder_step",
		"txt": ["Tribulation lightning −25%; Lightning arts +15%.", "Lightning −40%; Thunder Step stuns."]},
	"tyrant": {"name": "Tyrant Body", "cn": "霸体", "tier": "rare", "col": Color(0.85, 0.2, 0.15),
		"mods": {"body": 8, "hp": 0.1, "kb_res": 0.3}, "gp": {"hp": 0.1, "kb_res": 0.7}, "skill": "tk_roar",
		"txt": ["Body +8; HP +10%; knockback resistance 30%.", "HP +20%, unstoppable while attacking; Roar grants super armour."]},
	"immortal": {"name": "Immortal Physique", "cn": "仙灵体", "tier": "rare", "col": Color(0.75, 0.95, 1.0),
		"mods": {"cult": 0.15, "vitality": 6, "qi_vortex": 1}, "gp": {"bt": 0.05}, "ult": {"life": 0.2}, "skill": "tk_immortal_light",
		"txt": ["Cultivation speed ×1.15; Vitality +6.", "Breakthroughs +5%; lifespan +20%."]},
	"nine_yang": {"name": "Nine Yang Physique", "cn": "九阳之体", "tier": "rare", "col": Color(1.0, 0.55, 0.15),
		"mods": {"el_fire": 0.15, "regen": 0.004, "burn_immune": 1}, "gp": {"el_fire": 0.1}, "skill": "tk_blazing_sun",
		"txt": ["Fire arts +15%; HP regeneration; immune to burn.", "Fire +25%; a weak aura is always on."]},
	"nine_yin": {"name": "Nine Yin Physique", "cn": "九阴之体", "tier": "rare", "col": Color(0.6, 0.8, 1.0),
		"mods": {"el_water": 0.15, "el_ice": 0.15, "qi": 0.15, "chill_immune": 1}, "gp": {"qi": 0.1}, "skill": "tk_frost_moon",
		"txt": ["Water and Ice arts +15%; Qi +15%; immune to chill.", "Qi +25%; the ring freezes solid."]},
	"sword_body": {"name": "Innate Sword Body", "cn": "先天剑体", "tier": "rare", "col": Color(0.8, 0.9, 1.0),
		"mods": {"form_sword": 0.15, "form_saber": 0.15, "qi_control": 6, "swords": 1}, "gp": {"form_sword": 0.1, "form_saber": 0.1}, "skill": "tk_sword_intent",
		"txt": ["Sword and Saber forms +15%; Qi Control +6; +1 flying sword.", "+25%; Intent lasts 8 attacks."]},
	"fiend_body": {"name": "Heavenly Fiend Body", "cn": "天魔之体", "tier": "rare", "col": Color(0.55, 0.1, 0.2), "demonic": true,
		"mods": {"demonic": 0.3, "impurity_gain": -0.3, "demon": 0.1}, "gp": {"demonic": 0.2}, "skill": "tk_fiend_form",
		"txt": ["Demonic method yields +30%; impurity gain −30%; heart demon −10%.", "Yields +50%; Fiend Form has no HP cost."]},
	"ethereal": {"name": "Ethereal Soul Body", "cn": "空灵之体", "tier": "rare", "col": Color(0.8, 0.65, 1.0),
		"mods": {"divine_sense": 8, "soul": 8, "illusion_immune": 1}, "gp": {"divine_sense": 7}, "skill": "tk_soul_storm",
		"txt": ["Divine Sense +8; Soul +8; resists illusions and soul attacks.", "DS +15; the needles seek."]},
	"emperor": {"name": "Ancient Emperor Physique", "cn": "帝体", "tier": "legendary", "col": Color(1.0, 0.82, 0.3),
		"mods": {"charm": 6, "dao_heart": 4, "same_realm_dr": 0.08}, "gp": {"higher_realm": 0.15}, "skill": "tk_emperor_domain",
		"txt": ["Charm +6; Dao Heart +4; foes of your realm deal −8%.", "Treats foes a minor realm higher as equals; the Domain suppresses one major realm above."]},
	"chaos_body": {"name": "Chaos Body", "cn": "混沌体", "tier": "legendary", "col": Color(0.6, 0.6, 0.65),
		"mods": {"no_mismatch": 1, "cult_qc": -0.15, "attention": 0.3}, "gp": {"cult": 0.25}, "skill": "tk_chaos_qi",
		"txt": ["No element-mismatch penalty; every element matches at 60 purity; cultivation ×0.85 in QC; Heaven's attention ×1.3.", "The slow start becomes ×1.25; Chaos Domain."]},
	"dao_embryo": {"name": "Innate Dao Embryo", "cn": "先天道胎", "tier": "legendary", "col": Color(0.9, 0.95, 0.75),
		"mods": {"comprehension": 12, "mastery": 1.0, "insight_events": 1.0}, "gp": {"bt": 0.05}, "skill": "tk_dao_resonance",
		"txt": ["Comprehension +12; art mastery ×1.5; insight events more often.", "Breakthroughs +5%; Resonance lasts 12 s."]},
	# ---- cursed (§13.2): huge power, a doom you must cure or master ----
	"severed_yin": {"name": "Severed Yin Meridians", "cn": "九阴绝脉", "tier": "cursed", "col": Color(0.45, 0.65, 0.95),
		"mods": {"el_water": 0.25, "el_ice": 0.25, "qi": 0.25}, "skill": "tk_yin_surge", "mastered": "nine_yin_sovereign",
		"doom": {"kind": "age", "age": 40.0}, "cure": ["sun_flame_fruit"],
		"txt": ["Water and Ice arts +25%; Qi +25%.", "Yin cold builds: death at age 40 in Qi Condensation, pushed back by each major realm (Foundation 100, Core 220, Nascent 450) unless cured (Sun-Flame Fruit; body forging, meridian stage)."]},
	"calamity_poison": {"name": "Calamity Poison Body", "cn": "厄毒之体", "tier": "cursed", "col": Color(0.4, 0.8, 0.2),
		"mods": {"el_poison": 0.3, "hit_poison": 1, "poison_res": 1.0}, "skill": "tk_miasma", "mastered": "poison_sovereign",
		"doom": {"kind": "erosion", "per_year": 0.02}, "cure": ["poison_seal_pill", "serpent_core"],
		"txt": ["Poison arts +30%; your hits poison; immune to poison.", "Poison erosion: max HP −2% a year in Qi Condensation (each major realm halves the rate and the erosion), death at 100%. Poison-Sealing Pills pause it; devouring the Mistvenom serpent queen's core masters it."]},
	"heaven_envied": {"name": "Heaven-Envied Body", "cn": "天妒之体", "tier": "cursed", "col": Color(0.95, 0.95, 0.6),
		"mods": {"cult": 0.3, "all_attr": 3, "attention": 1.0}, "skill": "tk_rebuke", "mastered": "heaven_defying",
		"doom": {"kind": "trib"}, "cure": ["survive_foundation"],
		"txt": ["Cultivation ×1.3; all attributes +3.", "Heaven's attention ×2; your first major tribulation adds a Jealousy wave. Failing it costs 5 extra years; survive it to master the body."]},
	"burning_blood": {"name": "Burning Blood Body", "cn": "焚血之体", "tier": "cursed", "col": Color(0.95, 0.3, 0.1),
		"mods": {"power": 0.2, "el_fire": 0.15}, "skill": "tk_blood_blaze", "mastered": "golden_crow_blood",
		"doom": {"kind": "life", "mult": -0.25}, "cure": ["frost_spirit_jade"],
		"txt": ["Power +20%; Fire +15%.", "Blood burns life: lifespan −25% in Qi Condensation, −15% from Foundation, −10% from Core. A Frost Spirit Jade halves it; body forging (blood stage) masters it."]},
	# mastered forms (never rolled)
	"nine_yin_sovereign": {"name": "Nine Yin Sovereign Body", "cn": "九阴圣体", "tier": "mastered", "col": Color(0.55, 0.8, 1.0),
		"mods": {"el_water": 0.25, "el_ice": 0.25, "qi": 0.4}, "skill": "tk_yin_surge", "skill_bonus": 1,
		"txt": ["Qi +40%; Water and Ice +25%; a freezing aura.", "Mastered from Severed Yin Meridians."]},
	"poison_sovereign": {"name": "Poison Sovereign Body", "cn": "毒尊体", "tier": "mastered", "col": Color(0.45, 0.9, 0.25),
		"mods": {"el_poison": 0.35, "hit_poison": 1, "poison_res": 1.0}, "skill": "tk_miasma", "skill_bonus": 1,
		"txt": ["Poison aura; no erosion.", "Mastered from the Calamity Poison Body."]},
	"heaven_defying": {"name": "Heaven-Defying Body", "cn": "逆天之体", "tier": "mastered", "col": Color(1.0, 0.95, 0.65),
		"mods": {"cult": 0.3, "all_attr": 3, "attention": -0.2, "trib": 0.2}, "skill": "tk_rebuke", "skill_bonus": 1,
		"txt": ["Attention ×0.8; tribulation damage −20%; cultivation ×1.3.", "Mastered from the Heaven-Envied Body."]},
	# M1b.2b forged by body forging (never rolled)
	"golden_blood": {"name": "Golden Blood", "cn": "金血", "tier": "forged", "col": Color(0.95, 0.75, 0.25),
		"mods": {"hp": 0.08, "regen": 0.002}, "skill": "tk_frenzy",
		"txt": ["HP +8%; HP regeneration.", "Forged at the blood stage of body forging."]},
	"divine_body": {"name": "Forged Divine Body", "cn": "神体", "tier": "forged", "col": Color(1.0, 0.85, 0.4),
		"mods": {"body": 10, "hp": 0.15, "dr": 0.08}, "skill": "tk_vajra", "skill_bonus": 1,
		"txt": ["Body +10; HP +15%; damage taken −8%.", "The ninth stage of body forging."]},
	"golden_crow_blood": {"name": "Golden Crow Blood Body", "cn": "金乌血体", "tier": "mastered", "col": Color(1.0, 0.7, 0.2),
		"mods": {"power": 0.3, "el_fire": 0.15, "regen": 0.004}, "skill": "tk_blood_blaze", "skill_bonus": 1,
		"txt": ["Power +30%; HP regeneration.", "Mastered from the Burning Blood Body."]},
}

const BONES := {
	"golden_skeleton": {"name": "Golden Skeleton", "cn": "金骨", "tier": "forged", "col": Color(0.95, 0.8, 0.35),
		"mods": {"body": 4, "dr": 0.04}, "skill": "tk_dragon_claw",
		"txt": ["Body +4; damage taken −4%.", "Forged at the bone stage of body forging."]},
	"jade_marrow": {"name": "Jade Marrow Bone", "cn": "玉髓骨", "tier": "minor", "col": Color(0.6, 0.95, 0.8),
		"mods": {"vitality": 6, "purge": 1.0, "charm": 4, "pill": 0.25}, "gp": {"purge": 1.0}, "skill": "tk_jade_purity",
		"txt": ["Vitality +6; impurity purges ×2; Charm +4.", "×3 purges; immune to impurity from pills."]},
	"kirin": {"name": "Kirin Bone", "cn": "麒麟骨", "tier": "minor", "col": Color(0.95, 0.75, 0.35),
		"mods": {"fortune": 6, "loot": 0.15}, "gp": {"fortune": 4}, "skill": "tk_kirin_blessing",
		"txt": ["Fortune +6; better loot; more fortunate events.", "Fortune +10; the Blessing twice."]},
	"dragon_bone": {"name": "True Dragon Bone", "cn": "真龙骨", "tier": "rare", "col": Color(0.9, 0.75, 0.3),
		"mods": {"body": 8, "hp": 0.15}, "gp": {"hp": 0.1}, "skill": "tk_dragon_claw",
		"txt": ["Body +8; HP +15%.", "HP +25%; a Dragon Roar is added."]},
	"sword_bone": {"name": "Sword Bone", "cn": "剑骨", "tier": "rare", "col": Color(0.92, 0.92, 0.88),
		"mods": {"crit": 0.05, "crit_dmg": 0.2}, "gp": {"crit_dmg": 0.2}, "skill": "tk_bone_sword",
		"txt": ["Crit +5%; crit damage +20%.", "Crit damage +40%; the wave splits."]},
	"dao_bone": {"name": "Dao Bone", "cn": "道骨", "tier": "rare", "col": Color(0.85, 0.9, 0.7),
		"mods": {"comprehension": 8, "bt": 0.05, "demon": 0.1}, "gp": {"demon": 0.1}, "skill": "tk_dao_seal",
		"txt": ["Comprehension +8; breakthroughs +5%; heart demon −10%.", "−20% heart demon; the Seal hits an area."]},
	"rebel_bone": {"name": "Rebel Bone", "cn": "反骨", "tier": "rare", "col": Color(0.75, 0.25, 0.3),
		"mods": {"higher_realm": 0.15, "trib": 0.15, "attention": 0.1}, "gp": {"higher_realm": 0.1}, "skill": "tk_defy_heaven",
		"txt": ["+15% damage against higher-realm foes; tribulation lightning −15%; Heaven's attention +10%.", "+25%; Defy also heals."]},
	"fiend_bone": {"name": "Fiend Bone", "cn": "魔骨", "tier": "rare", "col": Color(0.5, 0.15, 0.25), "demonic": true,
		"mods": {"demonic": 0.2, "impurity_cap": 30, "graft": 0.1}, "gp": {"demonic": 0.1}, "skill": "tk_fiend_grip",
		"txt": ["Demonic arts +20%; impurity cap +30; graft success +10%.", "+30%; drains in an area."]},
	"phoenix_bone": {"name": "Phoenix Bone", "cn": "凤骨", "tier": "rare", "col": Color(1.0, 0.45, 0.2),
		"mods": {"el_fire": 0.1, "nirvana": 1}, "skill": "tk_rebirth_flame",
		"txt": ["Fire +10%; Nirvana: once per life, survive death at 50% HP.", "Nirvana recharges every 50 years; revive at 50%."]},
	"immortal_bone": {"name": "Immortal Bone", "cn": "仙骨", "tier": "legendary", "col": Color(0.85, 1.0, 1.0),
		"mods": {"life": 0.15, "trib_bt": 0.1, "qi_regen": 0.2}, "gp": {"life": 0.15}, "skill": "tk_immortal_aura",
		"txt": ["Lifespan +15%; tribulation success +10%; qi regeneration +20%.", "Lifespan +30%; the Aura is permanent."]},
	"supreme_bone": {"name": "Supreme Bone", "cn": "至尊骨", "tier": "legendary", "col": Color(1.0, 0.9, 0.55),
		"mods": {"all_attr": 4}, "gp": {"all_attr": 4}, "skill": "tk_supreme",
		"txt": ["All 9 attributes +4; the bone diggers' favourite target.", "All +8; the technique evolves."]},
}

const EYES := {
	"spirit_eye": {"name": "Spirit-Seeing Eye", "cn": "灵视之眼", "tier": "minor", "col": Color(0.6, 0.95, 0.85),
		"mods": {"inspect": 10, "treasure_sense": 1}, "gp": {"inspect": 10}, "skill": "tk_qi_sight",
		"txt": ["Sees qi flows: senses hidden treasure; +10 to inspection; reveals stealthy foes.", "Marks last longer."]},
	"hawk_eye": {"name": "Hawk-Spirit Eye", "cn": "鹰灵眼", "tier": "minor", "col": Color(0.9, 0.75, 0.45),
		"mods": {"range": 0.15, "far_crit": 0.1}, "gp": {"range": 0.1}, "skill": "tk_hawk_lock",
		"txt": ["+15% projectile range; +10% crit against far targets.", "Lock lasts 5 shots."]},
	"truth_eye": {"name": "Truth-Seeing Eye", "cn": "破妄之眼", "tier": "rare", "col": Color(0.95, 0.95, 1.0),
		"mods": {"illusion_immune": 1, "inspect": 5}, "skill": "tk_dispel_gaze",
		"txt": ["Immune to illusions; sees through disguises in events.", "Dispel also silences."]},
	"heaven_eye": {"name": "Heavenly Eye", "cn": "天眼", "tier": "rare", "col": Color(1.0, 0.9, 0.5),
		"mods": {"divine_sense": 10, "inspect": 20}, "gp": {"divine_sense": 5}, "skill": "tk_heaven_gaze",
		"txt": ["Divine Sense +10; inspects as if DS +20.", "The beam widens."]},
	"sun_moon": {"name": "Sun-Moon Eyes", "cn": "日月瞳", "tier": "rare", "col": Color(1.0, 0.8, 0.6),
		"mods": {"el_fire": 0.12, "el_ice": 0.12, "el_water": 0.12}, "gp": {"el_fire": 0.08, "el_ice": 0.08, "el_water": 0.08}, "skill": "tk_sun_moon",
		"txt": ["Fire and Ice/Water arts +12%.", "+20%; the cone doubles."]},
	"fiend_eye": {"name": "Fiend Eye", "cn": "魔眼", "tier": "rare", "col": Color(0.7, 0.1, 0.25), "demonic": true,
		"mods": {"demonic": 0.1, "awe": 1}, "skill": "tk_terror_gaze",
		"txt": ["Demonic arts +10%; weaker foes sometimes flee.", "Fear lasts 3 s."]},
	"double_pupil": {"name": "Double Pupils", "cn": "重瞳", "tier": "legendary", "col": Color(0.95, 0.85, 1.0),
		"mods": {"crit": 0.1, "inspect": 99, "illusion_immune": 1}, "gp": {"crit": 0.05}, "skill": "tk_pupil_light",
		"txt": ["Crit +10%; inspection always full; immune to illusions.", "Pupil Light pierces everything."]},
	"annihilation_eye": {"name": "Annihilation Eye", "cn": "灭世魔瞳", "tier": "legendary", "col": Color(0.6, 0.05, 0.1), "implant_only": true,
		"mods": {"soul_atk": 0.3, "eye_impurity": 1}, "skill": "tk_annihilation",
		"txt": ["A dead god's eye (implant only). Soul attack +30%; impurity +1 a month unless Soul ≥ 40.", "The gaze grows."]},
}

## Awakened skills (slot "talent": V physique, B bone, N eye). kind picks the combat executor
## (CombatWorld._talent_skill); numbers scale ×(1 + 0.25 × (level − 1)) with the talent's stage.
const SKILLS := {
	"tk_frenzy":         {"name": "Battle Frenzy",     "glyph": "战", "cd": 20.0, "range": 0.0,   "kind": "buff",  "p": {"atk_speed": 0.3, "dur": 6.0}},
	"tk_vajra":          {"name": "Vajra Shell",       "glyph": "刚", "cd": 22.0, "range": 0.0,   "kind": "buff",  "p": {"dr": 0.7, "dur": 4.0}},
	"tk_herb_heart":     {"name": "Herb Heart",        "glyph": "药", "cd": 25.0, "range": 0.0,   "kind": "heal",  "p": {"pct": 0.2, "qi": 40.0}},
	"tk_thunder_step":   {"name": "Thunder Step",      "glyph": "雷", "cd": 12.0, "range": 260.0, "kind": "shock", "p": {"r": 230.0, "dmg": 30.0, "fx": {"stun": 0.5, "chain": 1}, "col": Color(0.75, 0.75, 1.0), "bolt": true}},
	"tk_roar":           {"name": "Tyrant's Roar",     "glyph": "霸", "cd": 18.0, "range": 320.0, "kind": "shock", "p": {"r": 320.0, "dmg": 20.0, "fx": {"stun": 0.8}, "weaken": 6.0, "col": Color(0.9, 0.25, 0.15)}},
	"tk_immortal_light": {"name": "Immortal Light",    "glyph": "仙", "cd": 25.0, "range": 0.0,   "kind": "heal",  "p": {"pct": 0.25, "cleanse": true}},
	"tk_blazing_sun":    {"name": "Blazing Sun",       "glyph": "阳", "cd": 20.0, "range": 260.0, "kind": "aura",  "p": {"r": 260.0, "dps": 18.0, "fx": {"burn": 4.0}, "dur": 6.0, "col": Color(1.0, 0.55, 0.15)}},
	"tk_frost_moon":     {"name": "Frost Moon",        "glyph": "月", "cd": 16.0, "range": 330.0, "kind": "ring",  "p": {"n": 16, "dmg": 14.0, "fx": {"chill": 2, "slow": 1.5}, "col": Color(0.7, 0.9, 1.0)}},
	"tk_sword_intent":   {"name": "Sword Intent",      "glyph": "意", "cd": 15.0, "range": 0.0,   "kind": "buff",  "p": {"intent": 5.0, "dur": 10.0}},
	"tk_fiend_form":     {"name": "Fiend Form",        "glyph": "魔", "cd": 24.0, "range": 0.0,   "kind": "buff",  "p": {"lifesteal": 0.2, "power": 0.2, "dur": 8.0, "hp_cost": 0.1}},
	"tk_soul_storm":     {"name": "Soul Storm",        "glyph": "魂", "cd": 14.0, "range": 900.0, "kind": "volley", "p": {"n": 8, "dmg": 12.0, "fx": {"pierce_def": 1.0, "homing": 1.0}, "col": Color(0.8, 0.6, 1.0), "soul": true}},
	"tk_emperor_domain": {"name": "Emperor's Domain",  "glyph": "帝", "cd": 26.0, "range": 380.0, "kind": "zone",  "p": {"r": 380.0, "dur": 8.0, "slow": 0.3, "col": Color(1.0, 0.82, 0.3)}},
	"tk_chaos_qi":       {"name": "Chaos Qi",          "glyph": "混", "cd": 24.0, "range": 0.0,   "kind": "buff",  "p": {"chaos": 1.0, "dur": 8.0}},
	"tk_dao_resonance":  {"name": "Dao Resonance",     "glyph": "道", "cd": 24.0, "range": 0.0,   "kind": "buff",  "p": {"cd_rate": 0.45, "dur": 8.0}},
	"tk_yin_surge":      {"name": "Yin Frost Surge",   "glyph": "阴", "cd": 16.0, "range": 360.0, "kind": "ring",  "p": {"n": 20, "dmg": 16.0, "fx": {"chill": 3, "slow": 2.0}, "col": Color(0.55, 0.75, 1.0)}},
	"tk_miasma":         {"name": "Calamity Miasma",   "glyph": "毒", "cd": 18.0, "range": 240.0, "kind": "aura",  "p": {"r": 240.0, "dps": 14.0, "fx": {"poison": 3.0, "poison_stack": 1}, "dur": 6.0, "col": Color(0.4, 0.85, 0.2)}},
	"tk_rebuke":         {"name": "Heaven's Rebuke",   "glyph": "天", "cd": 16.0, "range": 900.0, "kind": "beam",  "p": {"dmg": 60.0, "w": 34.0, "fx": {"pierce_def": 0.5}, "col": Color(1.0, 0.95, 0.6)}},
	"tk_blood_blaze":    {"name": "Blood Blaze",       "glyph": "焚", "cd": 18.0, "range": 0.0,   "kind": "buff",  "p": {"power": 0.3, "burn_hits": 1.0, "dur": 6.0, "hp_cost": 0.05}},
	"tk_jade_purity":    {"name": "Jade Purity",       "glyph": "玉", "cd": 20.0, "range": 0.0,   "kind": "heal",  "p": {"pct": 0.05, "cleanse": true, "shield": 80.0}},
	"tk_kirin_blessing": {"name": "Kirin's Blessing",  "glyph": "麟", "cd": 20.0, "range": 0.0,   "kind": "buff",  "p": {"crit": 1.0, "dur": 4.0}},
	"tk_dragon_claw":    {"name": "Dragon Claw",       "glyph": "龙", "cd": 10.0, "range": 260.0, "kind": "strike", "p": {"r": 140.0, "dmg": 55.0, "at": 130.0, "knock": 400.0, "col": Color(1.0, 0.8, 0.35)}},
	"tk_bone_sword":     {"name": "Bone Sword",        "glyph": "骨", "cd": 10.0, "range": 800.0, "kind": "fan",   "p": {"n": 3, "spread": 20.0, "dmg": 26.0, "col": Color(0.95, 0.95, 0.88)}},
	"tk_dao_seal":       {"name": "Dao Seal",          "glyph": "封", "cd": 18.0, "range": 700.0, "kind": "seal",  "p": {"silence": 4.0, "stun": 0.6, "r": 200.0}},
	"tk_defy_heaven":    {"name": "Defy Heaven",       "glyph": "逆", "cd": 20.0, "range": 0.0,   "kind": "buff",  "p": {"defy": 1.0, "dur": 6.0}},
	"tk_fiend_grip":     {"name": "Fiend Grip",        "glyph": "噬", "cd": 12.0, "range": 520.0, "kind": "drain", "p": {"dmg": 35.0, "qi": 20.0}},
	"tk_rebirth_flame":  {"name": "Rebirth Flame",     "glyph": "凤", "cd": 0.0,  "range": 0.0,   "kind": "passive", "p": {"revive": 0.3}},
	"tk_immortal_aura":  {"name": "Immortal Aura",     "glyph": "灵", "cd": 24.0, "range": 400.0, "kind": "aura_heal", "p": {"r": 400.0, "dur": 8.0, "hp": 0.02, "qi": 3.0, "col": Color(0.8, 1.0, 1.0)}},
	"tk_supreme":        {"name": "Supreme Technique", "glyph": "尊", "cd": 14.0, "range": 800.0, "kind": "supreme", "p": {"dmg": 70.0}},
	"tk_qi_sight":       {"name": "Qi Sight",          "glyph": "视", "cd": 14.0, "range": 700.0, "kind": "cone",  "p": {"angle": 50.0, "vuln": 6.0}},
	"tk_hawk_lock":      {"name": "Hawk Lock",         "glyph": "鹰", "cd": 12.0, "range": 0.0,   "kind": "buff",  "p": {"homing": 3.0, "dur": 8.0}},
	"tk_dispel_gaze":    {"name": "Dispel Gaze",       "glyph": "破", "cd": 14.0, "range": 650.0, "kind": "cone",  "p": {"angle": 45.0, "dispel": true, "stun": 0.3}},
	"tk_heaven_gaze":    {"name": "Heaven Gaze",       "glyph": "眼", "cd": 12.0, "range": 900.0, "kind": "beam",  "p": {"dmg": 45.0, "w": 30.0, "fx": {}, "col": Color(1.0, 0.9, 0.5)}},
	"tk_sun_moon":       {"name": "Sun-Moon Gaze",     "glyph": "瞳", "cd": 14.0, "range": 600.0, "kind": "fan",   "p": {"n": 9, "spread": 50.0, "dmg": 12.0, "fx": {"burn": 3.0, "chill": 1}, "col": Color(1.0, 0.8, 0.6)}},
	"tk_terror_gaze":    {"name": "Terror Gaze",       "glyph": "恐", "cd": 16.0, "range": 600.0, "kind": "cone",  "p": {"angle": 60.0, "fear": 2.0}},
	"tk_pupil_light":    {"name": "Pupil Light",       "glyph": "重", "cd": 14.0, "range": 1000.0, "kind": "beam", "p": {"dmg": 70.0, "w": 40.0, "fx": {"pierce_def": 1.0}, "col": Color(0.95, 0.85, 1.0)}},
	"tk_annihilation":   {"name": "Annihilation Gaze", "glyph": "灭", "cd": 30.0, "range": 800.0, "kind": "blast", "p": {"r": 260.0, "dmg": 90.0, "col": Color(0.6, 0.05, 0.1)}},
	# M1b.2b artifacts (Z / C)
	"tk_ar_bell":        {"name": "Purple-Gold Bell",  "glyph": "钟", "cd": 14.0, "range": 280.0, "kind": "shock", "p": {"r": 270.0, "dmg": 18.0, "fx": {"stun": 1.0}, "col": Color(0.75, 0.5, 1.0)}},
	"tk_ar_mirror":      {"name": "Mirror of Reflection", "glyph": "镜", "cd": 16.0, "range": 0.0, "kind": "buff", "p": {"reflect": 1.0, "dur": 2.5}},
	"tk_ar_seal":        {"name": "Mountain Seal",     "glyph": "山", "cd": 12.0, "range": 750.0, "kind": "blast", "p": {"r": 180.0, "dmg": 50.0, "fx": {"stun": 0.6}, "col": Color(0.7, 0.6, 0.45)}},
	"tk_ar_gourd":       {"name": "Spirit-Swallowing Gourd", "glyph": "葫", "cd": 18.0, "range": 0.0, "kind": "buff", "p": {"absorb": 1.0, "dur": 3.0}},
	"tk_ar_pagoda":      {"name": "Prison Pagoda",     "glyph": "塔", "cd": 20.0, "range": 700.0, "kind": "seal", "p": {"silence": 3.0, "stun": 3.0, "r": 120.0}},
	"tk_ar_needles":     {"name": "Thousand Needles",  "glyph": "针", "cd": 8.0,  "range": 650.0, "kind": "fan", "p": {"n": 9, "spread": 70.0, "dmg": 9.0, "col": Color(0.85, 0.85, 0.9)}},
	"tk_ar_banner":      {"name": "Soul Banner",       "glyph": "幡", "cd": 25.0, "range": 900.0, "kind": "summon", "p": {"n": 2}},
}

## M1b.2b (DESIGN/14 §4): each talent's unique function, shown on the Talents tab. [C] cultivation, [W] world,
## [F] combat, [A] arts and crafts. "(arts phase)" / "(crafts phase)" / "(2c events)" mark parts that switch on later.
const FUNCTIONS := {
	"war_body": "[C] Battle cultivation: no fight-fatigue penalty on battle insight; +50% insight from beast kings.",
	"vajra": "[F] Cannot be stunned or knocked back while above half HP. [A] Body forging costs half and failures never injure.",
	"medicine_king": "[W] Pill sense: pills cost 20% less and Qi Gathering Pills give +50%. [A] Alchemy success (crafts phase).",
	"thunder_body": "[C] Tribulation feast: surviving a tribulation fills half your next bar. [F] Lightning that hits you restores qi. Thundercloud Cliffs suit you (×1.3).",
	"tyrant": "[F] Rage: taking damage fills a rage meter; full rage makes your next 5 hits stagger foes for +30%. [W] Intimidation options (2c events).",
	"immortal": "[C] Qi vortex: seclusion pulls in 25% more qi, and failed minor breakthroughs never injure you.",
	"nine_yang": "[F] A heat aura burns foes next to you. [C] Fire places ×1.3. [W] Harmony with a Nine Yin partner (companions phase, 18+).",
	"nine_yin": "[F] A chill aura slows foes next to you. [C] Water places ×1.3. [W] Harmony with a Nine Yang partner (companions phase, 18+).",
	"sword_body": "[F] Every 10 sword or saber hits grant a sword-intent stack (pierce + crit, up to 3). [A] Sword mastery ×2 (arts phase). [W] Sword marks in ruins (2c).",
	"fiend_body": "[F] +5% lifesteal on every basic hit. [C] Devour and sacrifice yield more, with less impurity.",
	"ethereal": "[F] Soul attacks ×1.5. [W] Sees spirits and scouts ruins (2c events).",
	"emperor": "[W] Imperial presence: human ambushers may kneel and hand over their pouch instead of fighting (40%, 60% once awakened).",
	"chaos_body": "[A] Switch your basic attack to any of the five elements. [C] Every place counts as your element.",
	"dao_embryo": "[C] Enlightenment: insight events twice as common, each also +1 Comprehension. [A] Mastery ×2 (arts phase).",
	"severed_yin": "[C] Water places ×1.3.", "calamity_poison": "[C] Poison places (the marsh) ×1.5.", "heaven_envied": "[C] Cultivates fast anywhere.",
	"burning_blood": "[C] Fire places ×1.3.",
	"golden_skeleton": "[F] Forged bone: Body +4, damage taken −4%; Dragon Claw talent skill.",
	"golden_blood": "[F] Forged blood: HP +8% and steady regeneration; masters the Burning Blood curse when forged over it.",
	"divine_body": "[F] Forged Divine Body: Body +10, HP +15%, damage taken −8%; Vajra skill +1 rank.",
	"jade_marrow": "[C] Purity: impurity purges ×2 and pills +25%. [A] Graft success +.",
	"kirin": "[W] Auspicious: about once a year a fortunate encounter brings spirit stones. Loot +15%.",
	"dragon_bone": "[W][F] Dragon might: lesser beasts deal −20% to you and a quarter of them flee. Beast kings may yield a core (2c).",
	"sword_bone": "[F] Last stand: once per fight, below 30% HP, the bone sword emerges and you hit ×3 for 4 seconds.",
	"dao_bone": "[C] A failed minor breakthrough loses no base; Dao Contemplation twice as effective.",
	"rebel_bone": "[F] Defiance: +1% power per 10 Heaven's attention (up to +25%); weaker tribulation lightning. [W] Defy options (2c).",
	"fiend_bone": "[A] Graft success +10%, impurity cap +30 (demonic path).",
	"phoenix_bone": "[F] Rebirth Flame once per fight (awakened); Nirvana once per life.",
	"immortal_bone": "[C] Ascension sense: +10 foundation quality at every major breakthrough.",
	"supreme_bone": "[F] An innate Supreme Technique. [W] Bone diggers covet it.",
	"spirit_eye": "[W] Qi sight: each month a hidden spot (stones, herbs, tea) glints near you on the map; go there to collect it.",
	"hawk_eye": "[W] Sees ambushes on the road: you may take a detour (+1 day) instead. [F] Longer range.",
	"truth_eye": "[W] Sees through lies and disguises (2c events). [F] Immune to illusions.",
	"heaven_eye": "[W] Glimpse of fate: event choices hint at their outcome (2c events). Inspection +20.",
	"sun_moon": "[F] Burning and freezing gaze. [C] Fire and Water places ×1.2.",
	"fiend_eye": "[W] Weaker foes sometimes flee; intimidation options (2c).",
	"double_pupil": "[F][A] Copy: after defeating a human cultivator you learn their basic art (their form).",
	"annihilation_eye": "Implant only.",
}

const KINDS := {"physique": PHYSIQUES, "bone": BONES, "eye": EYES}
const KIND_NAME := {"physique": "Physique", "bone": "Bone", "eye": "Eyes"}
const STAGES := ["Dormant", "Awakened", "Great Perfection", "Ultimate"]
const TIER_COL := {"minor": Color(0.35, 0.55, 0.35), "rare": Color(0.25, 0.4, 0.7), "legendary": Color(0.75, 0.55, 0.1),
	"cursed": Color(0.55, 0.1, 0.45), "mastered": Color(0.75, 0.55, 0.1), "forged": Color(0.6, 0.45, 0.2)}

## M1b.2b (your note 7): curse deadlines grow with your realm.
const YIN_DEADLINE := [40.0, 40.0, 100.0, 220.0, 450.0]
const BURN_LOSS := [0.25, 0.25, 0.15, 0.10, 0.10]
static func yin_deadline(realm: int) -> float:
	return YIN_DEADLINE[clampi(realm, 0, 4)]

## Odds per origin (DESIGN §2.1 / §13): [none, minor, rare, cursed, legendary].
const ODDS := {
	"physique": {"default": [70, 18, 8, 2, 2], "genius": [30, 20, 38, 2, 10]},
	"bone": {"default": [75, 15, 8.5, 0, 1.5], "genius": [40, 20, 32, 0, 8]},
	"eye": {"default": [88, 6, 5, 0, 1], "genius": [76, 12, 10, 0, 2]},
}
const TIER_ORDER := ["", "minor", "rare", "cursed", "legendary"]

static func data(kind: String, id: String) -> Dictionary:
	return (KINDS[kind] as Dictionary).get(id, {})

## Roll one slot. Demonic-flavoured entries weigh ×3 for the demonic origin. need_rare: rare or better only
## (the genius is guaranteed one rare-or-better physique or bone).
static func roll(kind: String, origin: String, rng: RandomNumberGenerator, need_rare := false) -> Dictionary:
	var odds: Array = (ODDS[kind].get(origin, ODDS[kind]["default"]) as Array).duplicate()
	if need_rare:
		odds[0] = 0
		odds[1] = 0
		odds[3] = 0
	var t: String = TIER_ORDER[_weighted(odds, rng)]
	if t == "":
		return {}
	return {"id": _pick_in_tier(kind, t, origin, rng), "stage": 0, "hidden": origin == "mortal"}

static func _pick_in_tier(kind: String, t: String, origin: String, rng: RandomNumberGenerator) -> String:
	var ids := []
	var w := []
	var tbl: Dictionary = KINDS[kind]
	for id in tbl:
		var d: Dictionary = tbl[id]
		if d.tier != t or d.get("implant_only", false):
			continue
		ids.append(id)
		w.append(3.0 if origin == "demonic" and d.get("demonic", false) else 1.0)
	if ids.is_empty():
		return ""
	return String(ids[_weighted(w, rng)])

static func is_rare_plus(kind: String, t: Dictionary) -> bool:
	return not t.is_empty() and String(data(kind, String(t.get("id", ""))).get("tier", "")) in ["rare", "legendary", "mastered"]

## Roll physique, bone and eye for an origin (with the genius guarantee).
static func roll_set(origin: String, rng: RandomNumberGenerator) -> Dictionary:
	var out := {"physique": roll("physique", origin, rng), "bone": roll("bone", origin, rng), "eye": roll("eye", origin, rng)}
	if origin == "genius" and not is_rare_plus("physique", out.physique) and not is_rare_plus("bone", out.bone):
		out["physique"] = roll("physique", origin, rng, true)
	return out

## Entries a Choice-mode player may pick (minor tier).
static func choices(kind: String) -> Array:
	var out := []
	for id in KINDS[kind]:
		if KINDS[kind][id].tier == "minor":
			out.append(id)
	return out

static func stage_for_realm(realm: int) -> int:
	return clampi(realm - 1, 0, 3)   # QC dormant, FE awakened, CF great perfection, NS ultimate

static func label(kind: String, t: Dictionary) -> String:
	if t.is_empty() or String(t.get("id", "")) == "":
		return "None"
	if t.get("hidden", false):
		return "??? (unrevealed)"
	var d := data(kind, String(t.id))
	return "%s %s · %s" % [d.name, d.cn, STAGES[int(t.get("stage", 0))]]

## Summed mods of a cultivator's physique, bone and eye at their stages (hidden ones still work).
static func mods(slots: Array) -> Dictionary:
	var out := {}
	for pair in slots:   # [kind, slot dict]
		var t: Dictionary = pair[1]
		if t.is_empty() or String(t.get("id", "")) == "":
			continue
		var d := data(String(pair[0]), String(t.id))
		if d.is_empty():
			continue
		var st := int(t.get("stage", 0))
		var parts: Array = [d.get("mods", {})]
		if st >= 2: parts.append(d.get("gp", {}))
		if st >= 3: parts.append(d.get("ult", {}))
		for m in parts:
			for k in m:
				out[k] = float(out.get(k, 0.0)) + float(m[k])
	return out

## The awakened skill ids [V physique, B bone, N eye] with their level (stage + bonus), "" when not awakened.
static func skills(slots: Array) -> Array:
	var out := []
	for pair in slots:
		var t: Dictionary = pair[1]
		var id := String(t.get("id", ""))
		if id == "" or int(t.get("stage", 0)) < 1:
			out.append(["", 0])
			continue
		var d := data(String(pair[0]), id)
		out.append([String(d.get("skill", "")), int(t.stage) + int(d.get("skill_bonus", 0))])
	return out
