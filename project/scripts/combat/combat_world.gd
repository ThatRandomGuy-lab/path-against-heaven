class_name CombatWorld
extends Node2D
## Top-down combat world (combat v2.1). Modes: "map" (Baishou hunt + Wolf King), "duel_rival",
## "duel_elder" (arena duels), "stress" (bullet benchmark). step(dt) advances everything
## deterministically from a seed: real-time play, auto-resolve and headless bots share one code path.
## Party: hero + up to 3 companions (team 0); `player` is whoever you control (G: Take Over).

signal finished(result: String)
signal message(text: String, col: Color)

var rng := RandomNumberGenerator.new()
var mode := "map"
var title := ""
var headless := false
var bounds := Rect2(0, 0, 4200, 2800)
var arena_center := Vector2.ZERO
var arena_radius := 0.0
var entities: Node2D
var props_layer: Node2D           # prop art: always drawn behind characters (06c §11, M0e)
var _prop_grid := {}              # Vector2i cell -> [prop index] for movement/projectile blocking
const PROP_CELL := 256.0
var bullets: BulletSystem
var fx_layer: Node2D
var camera: Camera2D
var zoom_target := 1.0
var hero: Actor
var player: Actor                # currently controlled
var player_brain: Brain2D        # brain of the controlled actor (used when auto-battle is on)
var player_auto := false
var _queued_item := -1           # M1b.2c: quick-item slot pressed (keys 1-5 / request_item), applied in step()
var party: Array[Actor] = []
var actors: Array[Actor] = []
var brains := {}                 # Actor -> Brain2D (every non-hero actor, plus the hero)
var props: Array = []
var loot: Array = []
var emitters: Array = []
var domains: Array = []          # {pos, r, t, dur, team, node}
var fx: Array = []
var running := true
var result := ""
var elapsed := 0.0
var boss: Actor
var last_target: Actor
var flee_t := 0.0
var flee_cd := 0.0
var fleeing := false
var _hostile_cache := {}
var _frame := 0
var _prop_set := "kit"
var combo_glyphs := 0
var situational := "none"         # "friend": a friend happens to be nearby (prototype stand-in for the world sim)
var _friend_joined := false
var boss_ultimates := 0
var strike_hits := 0              # M1b.2c 1.3a: telegraphed strikes that actually damaged the hero (auto-dodge tests)
var tech_hits := {}               # M1b.2c 1.3b: per-tech direct hits on the hero (boulder, dive, charge, lunge); auto-dodge tests

const ENEMIES := {
	"wolf":       {"name": "Spirit Wolf", "realm": "Qi Condensation, 6th Layer", "tier": 1.5, "rig": "wolf", "scale": 0.15, "kind": "beast", "hp": 70.0, "speed": 300.0, "radius": 34.0, "techs": ["bite", "pounce"], "range": 70.0, "dodge": 0.0, "level": 1.0},
	"wolf_alpha": {"name": "Alpha Wolf", "realm": "Qi Condensation, 10th Layer", "tier": 1.75, "rig": "wolf", "scale": 0.20, "kind": "beast", "hp": 170.0, "speed": 320.0, "radius": 44.0, "techs": ["howl", "pounce", "bite"], "range": 80.0, "dodge": 0.0, "level": 1.2},
	"cub":        {"name": "Wolf Cub", "realm": "Qi Condensation, 2nd Layer", "tier": 1.0, "rig": "wolf", "scale": 0.085, "kind": "swarm", "hp": 16.0, "speed": 370.0, "radius": 20.0, "techs": ["nip"], "range": 40.0, "dodge": 0.0, "level": 0.6},
	"wolf_king":  {"name": "Silvermane Wolf King", "realm": "Foundation Establishment, Peak Stage · Beast King", "tier": 2.75, "rig": "wolf_king", "scale": 0.55, "kind": "boss", "hp": 5200.0, "speed": 250.0, "radius": 110.0, "techs": ["sweep", "stomp", "howl_wave", "summon_cubs"], "range": 200.0, "dodge": 0.0, "level": 2.0},
	# M1a.1 beasts (base stats; each hunting ground scales them to its realm band)
	"boar":       {"name": "Iron-hide Boar", "realm": "", "tier": 1.5, "rig": "boar", "scale": 0.17, "kind": "beast", "hp": 150.0, "speed": 270.0, "radius": 46.0, "techs": ["charge", "tusk"], "range": 110.0, "dodge": 0.0, "level": 1.0, "armor": 0.25},
	"boar_king":  {"name": "Iron-hide Boar King", "realm": "", "tier": 1.9, "rig": "boar", "scale": 0.30, "kind": "boss", "hp": 3000.0, "speed": 250.0, "radius": 82.0, "techs": ["charge", "tusk", "stomp"], "range": 150.0, "dodge": 0.0, "level": 1.4, "armor": 0.3},
	"ape":        {"name": "Stone-arm Spirit Ape", "realm": "", "tier": 1.6, "rig": "ape", "scale": 0.19, "kind": "beast", "hp": 210.0, "speed": 235.0, "radius": 50.0, "techs": ["boulder", "ape_slam", "swipe"], "range": 320.0, "dodge": 0.0, "level": 1.1, "enrage": true},
	"ape_king":   {"name": "Stone-arm Ape King", "realm": "", "tier": 2.0, "rig": "ape", "scale": 0.28, "kind": "boss", "hp": 3400.0, "speed": 230.0, "radius": 90.0, "techs": ["boulder", "ape_slam", "swipe", "boulder_rain"], "range": 330.0, "dodge": 0.0, "level": 1.5, "enrage": true},
	"serpent":    {"name": "Venom Serpent", "realm": "", "tier": 1.7, "rig": "serpent", "scale": 0.22, "kind": "beast", "hp": 180.0, "speed": 290.0, "radius": 40.0, "techs": ["spit", "lunge"], "range": 400.0, "dodge": 0.15, "level": 1.1},
	"serpent_queen": {"name": "Venom Serpent Queen", "realm": "", "tier": 2.1, "rig": "serpent", "scale": 0.34, "kind": "boss", "hp": 3600.0, "speed": 270.0, "radius": 80.0, "techs": ["spit", "lunge", "venom_rain"], "range": 420.0, "dodge": 0.0, "level": 1.5},
	"hawk":       {"name": "Thunder Hawk", "realm": "", "tier": 1.8, "rig": "hawk", "scale": 0.16, "kind": "beast", "hp": 160.0, "speed": 380.0, "radius": 40.0, "techs": ["dive", "thunder_call"], "range": 480.0, "dodge": 0.25, "level": 1.15, "fly": 70.0},
	"hawk_lord":  {"name": "Thunder Hawk Lord", "realm": "", "tier": 2.3, "rig": "hawk", "scale": 0.26, "kind": "boss", "hp": 4000.0, "speed": 360.0, "radius": 80.0, "techs": ["dive", "thunder_call", "storm"], "range": 520.0, "dodge": 0.0, "level": 1.6, "fly": 90.0},
	"rogue":      {"name": "Rogue Disciple", "realm": "Qi Condensation, 12th Layer", "tier": 1.75, "rig": "m_v2", "scale": 0.17, "kind": "human", "hp": 170.0, "speed": 290.0, "radius": 28.0, "element": "fire", "form": "sword", "techs": ["fan3"], "range": 360.0, "dodge": 0.35, "level": 1.0, "tint": Color(1.0, 0.72, 0.62)},
	"caster":     {"name": "Tide Adept", "realm": "Foundation Establishment 1", "tier": 2.0, "rig": "m_v2", "scale": 0.17, "kind": "human", "hp": 150.0, "speed": 270.0, "radius": 28.0, "element": "water", "form": "spell", "techs": ["mines", "ring8"], "range": 480.0, "dodge": 0.45, "level": 1.3, "tint": Color(0.7, 0.85, 1.1)},
	"elder":      {"name": "Rogue Elder", "realm": "Core Formation 1", "tier": 3.0, "rig": "m_v2", "scale": 0.25, "kind": "boss", "hp": 2600.0, "speed": 230.0, "radius": 40.0, "element": "blood", "form": "palm", "techs": ["slam", "ring12", "fan7"], "range": 420.0, "dodge": 0.0, "level": 3.0, "tint": Color(0.75, 0.45, 0.8)},
	"hunter":     {"name": "Bounty Hunter", "realm": "Qi Condensation, 10th Layer", "tier": 1.75, "rig": "m_v2", "scale": 0.17, "kind": "human", "hp": 190.0, "speed": 300.0, "radius": 28.0, "element": "metal", "form": "sword", "techs": ["fan3"], "range": 380.0, "dodge": 0.4, "level": 1.1, "tint": Color(0.92, 0.96, 1.12)},
	"digger":     {"name": "Bone Digger", "realm": "Qi Condensation, 12th Layer", "tier": 1.9, "rig": "m_v2", "scale": 0.18, "kind": "human", "hp": 320.0, "speed": 300.0, "radius": 30.0, "element": "poison", "form": "finger", "techs": ["fan7"], "range": 420.0, "dodge": 0.35, "level": 1.3, "tint": Color(0.7, 0.85, 0.7)},
	"rival":      {"name": "Rival Disciple", "realm": "Foundation Establishment 1", "tier": 2.0, "rig": "m_v2", "scale": 0.17, "kind": "human", "hp": 420.0, "speed": 330.0, "radius": 28.0, "element": "lightning", "form": "finger", "techs": [], "range": 420.0, "dodge": 0.6, "level": 1.0, "tint": Color(0.85, 0.85, 1.15), "swords": 1},
}

## Prototype companions (generic test allies; real companions come with their own art in M2).
const ALLIES := [
	{"name": "Test Ally · Iron Spear", "element": "metal", "form": "spear", "techs": ["fan", "qi_barrier", "swords"], "tint": Color(0.95, 0.9, 0.75), "swords": 2},
	{"name": "Test Ally · Tide Healer", "element": "water", "form": "spell", "techs": ["heal", "frost_ring", "spike"], "tint": Color(0.75, 0.9, 1.15)},
	{"name": "Test Ally · Wood Fist", "element": "wood", "form": "fist", "techs": ["sword_wall", "qi_barrier", "frost_ring"], "tint": Color(0.8, 1.05, 0.8)},
]

# ------------------------------------------------------------------ setup
var life_opts := {}                 # M1a: fights launched from the cave residence
var enemy_scale := 1.0
var kills_by_type := {}
var heaven: Actor = null            # tribulation: the unseen source of heavenly lightning
var trib_phase := -1                # tribulation: 0..2 lightning waves (5 and 8 for the later steps), then the shadow self
var trib_t := 0.0
var trib_next := 0.0

func setup(p_mode: String, opts: Dictionary = {}) -> void:
	mode = p_mode
	headless = opts.get("headless", false)
	rng.seed = int(opts.get("seed", 1))
	_common_rng.seed = rng.seed + 7919
	life_opts = opts
	enemy_scale = float(opts.get("enemy_scale", 1.0))
	props_layer = Node2D.new()
	props_layer.y_sort_enabled = true
	props_layer.z_index = -10
	add_child(props_layer)
	entities = Node2D.new()
	entities.y_sort_enabled = true
	add_child(entities)
	bullets = BulletSystem.new()
	bullets.world = self
	bullets.z_index = 20
	add_child(bullets)
	if not headless:
		bullets.setup_render()
		var hl := HazardLayer.new()
		hl.world = self
		hl.z_index = -15
		add_child(hl)
		fx_layer = FxLayer.new()
		fx_layer.world = self
		fx_layer.z_index = 30
		add_child(fx_layer)
		camera = Camera2D.new()
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 6.0
		add_child(camera)
	match mode:
		"map": _build_map(opts)
		"duel_rival": _build_duel(opts, "rival")
		"duel_elder": _build_duel(opts, "elder")
		"stress": _build_stress(opts)
		"tribulation": _build_tribulation(opts)
		"encounter": _build_encounter(opts)
	_add_companions(int(opts.get("companions", 0)) if mode != "stress" else 0)
	_add_allies(opts.get("allies", []))   # DESIGN/39: friends of your life
	situational = opts.get("situational", "none")
	if camera:
		camera.limit_left = int(bounds.position.x)
		camera.limit_top = int(bounds.position.y)
		camera.limit_right = int(bounds.end.x)
		camera.limit_bottom = int(bounds.end.y)
		camera.position = player.position
		camera.zoom = Vector2.ONE * zoom_target
		camera.reset_smoothing()

func _make_hero(pos: Vector2, opts: Dictionary) -> void:
	hero = Actor.new()
	hero.fname = "Lin Mo"
	hero.hero = true
	hero.position = pos
	entities.add_child(hero)
	var look: Dictionary = (opts.get("hero_stats", {}) as Dictionary).get("look", {"rig": "m_c1", "robe": Looks.ROBES.none, "hair": Looks.HAIR})
	hero.setup(self, look.rig, 0.17, 0, look.get("body", {}), look.get("style", ""), look.get("outfit", ""))
	hero.set_look(look)
	hero.radius = 26.0
	hero.max_hp = 420.0; hero.hp = 420.0
	var fe: bool = opts.get("realm", "fe") == "fe"
	hero.realm_tier = 2.0 if fe else 1.75
	hero.realm_name = Cultivation.realm_label(2, 0) if fe else Cultivation.realm_label(1, 12)
	hero.element = opts.get("element", "fire")
	var art := {"form": opts.get("form", "sword"), "grade": "mortal", "affixes": opts.get("affixes", []), "mastery": 5}
	art["name"] = Arts.manual_name(art.form, art.grade, hero.element)
	hero.manuals = [art]
	hero.loadouts = [
		{"basic": art, "techs": ["fan", "sword_wall", "swords"], "divine": "thunder", "mystic": "ink_domain", "move": "cloud_step", "auto": {}},
		{"basic": art, "techs": ["frost_ring", "summon_beast", "heal"], "divine": "spear_halo", "mystic": "ink_domain", "move": "blink", "auto": {}},
		{"basic": art, "techs": ["sword_rain", "qi_barrier", "spike"], "divine": "sword_storm", "mystic": "ink_domain", "move": "cloud_step", "auto": {}},
	]
	hero.items = Arts.ITEMS.duplicate(true)
	hero.set_sword_count(3)
	if opts.has("hero_stats"):
		# M1a: the cultivator's realm sets combat power; carried items and collected manuals come along
		var hs: Dictionary = opts.hero_stats
		hero.fname = String(hs.get("name", hero.fname))
		hero.power = float(hs.power)
		hero.max_hp = float(hs.hp); hero.hp = hero.max_hp
		hero.realm_tier = float(hs.tier)
		hero.realm_name = String(hs.realm_name)
		# M1b.1 equipment: robe damage reduction, pendant qi regen, ring crit, anklet speed
		hero.armor = float(hs.get("dr", 0.0))
		hero.qi_regen *= 1.0 + float(hs.get("qi_regen", 0.0))
		hero.speed *= 1.0 + float(hs.get("move", 0.0))
		hero.gear_crit = float(hs.get("crit", 0.0))
		# M1b.2 attributes and talents
		hero.crit_dmg = float(hs.get("crit_dmg", 0.8))
		hero.max_qi *= float(hs.get("qi_max", 1.0)); hero.qi = hero.max_qi
		hero.qi_cost_mult = float(hs.get("qi_cost", 1.0))
		hero.stamina_regen *= 1.0 + float(hs.get("stamina", 0.0))
		hero.cd_mult = float(hs.get("cd_mult", 1.0))
		hero.max_ds *= float(hs.get("ds_max", 1.0)); hero.ds = hero.max_ds
		hero.soul_mult = float(hs.get("soul", 1.0))
		hero.hp_regen = float(hs.get("regen", 0.0))
		hero.talent = hs.get("mods", {})
		hero.talent_skills = hs.get("skills", [])
		hero.aura_col = hs.get("aura", Color(0, 0, 0, 0))
		hero.set_meta("supreme", String(hs.get("supreme", "palm")))
		hero.set_meta("inspect", float(hs.get("inspect", 15.0)))
		hero.set_sword_count(int(hs.get("swords", 3)))
		var ci: Dictionary = opts.get("combat_items", {})
		for it in hero.items:
			it.count = int(ci.get(it.id, 0))
		var mans: Array = opts.get("manuals", [])
		if mans.size() > 0:
			hero.manuals = mans.duplicate(true)
			if opts.has("sets"):   # playtest 7, note 3: your own sets, as you left them
				hero.loadouts = Arts.clean_sets(opts.sets)
				hero.arts = opts.get("arts", {})
				for lo in hero.loadouts:
					lo["basic"] = hero.manuals[clampi(int(opts.get("art_now", 0)), 0, mans.size() - 1)]
				hero.loadout_idx = clampi(int(opts.get("set_now", 0)), 0, 2)
	hero.rebuild_basic()
	actors.append(hero)
	party.append(hero)
	var b := Brain2D.new(hero, "player", "balanced", rng.randi())
	b.gambits = Brain2D.default_gambits()
	brains[hero] = b
	player = hero
	player_brain = b

func _add_companions(n: int) -> void:
	for i in mini(n, 3):
		var d: Dictionary = ALLIES[i]
		var a := Actor.new()
		a.fname = d.name
		a.position = clamp_to_walkable(hero.position + Vector2(-90 - 60 * i, 80 * (i - 1)), 26.0)
		entities.add_child(a)
		var look := Looks.foe(["hunter", "caster", "rogue"][i % 3], "", i)
		a.setup(self, look.rig, 0.16, 0)
		a.set_look(look)
		a.radius = 26.0
		a.max_hp = 320.0; a.hp = 320.0
		a.realm_tier = hero.realm_tier
		a.realm_name = hero.realm_name
		a.element = d.element
		var art := {"form": d.form, "grade": "spirit", "affixes": [], "mastery": 5}
		a.loadouts = [{"basic": art, "techs": d.techs, "divine": "", "mystic": "", "move": "cloud_step", "auto": {}}]
		a.rebuild_basic()
		a.basic_spec.interval *= 1.2
		if d.has("swords"):
			a.set_sword_count(d.swords)
		actors.append(a)
		party.append(a)
		var b := Brain2D.new(a, "companion", "balanced", rng.randi())
		b.pref_range = 360.0 if d.form in ["spell", "finger"] else 160.0
		b.priority = ["t0", "t1", "t2"]
		brains[a] = b

## DESIGN/39 A: people of the world who travel with you, with their own look, name, art and strength.
func _add_allies(them: Array) -> void:
	for i in them.size():
		var d: Dictionary = them[i]
		var a := Actor.new()
		a.fname = d.name
		a.position = clamp_to_walkable(hero.position + Vector2(-110, -90 + 180 * i), 26.0)
		entities.add_child(a)
		var look: Dictionary = d.look
		a.setup(self, look.get("rig", "m_v2"), 0.16, 0, {}, look.get("style", ""), look.get("outfit", ""))
		a.set_look(look)
		a.radius = 26.0
		a.max_hp = float(d.hp)
		a.hp = a.max_hp
		a.power = float(d.power)
		a.realm_tier = float(d.tier)
		a.realm_name = d.realm
		a.element = d.element
		a.loadouts = [{"basic": {"form": d.form, "affixes": [], "mastery": 5}, "techs": d.techs, "divine": "", "mystic": "", "move": "cloud_step", "auto": {}}]
		a.rebuild_basic()
		a.basic_spec.interval *= 1.2
		a.set_meta("soul", String(d.id))
		if d.form == "sword":
			a.set_sword_count(2)
		actors.append(a)
		party.append(a)
		var b := Brain2D.new(a, "companion", "balanced", rng.randi())
		b.pref_range = 360.0 if d.form in ["spell", "finger"] else 160.0
		b.priority = ["t0", "t1", "t2"]
		brains[a] = b

func spawn_enemy(type: String, pos: Vector2, pack := -1) -> Actor:
	var d: Dictionary = ENEMIES[type]
	var a := Actor.new()
	a.fname = d.name
	a.realm_name = d.realm
	a.realm_tier = d.tier
	a.element = String(d.get("element", BEAST_ELEMENT.get(String(d.rig), "none")))   # M1b.2b: elements for resistance
	a.position = pos
	entities.add_child(a)
	var enc_names: Dictionary = (ENCOUNTERS.get(String(life_opts.get("encounter", "")), {}) as Dictionary).get("names", {})
	var look := Looks.foe(type, String(enc_names.get(type, d.name)), actors.size())
	if life_opts.has("foe") and team_of_foe:   # DESIGN/35: with their own hair, robe and body
		look = life_opts.foe.look
	a.setup(self, look.get("rig", d.rig), d.scale, 1, {}, look.get("style", ""), look.get("outfit", ""))
	a.set_look(look)
	a.home = pos
	a.kind = d.kind
	a.radius = d.radius
	a.max_hp = d.hp; a.hp = d.hp
	a.speed = d.speed
	a.level = d.level
	a.power = d.level
	if ground_id != "" and GROUNDS.has(ground_id):
		# hunting grounds: beasts keep the ground's level (open world): HP and damage set by the ground
		var gd: Dictionary = GROUNDS[ground_id]
		var is_king: bool = d.kind == "boss"
		a.max_hp = float(d.hp) * float(gd.king_hp if is_king else gd.hp); a.hp = a.max_hp
		a.power = float(d.level) * float(gd.king_dmg if is_king else gd.dmg)
	elif enemy_scale != 1.0 and mode != "stress":
		a.max_hp *= enemy_scale; a.hp = a.max_hp
		a.power *= lerpf(1.0, enemy_scale, 0.75)
	a.enemy_techs = d.techs.duplicate()
	a.set_meta("type", type)
	a.set_meta("pack", pack)
	if d.has("tint") and look.is_empty():
		a.rig.tint = d.tint
	if d.has("form"):
		a.element = d.element
		a.loadouts = [{"basic": {"form": d.form, "affixes": [], "mastery": 5}, "techs": [], "auto": {}}]
		a.rebuild_basic()
		a.basic_spec.interval *= 1.6
	if d.get("swords", 0) > 0:
		a.set_sword_count(d.swords)
	if d.kind == "human" or d.has("form"):
		a.set_meta("inventory", _make_inventory(type, d))
	a.armor = float(d.get("armor", 0.0))
	if d.has("fly"):
		a.fly_h = float(d.fly)
		a.rig.hover = float(d.fly) / maxf(a.rig.scale.y, 0.01)
	if d.get("enrage", false):
		a.set_meta("enrage", true)
	if String(d.realm) == "" or (ground_id != "" and d.kind in ["beast", "swarm", "boss"]) or (mode == "encounter" and d.kind == "human"):
		var band: Array = ground_band
		var lay := (int(band[1]) + 1) if d.kind == "boss" else rng.randi_range(int(band[0]), int(band[1]))
		a.realm_name = Cultivation.realm_label(1, mini(lay, 15)) if lay <= 15 else Cultivation.realm_label(2, mini(lay - 16, 3))
		a.realm_tier = (1.0 + 0.75 * float(mini(lay, 15) - 1) / 14.0) if lay <= 15 else 2.0 + 0.1 * float(lay - 16)
		if d.kind == "boss":
			a.realm_name += " · Beast King"
	actors.append(a)
	var b := Brain2D.new(a, "swarm" if d.kind == "swarm" else "enemy", "aggressive" if d.kind in ["beast", "swarm"] else "balanced", rng.randi())
	b.pref_range = d.range
	b.dodge_chance = d.dodge
	brains[a] = b
	return a

## M1a.1: a cultivator carries real things, and drops exactly those (no random loot rolls).
const NPC_KIT := {
	"rogue": {"grade": "spirit", "stones": [15, 35], "items": [["pill_vitality", 1], ["tal_edge", 1]], "herbs": 0, "gear": [["weapon_mortal", 0.2], ["robe_mortal", 0.15]]},
	"caster": {"grade": "earth", "stones": [25, 45], "items": [["pill_qi", 2], ["tal_bind", 1]], "herbs": 1, "gear": [["acc_jade", 0.2], ["robe_spirit", 0.1]]},
	"rival": {"grade": "earth", "stones": [40, 70], "items": [["pill_vitality", 2], ["tal_meteor", 1]], "herbs": 0, "gear": [["weapon_spirit", 0.4]]},
	"elder": {"grade": "heaven", "stones": [180, 260], "items": [["pill_vitality", 3], ["tal_meteor", 2], ["pill_qi", 2]], "herbs": 3, "gear": [["robe_earth", 0.5], ["acc_tiger_e", 0.5]]},
}
func _make_inventory(type: String, d: Dictionary) -> Dictionary:
	var kit: Dictionary = NPC_KIT.get(type, {"grade": "mortal", "stones": [5, 15], "items": [], "herbs": 0})
	var grade: String = kit.grade
	var form: String = d.get("form", "sword")
	var art := {"form": form, "grade": grade, "affixes": Affixes.roll(grade, rng), "mastery": 5}
	art["name"] = Arts.manual_name(form, grade, d.get("element", "fire"))
	var st: Array = kit.stones
	var gear := []
	for g in kit.get("gear", []):
		if rng.randf() < float(g[1]):
			gear.append(String(g[0]))
	return {"manual": art, "stones": rng.randi_range(int(st[0]), int(st[1])), "items": (kit.items as Array).duplicate(true), "herbs": int(kit.herbs), "gear": gear}

## M1a.1 hunting ground: mixed beast packs drawn from the ground's population, its king in the lair.
## The life loop uses these; the sandbox keeps the hand-placed Baishou map with human fighters.
func _build_ground(opts: Dictionary) -> void:
	ground_id = String(opts.get("ground", "baishou"))
	var g: Dictionary = GROUNDS[ground_id]
	ground_band = g.band
	var look: Dictionary = GROUND_LOOK.get(ground_id, GROUND_LOOK.baishou)
	title = "Hunt · %s" % g.name
	zoom_target = 1.0
	# M1a.2: a smaller ground (5/7 of Baishou's old size) with 3 packs: a hunt takes about 1–2 minutes
	var S := GROUND_SCALE
	bounds = Rect2(0, 0, 4200 * S, 2800 * S)
	path_pts = PATH.map(func(v): return v * S)
	if not headless:
		_make_ground()
	_make_hero(Vector2(500, 1500) * S, opts)
	var lair := Vector2(3600, 850) * S
	var spots := [Vector2(1550, 1100) * S, Vector2(2450, 1650) * S, Vector2(2950, 1150) * S]
	var clear := spots.duplicate()
	clear.append(Vector2(500, 1500) * S)
	clear.append(lair)
	_ground_props(clear)
	_scatter_decals(26, 7, [])
	# packs: each spot rolls a beast type from the population mix (Baishou: mostly wolves, some boars and birds)
	var total := 0
	for e in g.pop:
		total += int(e[1])
	for i in spots.size():
		var roll := rng.randi_range(1, total)
		var type: String = g.pop[0][0]
		for e in g.pop:
			roll -= int(e[1])
			if roll <= 0:
				type = e[0]
				break
		var n: int = {"wolf": 3, "boar": 2, "ape": 1, "serpent": 2, "hawk": 2}.get(type, 2)
		if type == "ape":
			n = 3 if rng.randf() < 0.3 else 2
		for k in n:
			spawn_enemy(type, clamp_to_walkable(spots[i] + Vector2(rng.randf_range(-130, 130), rng.randf_range(-90, 90)), 40.0), i)
		if type == "wolf" and rng.randf() < 0.5:
			spawn_enemy("wolf_alpha", clamp_to_walkable(spots[i] + Vector2(90, -60), 40.0), i)
	if opts.get("no_boss", false) or String(g.king) == "":
		return
	boss = spawn_enemy(g.king, lair, 9)
	brains[boss].leash = 1000.0
	brains[boss].aggro_r = 600.0

## Edge woods / rocks for a ground's prop set (fight zones stay open).
func _ground_props(clear_zones: Array) -> void:
	var look: Dictionary = GROUND_LOOK.get(ground_id, GROUND_LOOK.baishou)
	var big: Array = look.edge
	var mid: Array = look.rock
	var decal: Array = look.get("decal", [])
	var W := bounds.size.x
	var H := bounds.size.y
	var x := 140.0
	while x < W:
		for yy in [rng.randf_range(70, 190), rng.randf_range(H - 160, H - 40)]:
			add_prop(big[rng.randi_range(0, big.size() - 1)], Vector2(x + rng.randf_range(-80, 80), yy))
		x += rng.randf_range(420, 600)
	var y := 420.0
	while y < H - 300.0:
		for xx in [rng.randf_range(60, 170), rng.randf_range(W - 170, W - 60)]:
			add_prop(big[rng.randi_range(0, big.size() - 1)], Vector2(xx, y + rng.randf_range(-80, 80)))
		y += rng.randf_range(440, 600)
	# M1b.2b (your note 11): props frame the edges; the middle stays open. Two corner landmarks instead of three
	# inner clusters, two mid rocks well away from the fight, one decal.
	for c in [Vector2(0.1, 0.16), Vector2(0.9, 0.86)]:
		add_prop(big[rng.randi_range(0, big.size() - 1)], Vector2(c.x * W, c.y * H) + Vector2(rng.randf_range(-60, 60), rng.randf_range(-30, 30)))
	var placed := 0
	var tries := 0
	while placed < 2 and tries < 400:
		tries += 1
		var p := Vector2(rng.randf_range(260, W - 260), rng.randf_range(260, H - 260))
		var edge := minf(minf(p.x, W - p.x) / W, minf(p.y, H - p.y) / H)
		if edge > 0.2 or clear_zones.any(func(z): return z.distance_to(p) < 520):
			continue   # only near the edges, never in a fight zone
		add_prop(mid[rng.randi_range(0, mid.size() - 1)], p)
		placed += 1
	for k in (1 if not decal.is_empty() else 0):
		var p2 := Vector2(rng.randf_range(300, W - 300), rng.randf_range(260, 420) if rng.randf() < 0.5 else rng.randf_range(H - 420, H - 260))
		add_prop(decal[rng.randi_range(0, decal.size() - 1)], p2)

func _build_map(opts: Dictionary) -> void:
	if opts.has("ground"):
		_build_ground(opts)
		return
	title = "Hunt · Baishou Forest"
	zoom_target = 1.0
	bounds = Rect2(0, 0, 4200, 2800)
	if not headless:
		_make_ground()
	_make_hero(Vector2(500, 1500), opts)
	# clean battleground (06c §11.4): trees/bamboo only along the edges and a few corner groves,
	# a handful of rocks, sparse tufts and pebbles; fight zones stay open; no creatures in props
	var clear_zones := [Vector2(500, 1500), Vector2(1600, 1080), Vector2(2450, 1650), Vector2(2900, 1180), Vector2(3600, 850)]
	var x := 140.0
	while x < 4200.0:
		for yy in [rng.randf_range(70, 190), rng.randf_range(2640, 2760)]:
			add_prop(_tree() if rng.randf() < 0.75 else "bamboo", Vector2(x + rng.randf_range(-80, 80), yy))
		x += rng.randf_range(420, 600)
	var y := 420.0
	while y < 2500.0:
		for xx in [rng.randf_range(60, 170), rng.randf_range(4030, 4140)]:
			add_prop(_tree() if rng.randf() < 0.75 else "bamboo", Vector2(xx, y + rng.randf_range(-80, 80)))
		y += rng.randf_range(440, 600)
	for c in [Vector2(800, 600), Vector2(1900, 2300), Vector2(3300, 2250)]:
		for k in 2:
			add_prop(_tree(), c + Vector2(rng.randf_range(-150, 150), rng.randf_range(-70, 70)))
	var placed := 0
	while placed < 5:
		var p := Vector2(rng.randf_range(400, 3800), rng.randf_range(400, 2400))
		if _near_path(p, 140) or clear_zones.any(func(z): return z.distance_to(p) < 420):
			continue
		add_prop(_rock(), p)
		placed += 1
	add_prop("shrine", Vector2(3600, 520))
	_scatter_decals(50, 14, [])
	for p in [Vector2(1500, 1000), Vector2(1700, 1150), Vector2(1450, 1200)]:
		spawn_enemy("wolf", p, 0)
	spawn_enemy("wolf_alpha", Vector2(1750, 950), 0)
	spawn_enemy("rogue", Vector2(2400, 1700), 1)
	spawn_enemy("wolf", Vector2(2500, 1600), 1)
	spawn_enemy("caster", Vector2(2900, 1100), 2)
	spawn_enemy("wolf", Vector2(2800, 1250), 2)
	spawn_enemy("wolf", Vector2(3000, 1250), 2)
	if opts.get("no_boss", false):
		return
	boss = spawn_enemy("wolf_king", Vector2(3600, 850), 3)
	brains[boss].leash = 1000.0
	brains[boss].aggro_r = 600.0

func _build_duel(opts: Dictionary, foe: String) -> void:
	title = "Duel · Qingxu Sect training ring" if foe == "rival" else "Life-and-Death Duel · Haigu Desert"
	zoom_target = 1.15 if foe == "rival" else 1.1
	look_id = "beast_garden" if foe == "rival" else "desert"
	ring = "sect" if foe == "rival" else "death"
	bounds = Rect2(0, 0, 2400, 1500)
	arena_center = Vector2(1200, 760)
	arena_radius = 640.0
	if not headless:
		_make_ground()
	for i in 6:
		var a := TAU * i / 6.0 + 0.5
		var kind: String = ["war_flags", "plum", "statue_qingxu"][i % 3] if foe == "rival" else ["sand_rock", "ribs", "seal_stone"][i % 3]
		add_prop(kind, arena_center + Vector2(cos(a) * 980, sin(a) * 690))
	_scatter_decals(14, 5, [[arena_center, arena_radius * 1.02]])   # nothing grows on the platform
	_make_hero(arena_center + Vector2(-420, 0), opts)
	if foe == "rival":
		var r := spawn_enemy("rival", arena_center + Vector2(420, 0), 0)
		r.loadouts = [{"basic": {"form": "finger", "affixes": ["proj1"], "mastery": 5}, "techs": ["fan", "spike", "swords"], "divine": "", "mystic": "", "move": "cloud_step", "auto": {}}]
		r.rebuild_basic()
		r.basic_spec.interval *= 1.4
		brains[r].priority = ["t0", "t1", "t2"]
		brains[r].aggro_all()
	else:
		boss = spawn_enemy("elder", arena_center + Vector2(380, 0), 0)
		brains[boss].aggro_all()

## M1a tribulation: three waves of heavenly lightning, then the heart demon (your shadow self). DESIGN/39 G: six waves for
## the Golden Core, nine for the Nascent Soul (opts.trib, from GoldenCore.STORMS).
func _build_tribulation(opts: Dictionary) -> void:
	title = String(_storm().title)
	zoom_target = 1.1
	look_id = "storm"
	ring = "storm"
	bounds = Rect2(0, 0, 2400, 1500)
	arena_center = Vector2(1200, 760)
	arena_radius = 640.0
	if not headless:
		_make_ground()
	for i in 6:
		add_prop(["struck_tree", "obelisk", "seal_stone"][i % 3], arena_center + Vector2(cos(TAU * i / 6.0 + 0.3) * 980, sin(TAU * i / 6.0 + 0.3) * 690))
	_make_hero(arena_center, opts)
	heaven = Actor.new()
	heaven.fname = "Heaven"
	heaven.visible = false
	heaven.position = arena_center + Vector2(0, -2000)
	entities.add_child(heaven)
	heaven.setup(self, "m_c1", 0.01, 1)
	heaven.power = float(opts.get("trib_power", 1.0))
	trib_phase = 0
	trib_t = 0.0
	trib_next = 1.2
	message.emit("Heavenly Tribulation descends. Endure %s waves of lightning." % GoldenCore.COUNT[int(_storm().waves)], Color(0.85, 0.85, 1.0))

func _storm() -> Dictionary:
	return life_opts.get("trib", GoldenCore.STORMS[2])

func _trib_waves() -> int:
	return int(_storm().waves) + (1 if life_opts.get("jealousy", false) else 0)   # M1b.2: the Heaven-Envied Body's Jealousy wave

func _step_tribulation(dt: float) -> void:
	if trib_phase < 0 or trib_phase >= _trib_waves():
		return
	trib_t += dt
	trib_next -= dt
	var st := _storm()
	var wave_len := float(st.len)
	var jealous := trib_phase >= int(st.waves)
	if trib_next <= 0.0 and hero.alive():
		# one telegraphed bolt aimed at the cultivator (dodge it) + scattered bolts that deny ground; denser each wave.
		# Tuned so a typical player ends the three waves at roughly a third of their health.
		var k_storm := float(trib_phase) / float(int(st.waves) - 1)   # 0 in the first wave, 1 in the last
		var n := 4 if jealous else 1 + roundi(k_storm * (int(st.most) - 1))
		var dmg: float = hero.max_hp * float(st.bolt) * float(life_opts.get("trib_dmg", 1.0)) * (1.4 if jealous else 1.0)
		for k in n:
			var off := Vector2.ZERO
			if k > 0:
				off = Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(150.0, 420.0) * Vector2(1.0, 0.65)
			strike(heaven, hero.position + off, 90.0, dmg, Color(0.8, 0.85, 1.0), 0.8, {"stun": 0.25}, 140.0, true, "", "lightning")
		trib_next = (0.7 if jealous else lerpf(st.gap[0], st.gap[1], k_storm)) * rng.randf_range(0.85, 1.15)
	if trib_t >= wave_len:
		trib_t = 0.0
		trib_phase += 1
		if trib_phase < _trib_waves():
			var envy := trib_phase >= int(st.waves)
			message.emit("Wave %d." % (trib_phase + 1) if not envy else "Heaven's jealousy: a %s wave, gold and white, aimed only at you." % {3: "fourth", 6: "seventh", 9: "tenth"}.get(trib_phase, "last"), Color(0.85, 0.85, 1.0) if not envy else Color(1.0, 0.9, 0.5))
			shake(0.3, 10.0)
		else:
			_spawn_shadow()

func _spawn_shadow() -> void:
	var a := Actor.new()
	var child: Dictionary = life_opts.get("child", {})   # DESIGN/39 G: at the Nascent Soul it is you at the age of your first step
	var look: Dictionary = child if not child.is_empty() else hero.look
	a.fname = "Heart Demon · " + hero.fname if child.is_empty() else "The child you were"
	a.realm_name = hero.realm_name
	a.realm_tier = hero.realm_tier
	a.position = arena_center + Vector2(380, 0)
	entities.add_child(a)
	a.setup(self, look.rig, 0.17 if child.is_empty() else 0.145, 1, look.get("body", {}), look.get("style", ""), look.get("outfit", ""))
	a.set_look(look)
	a.kind = "human"
	a.radius = hero.radius
	a.max_hp = hero.max_hp * float(life_opts.get("shadow_hp", 1.0)); a.hp = a.max_hp
	a.power = hero.power * float(life_opts.get("shadow_power", 0.9))
	a.speed = hero.speed
	a.element = hero.element
	a.loadouts = hero.loadouts.duplicate(true)
	a.manuals = hero.manuals.duplicate(true)
	a.rig.tint = Color(0.38, 0.32, 0.5)
	a.set_meta("type", "heart_demon")
	a.rebuild_basic()
	a.basic_spec.interval *= 1.3
	actors.append(a)
	var b := Brain2D.new(a, "enemy", "balanced", rng.randi())
	b.pref_range = 380.0
	b.dodge_chance = 0.4
	b.priority = ["t0", "t1", "t2"]
	brains[a] = b
	b.aggro_all()
	boss = a
	message.emit("Your heart demon steps out of the lightning: yourself, without mercy." if child.is_empty() else "The child you were.", Color(0.8, 0.6, 1.0))
	shake(0.4, 12.0)

## venom serpent: a lobbed glob (visible arc) that splashes and leaves a poison puddle
func _spit(a: Actor, at: Vector2, L: float, extra_delay := 0.0) -> void:
	var o := a.hit_center()
	var t := 0.7 + extra_delay
	var d := at - o
	shoot(a, o, d.normalized(), d.length() / 0.7, 14.0, 1.0, Arts.Shape.DROP, Color(0.45, 0.9, 0.3), 0.7, 1, {}, 0.0, extra_delay)
	strike(a, at, 70.0, 9.0 * L, Color(0.45, 0.9, 0.3), t, {"poison": 3.0}, 40.0, false, "", "poison")
	hazards.append({"pos": at, "r": 85.0, "t": 0.0, "life": 4.0, "dps": 5.0 * L, "team": a.team, "owner": a, "delay": t, "delay0": t, "tick": 0.0})

## M1b.2: a burning (magma) or poison pool on the ground.
func add_hazard(at: Vector2, r: float, dps: float, life: float, owner, kind := "poison") -> void:
	var team: int = owner.team if owner is Actor else 1
	hazards.append({"pos": at, "r": r, "t": 0.0, "life": life, "dps": dps, "team": team, "owner": owner, "delay": 0.0, "delay0": 0.0, "tick": 0.0, "kind": kind})

func _step_hazards(dt: float) -> void:
	var keep: Array = []
	for hz in hazards:
		if hz.delay > 0.0:
			hz.delay -= dt
			keep.append(hz)
			continue
		hz.t += dt
		hz.tick -= dt
		if hz.tick <= 0.0:
			hz.tick = 0.5
			for b in actors:
				if b.team != hz.team and b.alive() and b.position.distance_to(hz.pos) < hz.r:
					b.take_hit(hz.dps * 0.5, hz.pos, 0.0, {"burn": 3.0} if hz.get("kind", "") == "magma" else {"poison": 2.0}, hz.owner if is_instance_valid(hz.owner) else null)
		if hz.t < hz.life:
			keep.append(hz)
	hazards = keep
	# charging beasts that hit a tree or rock stun themselves
	for b in actors:
		if b.has_meta("charge_t") and b.alive():
			var ct: float = float(b.get_meta("charge_t")) - dt
			if ct <= 0.0:
				b.remove_meta("charge_t")
			else:
				b.set_meta("charge_t", ct)
				if b.has_meta("charge_dir") and prop_at(b.position + (b.get_meta("charge_dir") as Vector2) * (b.radius + 30.0), 10.0) >= 0:
					b.remove_meta("charge_t")
					b.vel = Vector2.ZERO
					b.stun_t = 1.6
					add_text(b.hit_center() + Vector2(0, -90), "Stunned!", Color(1, 0.9, 0.5), 24)
					shake(0.2, 8.0)

func _build_stress(opts: Dictionary) -> void:
	title = "Bullet stress test"
	zoom_target = 0.9
	bounds = Rect2(0, 0, 2400, 1500)
	arena_center = Vector2(1200, 750)
	arena_radius = 700.0
	if not headless:
		_make_ground()
	_make_hero(arena_center + Vector2(0, 450), opts)
	hero.max_hp = 1e9; hero.hp = 1e9
	boss = spawn_enemy("elder", arena_center, 0)
	boss.max_hp = 1e9; boss.hp = 1e9
	brains[boss].stress = true
	brains[boss].aggro_all()

## Sparse tufts (drawn in code) and pebble decals; `keep_clear` = [[center, radius], ...]
func _scatter_decals(n_tufts: int, n_pebbles: int, keep_clear: Array) -> void:
	var pts: Array = []
	var tries := 0
	while pts.size() < n_tufts and tries < n_tufts * 20:
		tries += 1
		var p := Vector2(rng.randf_range(bounds.position.x + 60, bounds.end.x - 60), rng.randf_range(bounds.position.y + 80, bounds.end.y - 40))
		if keep_clear.any(func(z): return z[0].distance_to(p) < z[1]):
			continue
		pts.append(p)
		if rng.randf() < 0.35:   # small clusters look more natural than an even sprinkle
			pts.append(p + Vector2(rng.randf_range(-50, 50), rng.randf_range(-25, 25)))
	if not headless:
		var layer := TuftLayer.new()
		layer.z_index = -19
		add_child(layer)
		var gl: Dictionary = GROUND_LOOK.get(look_id if look_id != "" else ground_id, GROUND_LOOK.baishou)
		if float(gl.k) > 0.5:   # dry, red or stone-grey tufts where the ground is no meadow
			layer.tint = Color(gl.base.r / 0.42, gl.base.g / 0.62, gl.base.b / 0.30).lerp(Color.WHITE, 0.25)
			layer.tint.a = 1.0
		layer.build(pts, rng)
	var pebs: Array = _prop_meta().keys().filter(func(k): return k.begins_with("peb_"))
	if pebs.is_empty():
		return
	var placed := 0
	tries = 0
	while placed < n_pebbles and tries < n_pebbles * 20:
		tries += 1
		var p2 := Vector2(rng.randf_range(bounds.position.x + 80, bounds.end.x - 80), rng.randf_range(bounds.position.y + 100, bounds.end.y - 60))
		if keep_clear.any(func(z): return z[0].distance_to(p2) < z[1]):
			continue
		add_prop(pebs[rng.randi_range(0, pebs.size() - 1)], p2)
		placed += 1

func _tree() -> String:
	return ["pine", "broad", "fir", "pine"][rng.randi_range(0, 3)]

func _rock() -> String:
	return ["rocks", "crag", "rocks_dark"][rng.randi_range(0, 2)]

func _near_path(p: Vector2, d: float) -> bool:
	for i in path_pts.size() - 1:
		if Geometry2D.get_closest_point_to_segment(p, path_pts[i], path_pts[i + 1]).distance_to(p) < d:
			return true
	return false

const GROUND_SCALE := 5.0 / 7.0
var path_pts: Array = PATH
const PATH := [Vector2(300, 1550), Vector2(900, 1450), Vector2(1500, 1350), Vector2(2100, 1500), Vector2(2700, 1450), Vector2(3200, 1100), Vector2(3550, 850)]

## Per-ground look: painted detail texture, wash palette and prop set (M1a.1 hunting grounds).
## V3 (DESIGN/43): every arena in the look of the story scenes. base/tone colour the ground, prop colours trees and rocks, light = ArenaLight.
const GROUND_LOOK := {
	"baishou": {"floor": "meadow", "tone": Color(1, 1, 1), "base": Color(0.30, 0.50, 0.25), "k": 0.25, "edge": ["broad", "pine", "broad", "karst", "bamboo_grove"], "rock": ["mossy_rocks", "herb", "scholar_rock", "bronze_ding"]},
	"hills": {"floor": "autumn", "fine": 0.72, "tone": Color(1.12, 1.0, 0.86), "base": Color(0.62, 0.50, 0.24), "k": 0.72, "dirt": [Color(0.52, 0.38, 0.25), Color(0.62, 0.47, 0.31)],
		"edge": ["maple", "gold", "larch", "gold", "karst"], "rock": ["rocks", "sword_mound", "bronze_ding", "stele"], "warm": Color(1.0, 0.74, 0.36, 0.30), "leaf": [Color("e0862c"), Color("d2452a"), Color("f0bc4c")]},
	"ravine": {"floor": "ravine", "tex": "ravine_gravel", "patch": 0.45, "tone": Color(0.80, 0.80, 0.84), "base": Color(0.40, 0.39, 0.38), "k": 0.9, "dirt": [Color(0.40, 0.37, 0.36), Color(0.49, 0.46, 0.44)],
		"edge": ["karst", "fir", "karst", "bare", "pine"], "rock": ["rocks", "scholar_rock", "seal_stone", "sword_mound"], "ray": Color(0.9, 0.95, 1.0, 0.5), "warm": Color(0.85, 0.92, 1.0, 0.14), "leaf": [Color("c9c4b8"), Color("a59f94")]},
	"marsh": {"floor": "marsh", "tone": Color(0.80, 0.82, 0.86), "base": Color(0.27, 0.33, 0.27), "k": 0.84, "dirt": [Color(0.24, 0.21, 0.20), Color(0.32, 0.27, 0.25)], "prop": Color(0.78, 0.82, 0.86),
		"edge": ["bare", "reeds_dark", "bare", "reeds"], "rock": ["obelisk", "reeds_dark", "bones", "spider_lily"], "ray": Color(0.7, 0.9, 0.7, 0.26), "warm": Color(0.5, 0.8, 0.5, 0.12), "dark": Color(0.03, 0.06, 0.07, 0.85), "leaf": [Color("8fae7c"), Color("6c8a78")]},
	"beast_garden": {"floor": "garden", "tone": Color(1.04, 1.04, 1.0), "base": Color(0.36, 0.55, 0.42), "k": 0.4, "edge": ["plum", "pine", "peach", "jade_tree", "bamboo_grove"], "rock": ["scholar_rock", "jade_crystal", "statue_xuanji"], "leaf": [Color("f4b8cc"), Color("f8d4de"), Color("b7d75a")]},
	"blood_pens": {"floor": "blood", "tone": Color(0.86, 0.78, 0.80), "base": Color(0.29, 0.20, 0.19), "k": 0.95, "dirt": [Color(0.33, 0.10, 0.10), Color(0.44, 0.14, 0.13)], "prop": Color(0.9, 0.72, 0.72),
		"edge": ["bare_red", "red_karst", "bare_red"], "rock": ["statue_xuesha", "blood_crystal", "spider_lily", "seal_stone"], "ray": Color(1.0, 0.4, 0.3, 0.3), "warm": Color(1.0, 0.34, 0.2, 0.14), "dark": Color(0.08, 0.0, 0.03, 0.85), "leaf": [Color("d8553a"), Color("7e2a24")]},
	"cliffs": {"floor": "cliffs", "tex": "ravine_gravel", "patch": 0.4, "tone": Color(0.84, 0.95, 1.12), "base": Color(0.36, 0.40, 0.45), "k": 0.9, "dirt": [Color(0.36, 0.36, 0.40), Color(0.45, 0.45, 0.49)],
		"edge": ["karst", "fir", "ice_spire", "karst"], "rock": ["rocks", "ice_spire", "crystal"], "ray": Color(0.8, 0.88, 1.0, 0.4), "warm": Color(0.6, 0.75, 1.0, 0.16), "leaf": [Color("cfe0f2"), Color("9fb8d0")]},
	"storm": {"floor": "storm", "tex": "ravine_gravel", "patch": 0.5, "tone": Color(0.52, 0.54, 0.74), "base": Color(0.32, 0.33, 0.42), "k": 0.94, "dirt": [Color(0.20, 0.20, 0.27), Color(0.28, 0.28, 0.35)], "prop": Color(0.6, 0.64, 0.82),
		"edge": ["karst", "struck_tree", "bare"], "rock": ["struck_tree", "obelisk"], "ray": Color(0, 0, 0, 0), "warm": Color(0.45, 0.4, 0.9, 0.18), "dark": Color(0.02, 0.02, 0.09, 0.92), "storm": true},
	"desert": {"floor": "desert", "tone": Color(1.0, 0.97, 0.92), "base": Color(0.70, 0.56, 0.36), "k": 0.8, "dirt": [Color(0.58, 0.44, 0.30), Color(0.70, 0.55, 0.38)],
		"edge": ["sand_rock", "ribs", "sand_rock"], "rock": ["ribs", "bones", "sword_mound"], "warm": Color(1.0, 0.78, 0.45, 0.24), "leaf": [Color("e2c796"), Color("c9a870")]},
}
var ground_id := ""
var ring := ""   # carved duelling platform under an arena: sect, death or storm
var look_id := ""   # M1b encounters: the region's look without a hunting ground's stats

## M1b event fights. Each lists its enemies (or "home": two beasts from your home ground) and, for beasts,
## the hunting ground whose level they keep. Human foes scale to you (Life.fight_opts), never below the region.
## M1b.3: "spar" marks a friendly fight (an examination, a test, a challenge between disciples). Nobody dies, nothing
## is taken from the loser, and there are no spoils (Life.is_spar).
const BEAST_ELEMENT := {"wolf": "wood", "wolf_king": "wood", "boar": "earth", "ape": "earth", "serpent": "poison", "hawk": "lightning"}
const ENCOUNTERS := {
	"rogue_toll": {"name": "Ambush · a rogue cultivator", "enemies": [["rogue", 1]]},
	"bandits": {"name": "Ambush · bandit cultivators at the pass", "enemies": [["rogue", 2], ["caster", 1]]},
	"auction_blades": {"name": "Ambush · the bidder's hired blades", "enemies": [["rogue", 1], ["caster", 1]], "names": {"rogue": "Hired Blade", "caster": "Hired Adept"}},
	"city_guards": {"name": "Qinghe City · the gate guard", "enemies": [["rogue", 3]], "names": {"rogue": "City Guard"}},
	"city_robbers": {"name": "The river road · robbers", "enemies": [["rogue", 2]], "names": {"rogue": "River Robber"}},
	"city_smuggler": {"name": "The city wall · a smuggler", "enemies": [["rogue", 1]], "names": {"rogue": "Smuggler"}},
	"thief": {"name": "A thief in the night", "enemies": [["rogue", 1]]},
	"village_boars": {"name": "Willow Ferry · boars in the fields", "ground": "hills", "enemies": [["boar", 2]]},
	"camp_wolves": {"name": "Hunters' Camp · wolves on the game trail", "ground": "baishou", "enemies": [["wolf", 3]]},
	"herb_guardian": {"name": "Baishou · the herb's guardian", "ground": "baishou", "enemies": [["wolf_alpha", 1], ["wolf", 2]]},
	"tide": {"name": "Beast Tide · the defence of Willow Ferry", "ground": "baishou", "enemies": [["wolf", 4], ["boar", 2], ["hawk", 1], ["wolf_alpha", 1]]},
	"curious_beast": {"name": "A beast at your seclusion", "enemies": "home"},
	"puppets": {"name": "Puppet Village · the master's puppets", "enemies": [["rogue", 2]]},
	"elder_test": {"spar": true, "name": "Xuanji Sect · the elder's test", "enemies": [["caster", 1]]},
	# M1b.3 D: outer → inner, the same gate at every sect
	"inner_gate": {"spar": true, "min": 9, "name": "The inner gate · an inner disciple", "enemies": [["rogue", 1]], "names": {"rogue": "Inner Disciple"}},
	"hunters": {"name": "Bounty hunters on the road", "enemies": [["hunter", 3]]},
	"bone_digger": {"name": "The bone digger", "enemies": [["digger", 1]]},
	# M1b.2c 2.2: secret-realm guardians (existing foes under their realm names; "names" relabels them)
	"realm_shrine_boars": {"name": "Ancient Shrine · boars in the courtyard", "ground": "hills", "enemies": [["boar", 2]]},
	"realm_shrine_keeper": {"name": "Ancient Shrine · the self-styled keeper", "enemies": [["rogue", 1], ["caster", 1]],
		"names": {"rogue": "Self-Styled Shrine Keeper", "caster": "Keeper's Sworn Brother"}},
	"realm_abode_apes": {"name": "Fallen Immortal's Cave Abode · apes in the rubble", "ground": "ravine", "enemies": [["ape", 2]]},
	"realm_abode_puppet": {"name": "Fallen Immortal's Cave Abode · the guardian puppet", "enemies": [["digger", 1]],
		"names": {"digger": "Bronze Guardian Puppet"}},
	"realm_altar_cultists": {"name": "Blood Altar · Xuesha cultivators", "enemies": [["rogue", 2], ["caster", 1]],
		"names": {"rogue": "Blood Altar Cultist", "caster": "Blood Altar Adept"}},
	# M1b.3 E: friendly fights with the people of the sects (People.LIST; the look comes from Looks.FOE_NAMES)
	"spar_old_liu": {"spar": true, "name": "Sparring · Old Liu's Broom", "enemies": [["caster", 1]], "names": {"caster": "Old Liu's Broom"}},
	"spar_su_wan": {"spar": true, "name": "Sparring · Su Wan", "enemies": [["rogue", 1]], "names": {"rogue": "Su Wan"}},
	"spar_zhou_hao": {"spar": true, "name": "Sparring · Zhou Hao", "enemies": [["rogue", 1]], "names": {"rogue": "Zhou Hao"}},
	"spar_fang_ji": {"spar": true, "name": "Sparring · Elder Fang Ji", "enemies": [["caster", 1]], "names": {"caster": "Elder Fang Ji"}},
	"spar_shen_lan": {"spar": true, "name": "Sparring · Elder Shen Lan", "enemies": [["caster", 1]], "names": {"caster": "Elder Shen Lan"}},
	"spar_bai_ruxue": {"spar": true, "name": "Sparring · Bai Ruxue", "enemies": [["rival", 1]], "names": {"rival": "Bai Ruxue"}},
	"spar_xiao_chengfeng": {"spar": true, "name": "Sparring · Xiao Chengfeng", "enemies": [["rival", 1]], "names": {"rival": "Xiao Chengfeng"}},
	"spar_chi_yao": {"spar": true, "name": "Sparring · Chi Yao's Puppet", "enemies": [["digger", 1]], "names": {"digger": "Chi Yao's Puppet"}},
	"spar_xue_lang": {"spar": true, "name": "Sparring · Xue Lang", "enemies": [["hunter", 1]], "names": {"hunter": "Xue Lang"}},
	# M1b.3 E: fights inside their scenes
	"scene_steps": {"spar": true, "name": "The wager on the steps", "enemies": [["rogue", 1]], "names": {"rogue": "Zhou Hao"}},
	"scene_pass": {"name": "Ambush at the pass", "enemies": [["hunter", 2]], "names": {"hunter": "Masked Buyer"}},
	"scene_lecture": {"spar": true, "name": "The lecture duel", "enemies": [["rival", 1]], "names": {"rival": "Xiao Chengfeng"}},
	"scene_ice": {"spar": true, "name": "Ice on the training ground", "enemies": [["rival", 1]], "names": {"rival": "Bai Ruxue"}},
	"scene_bridge": {"name": "Two knives, one bridge", "enemies": [["hunter", 2]], "names": {"hunter": "Hired Knife"}},
	"scene_cellar": {"name": "The bleeding cellar", "enemies": [["digger", 1]], "names": {"digger": "Unfinished Puppet"}},
	# M1b.2c 2.8: sect-life and city events
	"senior_bully": {"spar": true, "at": [1, 6], "name": "A senior brother's pride", "enemies": [["rogue", 1]], "names": {"rogue": "Senior Brother Zhao"}},
	"hall_bully": {"spar": true, "min": 5, "name": "The collector at the hall door", "enemies": [["rogue", 1]], "names": {"rogue": "Protection Collector"}},
	"garden_beast": {"name": "The Beast Garden's runaway", "enemies": [["ape", 1]], "names": {"ape": "Escaped Garden Ape"}},
	"grave_shade": {"name": "The shade at the grave", "enemies": [["caster", 1]], "names": {"caster": "Restless Shade of Old Gu"}},
	# M1b.2c 2.6: sect entrance examinations
	"exam_spar": {"spar": true, "min": 5, "name": "Entrance examination · sparring", "enemies": [["rogue", 1]], "names": {"rogue": "Qingxu Outer Disciple"}},
	"exam_blood_pit": {"spar": true, "name": "Entrance examination · the Blood Pit", "ground": "baishou", "enemies": [["wolf", 3], ["boar", 1]]},
	# M1b.2c 2.5: the Xuesha raids
	"raid_raiders": {"name": "Xuesha raiders", "enemies": [["rogue", 2], ["caster", 1]], "names": {"rogue": "Xuesha Raider", "caster": "Blood-Robed Adept"}},
	"raid_road": {"name": "Ambush · Xuesha slavers on the road", "enemies": [["rogue", 2], ["hunter", 1]], "names": {"rogue": "Xuesha Raider", "hunter": "Slaver with a Net"}},
	"raid_defenders": {"name": "Raid · the village's defenders", "enemies": [["rival", 1], ["rogue", 2]], "names": {"rival": "Qingxu Patrol Disciple", "rogue": "Village Militia"}},
	"raid_cages": {"name": "The cage-keepers of Puppet Village", "enemies": [["rogue", 2], ["digger", 1]], "names": {"rogue": "Cage-Keeper", "digger": "Flesh Broker"}},
	# M1b.2c 2.4: Bounty Hall targets
	"bounty_red_silk": {"name": "Bounty · the Red-Silk Thief", "enemies": [["rival", 1]], "names": {"rival": "Red-Silk Thief"}},
	"bounty_hu": {"name": "Bounty · Bone-Digger Hu", "enemies": [["digger", 1], ["rogue", 1]],
		"names": {"digger": "Bone-Digger Hu", "rogue": "Hu's Apprentice"}},
	# M1b.2c 2.3: Mission Hall fights
	"escort_raiders": {"name": "Escort · raiders on the last stretch", "enemies": [["rogue", 2], ["caster", 1]],
		"names": {"rogue": "Caravan Raider", "caster": "Raider Adept"}},
	"outer_exam": {"spar": true, "min": 5, "name": "Outer-disciple examination", "enemies": [["rogue", 1]],
		"names": {"rogue": "Examining Senior Brother"}},
	# DESIGN/35: somebody of the world (Life.fight_opts puts the person into opts.foe)
	"soul_spar": {"spar": true, "name": "A friendly fight", "enemies": [["rogue", 1]]},
	"soul_duel": {"name": "A duel", "enemies": [["rogue", 1]]},
	# DESIGN/32: the opening
	"prologue_army": {"name": "The ninth terrace · three hundred masters", "enemies": [["rogue", 5], ["caster", 4], ["hunter", 4], ["elder", 1]],
		"names": {"rogue": "Sect Master", "caster": "Grand Elder", "hunter": "Ancestor", "elder": "Flame-Beard Patriarch"},
		"realm": "Nascent Soul, Late Stage"},
	"prologue_disciples": {"name": "The ninth terrace · your disciples", "enemies": [["rival", 1], ["caster", 1], ["digger", 1]],
		"names": {"rival": "Gu Yunshan", "caster": "Luo Xuanyin", "digger": "Han Lie"}, "realm": "Beyond Nascent Soul"},
	"story_ning_yu": {"name": "The ninth terrace · Ning Yu", "enemies": [["elder", 1]], "names": {"elder": "Ning Yu"}},
	"realm_altar_keeper": {"name": "Blood Altar · the altar keeper", "enemies": [["digger", 1], ["caster", 1]],
		"names": {"digger": "Altar Keeper", "caster": "Blood Altar Adept"}},
}
const REGION_LOOK := {"qinghe": "hills", "baishou": "baishou", "yunmu": "ravine", "xuezhao": "marsh", "wanbao": "hills"}

var team_of_foe := false

func _build_encounter(opts: Dictionary) -> void:
	var enc: Dictionary = ENCOUNTERS.get(String(opts.get("encounter", "")), ENCOUNTERS.rogue_toll)
	ground_id = String(opts.get("ground", ""))
	look_id = ground_id if ground_id != "" else String(REGION_LOOK.get(String(opts.get("region", "qinghe")), "baishou"))
	ground_band = opts.get("band", [1, 5])
	var look: Dictionary = GROUND_LOOK.get(look_id, GROUND_LOOK.baishou)
	title = enc.name
	zoom_target = 1.1
	bounds = Rect2(0, 0, 2600, 1700)
	arena_center = Vector2(1300, 870)
	arena_radius = 760.0
	if enc.get("spar", false):
		ring = "death" if ground_id != "" else "sect"   # a pit with beasts, or a match between people
	if not headless:
		_make_ground()
	var save_gid := ground_id
	ground_id = look_id   # props of the region
	_ground_props([arena_center, arena_center + Vector2(-500, 0), arena_center + Vector2(450, 0)])
	ground_id = save_gid
	_scatter_decals(14, 5, [[arena_center, arena_radius * (0.6 if ring == "" else 1.02)]])
	_make_hero(arena_center + Vector2(-500, 0), opts)
	var list: Array = opts.get("enemies", [])
	var i := 0
	var lead := _leader(list)
	team_of_foe = opts.has("foe")
	for e in list:
		for k in int(e[1]):
			var p := arena_center + Vector2(380 + 90 * (i % 3), -200 + 160 * (i % 4))
			var a := spawn_enemy(String(e[0]), clamp_to_walkable(p, 40.0), 0)
			brains[a].aggro_all()
			# M1b.2: demonic cultivators and puppets are impure (Light deals +30%)
			a.impure = String(opts.get("region", "")) == "xuezhao" or String(opts.get("encounter", "")) == "puppets" or String(e[0]).contains("puppet")
			if opts.has("foe_rl"):
				_relabel(a, opts, i == lead)
			elif a.kind == "human":
				_relabel_by_player(a, String(e[0]), opts)
			if a.kind == "human":
				_npc_talents(a)
			if (enc.get("names", {}) as Dictionary).has(String(e[0])):
				a.fname = String(enc.names[String(e[0])])
			if enc.has("realm"):
				a.realm_name = String(enc.realm)
			if opts.has("foe"):
				a.fname = String(opts.foe.name)
				a.realm_name = String(opts.foe.realm)
				a.realm_tier = float(opts.foe.tier)
				a.set_meta("rl", opts.foe.rl)
				title = "%s · %s" % [enc.name, opts.foe.name]
			var carry: Dictionary = opts.get("npc_carry", {})   # M1b.2c 2.4: Bone-Digger Hu carries a stolen talent
			if not carry.is_empty() and String(carry.type) == String(e[0]) and a.has_meta("npc"):
				var npc: Dictionary = a.get_meta("npc")
				var tal: Dictionary = (carry.talent as Dictionary).duplicate()
				tal["hidden"] = false
				npc[String(carry.kind)] = tal
			i += 1

func _make_ground() -> void:
	var rect := ColorRect.new()
	rect.size = bounds.size
	rect.position = bounds.position
	rect.z_index = -50
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/ground_kit.gdshader")
	var look: Dictionary = GROUND_LOOK.get(ground_id, GROUND_LOOK.baishou)
	if look_id != "":
		look = GROUND_LOOK.get(look_id, GROUND_LOOK.baishou)
	var floor_path := "res://art/ground/floor_%s.jpg" % look.get("floor", "")
	var own := ResourceLoader.exists(floor_path)   # painted for this region: it keeps its own colours
	mat.set_shader_parameter("grass_tex", load(floor_path if own else "res://art/ground/%s.jpg" % look.get("tex", "dh_grass")))
	if own:
		mat.set_shader_parameter("tile", Vector2(860, 710) * float(look.get("fine", 1.0)))
		mat.set_shader_parameter("flat_k", 0.06)
	mat.set_shader_parameter("track_tex", preload("res://art/ground/ravine_gravel.jpg"))
	mat.set_shader_parameter("patch_k", 0.55 if own else look.get("patch", 1.0))
	mat.set_shader_parameter("tone", look.tone)
	mat.set_shader_parameter("base", look.base)
	mat.set_shader_parameter("base_k", 0.12 if own else look.k)
	if look.has("dirt"):
		mat.set_shader_parameter("dirt_a", look.dirt[0])
		mat.set_shader_parameter("dirt_b", look.dirt[1])
	_prop_tone = look.get("prop", Color.WHITE)
	var light := ArenaLight.new()
	for k in [["ray", "ray"], ["warm", "warm"], ["dark", "edge"], ["leaf", "leaf"], ["storm", "storm"]]:
		if look.has(k[0]):
			light.set(k[1], look[k[0]])
	add_child(light)
	mat.set_shader_parameter("map_size", bounds.size)
	for k in [["noise_big", 0.004], ["noise_small", 0.03]]:
		var nt := NoiseTexture2D.new()
		nt.seamless = true
		nt.width = 256; nt.height = 256
		var n := FastNoiseLite.new()
		n.seed = rng.randi()
		n.frequency = k[1] * 8.0
		nt.noise = n
		mat.set_shader_parameter(k[0], nt)
	var w := int(bounds.size.x / 8)
	var h := int(bounds.size.y / 8)
	var im := Image.create(w, h, false, Image.FORMAT_L8)
	if mode != "map":
		for yy in h:
			for xx in w:
				var dd := (Vector2(xx, yy) * 8 - arena_center)
				var d := Vector2(dd.x, dd.y * 1.45).length() / arena_radius
				im.set_pixel(xx, yy, Color(clampf(1.15 - d, 0, 1), 0, 0))
	else:
		for i in path_pts.size() - 1:
			var a: Vector2 = path_pts[i] / 8.0
			var b: Vector2 = path_pts[i + 1] / 8.0
			var steps := int(a.distance_to(b))
			for s in steps:
				var c := a.lerp(b, float(s) / steps)
				for oy in range(-14, 15):
					for ox in range(-14, 15):
						var q := Vector2i(int(c.x) + ox, int(c.y) + oy)
						if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h:
							var v := clampf(1.0 - Vector2(ox, oy).length() / 14.0, 0, 1)
							if v > im.get_pixel(q.x, q.y).r:
								im.set_pixel(q.x, q.y, Color(v, 0, 0))
	mat.set_shader_parameter("path_mask", ImageTexture.create_from_image(im))
	rect.material = mat
	add_child(rect)
	if ring != "" and arena_radius > 0.0 and ResourceLoader.exists("res://art/ground/ring_%s.png" % ring):
		var rs := Sprite2D.new()   # the carved platform; feet stop at its rim
		rs.texture = load("res://art/ground/ring_%s.png" % ring)
		rs.position = arena_center + Vector2(0, 8)
		rs.scale = Vector2(1.0, 1.0 / 1.45) * (arena_radius * 2.08 / rs.texture.get_width())
		rs.z_index = -45
		add_child(rs)

var _ink_mat: ShaderMaterial
var _prop_tone := Color.WHITE
func add_prop(full_name: String, pos: Vector2) -> void:
	var sp := _split_prop(full_name)
	var pset: String = sp[0]
	var name: String = sp[1]
	var meta: Dictionary = _prop_meta(pset).get(name, {})
	if meta.is_empty():
		return
	props.append({"pos": pos, "r": meta.get("radius", 30.0), "solid": meta.get("solid", true), "name": name})
	if meta.get("solid", true) and float(meta.get("radius", 0.0)) > 0.0:
		var idx := props.size() - 1
		var rr: float = props[idx].r
		for cx in range(int(floor((pos.x - rr) / PROP_CELL)), int(floor((pos.x + rr) / PROP_CELL)) + 1):
			for cy in range(int(floor((pos.y - rr) / PROP_CELL)), int(floor((pos.y + rr) / PROP_CELL)) + 1):
				var key := Vector2i(cx, cy)
				if not _prop_grid.has(key):
					_prop_grid[key] = []
				_prop_grid[key].append(idx)
	if headless:
		return
	if _ink_mat == null:
		_ink_mat = ShaderMaterial.new()
		_ink_mat.shader = load("res://shaders/prop_kit.gdshader")
		_ink_mat.set_shader_parameter("tone", _prop_tone)
	if pset == "kit" and meta.get("solid", true):   # its shadow on the ground
		var sh := Sprite2D.new()
		sh.texture = load("res://art/scene/fx_shadow.png")
		sh.position = pos + Vector2(18, -6)
		sh.scale = Vector2(float(meta.size[0]) / 460.0, 0.75)
		sh.z_index = -18
		add_child(sh)
	var s := Sprite2D.new()
	s.texture = load("res://art/props/%s/%s.png" % [pset, name])
	s.centered = false
	var fine: float = s.texture.get_width() / float(meta.size[0])   # painted finer than it stands in the world
	s.offset = -Vector2(meta.size[0] / 2.0, meta.size[1]) * fine
	s.position = pos
	s.material = _ink_mat
	if meta.get("vary", false) or name.begins_with("tree") or name.begins_with("rock") or name == "bamboo":
		s.scale = Vector2.ONE * rng.randf_range(0.85, 1.1)
		s.flip_h = rng.randf() < 0.5
	s.scale /= fine
	if meta.get("decal", false):
		s.offset = -Vector2(meta.size[0] / 2.0, meta.size[1] / 2.0) * fine
		s.z_index = -20
		add_child(s)
	else:
		props_layer.add_child(s)

## Solid prop hit test on the ground plane (used by movement and projectiles).
func prop_at(ground_pos: Vector2, extra := 0.0) -> int:
	var key := Vector2i(int(floor(ground_pos.x / PROP_CELL)), int(floor(ground_pos.y / PROP_CELL)))
	for idx in _prop_grid.get(key, []):
		var pr: Dictionary = props[idx]
		var rr: float = pr.r + extra
		if ground_pos.distance_squared_to(pr.pos) < rr * rr:
			return idx
	return -1

## Steering helper: if a solid prop blocks the straight line to `to`, return a sideways nudge.
func avoid_props(from: Vector2, dir: Vector2, r: float) -> Vector2:
	for k in [60.0, 120.0, 180.0]:
		var idx := prop_at(from + dir * k, r)
		if idx >= 0:
			var off: Vector2 = from - props[idx].pos
			var side := dir.orthogonal()
			return side if side.dot(off) >= 0.0 else -side
	return Vector2.ZERO

func on_prop_block(i: int, idx: int) -> void:
	if not headless:
		fx.append({"type": "spark", "pos": bullets.pos[i], "t": 0.0, "life": 0.2, "col": Color(0.95, 0.9, 0.8)})

var _pm := {}
## Props are named "name" (this map's set) or "set/name" (borrowed from another set, e.g. baishou pebbles).
func _prop_meta(set_name := "") -> Dictionary:
	var sn := _prop_set if set_name == "" else set_name
	if not _pm.has(sn):
		var path := "res://art/props/%s/props.json" % sn
		_pm[sn] = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	return _pm[sn]

func _split_prop(name: String) -> Array:
	var i := name.find("/")
	return [_prop_set, name] if i < 0 else [name.substr(0, i), name.substr(i + 1)]

# ------------------------------------------------------------------ loop
# --- M0g impact feedback (real-time only: never inside step(), so auto-resolve stays deterministic) ---
var hitstop_t := 0.0
var _hitstop_cd := 0.0
var shake_t := 0.0
var _shake_dur := 0.0
var _shake_amp := 0.0
var _fx_rng := RandomNumberGenerator.new()   # visual randomness only; never the gameplay rng

func _physics_process(delta: float) -> void:
	if running and not headless:
		_read_input(delta)
		_hitstop_cd = maxf(0.0, _hitstop_cd - delta)
		if hitstop_t > 0.0:
			hitstop_t -= delta   # the whole fight holds for a beat: the "crunch" of a landed blow
		else:
			step(delta)
		_shake_camera(delta)

## A hit landed. Freeze briefly when it involves the controlled character or is heavy; shake on heavy hits.
func hit_feedback(victim, src, dealt: float) -> void:
	if headless or dealt <= 0.0:
		return
	Sound.hit(victim, src, dealt)
	var src_actor: Actor = src if src is Actor else null
	var heavy := dealt >= 35.0 or (src_actor != null and src_actor.kind == "boss" and dealt >= 20.0)
	var involves: bool = victim == player or src_actor == player
	if victim is Actor and victim.kind == "swarm" and not heavy:
		return
	if (involves or heavy) and _hitstop_cd <= 0.0:
		hitstop_t = maxf(hitstop_t, clampf(0.03 + dealt * 0.0012, 0.03, 0.08))
		_hitstop_cd = 0.12
	if heavy:
		shake(0.22, clampf(dealt * 0.25, 6.0, 16.0))

func shake(dur: float, amp: float) -> void:
	GameSettings.load_once()
	if headless or not GameSettings.screen_shake:
		return
	shake_t = maxf(shake_t, dur)
	_shake_dur = maxf(_shake_dur if shake_t > 0.0 else 0.0, dur)
	_shake_amp = maxf(_shake_amp if shake_t > 0.0 else 0.0, amp)

func _shake_camera(delta: float) -> void:
	if camera == null:
		return
	if shake_t > 0.0:
		shake_t -= delta
		var k := clampf(shake_t / maxf(_shake_dur, 0.001), 0.0, 1.0)
		camera.offset = Vector2(_fx_rng.randf_range(-1, 1), _fx_rng.randf_range(-1, 1)) * _shake_amp * k
	else:
		camera.offset = Vector2.ZERO
		_shake_amp = 0.0

func step(dt: float) -> void:
	if not running:
		return
	elapsed += dt
	_frame += 1
	_hostile_cache.clear()
	flee_cd = maxf(0.0, flee_cd - dt)
	if not player_auto and player:
		_autocast()
	for a in brains.keys():
		if not is_instance_valid(a):
			continue
		if a == player and not player_auto:
			continue
		brains[a].think(dt)
	# M1b.2c: a queued quick item (keys 1-5 / request_item) is applied after the brain thinks, auto-battle
	# or manual, so the controlled actor's _intents uses it this frame; auto stays on.
	var applied_item := -1
	if _queued_item >= 0 and player:
		applied_item = _queued_item
		player.want_item = applied_item
	_queued_item = -1
	for a in actors:
		a.step(dt)
	if applied_item >= 0 and is_instance_valid(player) and player.want_item == applied_item:
		player.want_item = -1
	_check_situational()
	_step_domains(dt)
	_step_emitters(dt)
	bullets.step(dt)
	_step_loot(dt)
	_step_tribulation(dt)
	_step_hazards(dt)
	_step_fx(dt)
	if camera:
		var engaged := boss != null and boss.alive() and boss.aggro and mode == "map"
		var zt := 0.95 if engaged else zoom_target
		camera.zoom = camera.zoom.lerp(Vector2.ONE * zt, clampf(dt * 2.0, 0, 1))
		var lead := (get_global_mouse_position() - player.position).limit_length(300.0) * 0.25 if not player_auto else Vector2.ZERO
		var focus := player.position
		if boss and boss.alive() and boss.aggro and player.position.distance_to(boss.position) < 1400.0:
			focus = player.position.lerp(boss.position, 0.35)
		camera.position = focus + lead + Vector2(0, -60)
	_check_end()

## M1a: what the cultivator brings home from this fight.
func life_result() -> Dictionary:
	var items := {}
	if hero:
		for it in hero.items:
			items[it.id] = int(it.count)
	var allies := {}
	for a in party:
		if a.has_meta("soul"):
			allies[a.get_meta("soul")] = a.alive()
	var kept := {}
	if hero and life_opts.has("sets"):
		var prl: Array = life_opts.get("player_rl", [1, 1])
		var strong := false
		for a in actors:
			var rl: Array = a.get_meta("rl", [0, 0])
			strong = strong or (a.team != 0 and int(rl[0]) * 100 + int(rl[1]) > int(prl[0]) * 100 + int(prl[1]))
		kept = {"casts": hero.art_casts.duplicate(), "strong": strong, "sets": Arts.clean_sets(hero.loadouts), "set_now": hero.loadout_idx, "art_now": hero.manuals.find(hero.loadout().basic)}
	return kept.merged({"fight": life_opts.get("fight", ""), "result": result, "allies": allies, "kills": kills_by_type.duplicate(),
		"nirvana_used": get_meta("nirvana_used", false), "defeated": defeated.duplicate(true),
		"spirit_stones": spirit_stones, "cores": beast_cores.size(), "herbs": spirit_herbs, "materials": materials.duplicate(), "gear": gear_loot.duplicate(),
		"manuals": hero.manuals.duplicate(true) if hero else [], "combat_items": items,
		"hp_frac": (hero.hp / hero.max_hp) if hero and hero.max_hp > 0.0 else 0.0, "elapsed": elapsed})

func simulate(seconds: float, dt := 1.0 / 60.0) -> String:
	var t := 0.0
	while running and t < seconds:
		step(dt)
		t += dt
	if running:
		_finish("timeout")
	return result

func _check_end() -> void:
	if not running:
		return
	if mode == "stress":
		return
	if mode == "tribulation" and trib_phase < _trib_waves():
		return
	for a in actors:
		if a.team != 0 and a.alive() and a.kind != "swarm":
			return
	for a in actors:
		if a.team != 0 and a.alive():
			return
	_finish("victory")

func _finish(r: String) -> void:
	if running:
		if r == "victory" and hero and hero.alive():
			collect_all_loot()
		running = false
		result = r
		if not headless:
			Sound.fight_over(r)
		finished.emit(r)

# ------------------------------------------------------------------ input (manual control)
func _read_input(dt: float) -> void:
	if Input.is_action_just_pressed("auto_toggle"):
		player_auto = not player_auto
		add_text(player.hit_center() + Vector2(0, -120), "Auto-battle ON" if player_auto else "Manual", Color(1, 0.9, 0.5), 24)
	if Input.is_action_just_pressed("take_over"):
		take_over()
	for c in [["cmd_focus", "focus"], ["cmd_guard", "guard"], ["cmd_fallback", "fallback"]]:
		if Input.is_action_just_pressed(c[0]):
			command_companions(c[1])
	# flee: hold X
	if Input.is_action_pressed("flee") and flee_cd <= 0.0 and player.alive():
		flee_t += dt * (2.0 if at_flee_edge(player) else 1.0)
		fleeing = true
		if flee_t >= 1.5:
			attempt_flee()
	else:
		flee_t = 0.0
		fleeing = false
	# M1b.2c (user note 6): quick items 1-5 always work, auto-battle or not; step() applies the queue
	for i in 5:
		if Input.is_action_just_pressed("item%d" % (i + 1)):
			request_item(i)
	if player_auto:
		return
	var p := player
	p.move = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	p.aim = get_global_mouse_position()
	p.want_basic = Input.is_action_pressed("basic")
	p.want_tech = -1
	if Input.is_action_just_pressed("tech_rmb"): p.want_tech = 0
	elif Input.is_action_just_pressed("tech_q"): p.want_tech = 1
	elif Input.is_action_just_pressed("tech_e"): p.want_tech = 2
	elif Input.is_action_just_pressed("tech_r"): p.want_tech = 3
	p.want_divine = Input.is_action_just_pressed("divine")
	p.want_mystic = Input.is_action_just_pressed("mystic")
	p.want_talent = -1
	for ti in 5:
		if Input.is_action_just_pressed(["talent_v", "talent_b", "talent_n", "artifact_z", "artifact_c"][ti]):
			p.want_talent = ti
	p.want_move_art = Input.is_action_just_pressed("move_art")
	p.ward_held = Input.is_action_pressed("ward")
	p.want_swap = Input.is_action_just_pressed("swap")
	p.want_item = -1

## M1b.2c: queue quick-item slot i (keys 1-5 are slots 0-4) for the controlled character. Works in
## auto-battle and manual mode without turning auto off; step() hands it to the actor on the next frame.
func request_item(i: int) -> void:
	if i >= 0:
		_queued_item = i

func _autocast() -> void:
	var p := player
	if p.busy() or p.want_tech >= 0 or p.want_divine or p.want_mystic or p.warding():
		return
	var t = nearest_target(p.position, 0, 900.0)
	if t == null:
		return
	var b: Brain2D = brains[p]
	for k in ["divine", "mystic", "t0", "t1", "t2", "t3"]:
		if not p.auto_on(k):
			continue
		var id := p.slot_tech(k)
		var d := Arts.tech(id)
		if id == "" or not p.tech_ready(id) or not b.sensible(id, d, p.position.distance_to(t.position), t):
			continue
		p.aim = t.hit_center()
		match k:
			"divine": p.want_divine = true
			"mystic": p.want_mystic = true
			_: p.want_tech = int(k.substr(1))
		return

## Situational help (06c §11.3): an NPC who is near and has reason to help joins on their own.
## The world sim will decide this later (relationship, debts, sect ties); here it is a menu option.
func _check_situational() -> void:
	if situational != "friend" or _friend_joined or mode == "stress":
		return
	var serious := (boss != null and boss.alive() and boss.aggro) or hero.hp < hero.max_hp * 0.5
	if not serious:
		return
	_friend_joined = true
	var a := Actor.new()
	a.fname = "Han Ze (old friend)"
	a.position = clamp_to_walkable(hero.position + Vector2(-520, 120), 26.0)
	entities.add_child(a)
	a.setup(self, "m_c1", 0.16, 0)
	a.set_look({"rig": "m_c1", "robe": [0.33, 0.6, 0.95], "hair": Color(0.32, 0.24, 0.18)})
	a.radius = 26.0
	a.max_hp = 360.0; a.hp = 360.0
	a.realm_tier = hero.realm_tier
	a.realm_name = hero.realm_name
	a.element = "wind"
	a.loadouts = [{"basic": {"form": "saber", "grade": "earth", "affixes": [], "mastery": 5}, "techs": ["fan", "qi_barrier", "sword_wall"], "divine": "", "mystic": "", "move": "cloud_step", "auto": {}}]
	a.rebuild_basic()
	actors.append(a)
	party.append(a)
	var b := Brain2D.new(a, "companion", "balanced", rng.randi())
	b.pref_range = 160.0
	b.priority = ["t0", "t1", "t2"]
	brains[a] = b
	message.emit("Han Ze happens to be nearby. He sees your plight and joins the fight!", Color(0.8, 1.0, 0.85))
	add_text(a.hit_center() + Vector2(0, -110), "Han Ze joins!", Color(0.8, 1.0, 0.85), 26)

func take_over() -> void:
	var alive_party := party.filter(func(a): return a.alive())
	if alive_party.size() < 2:
		return
	var i := alive_party.find(player)
	_set_controlled(alive_party[(i + 1) % alive_party.size()])

func _set_controlled(a: Actor) -> void:
	if player and brains.has(player):
		brains[player].mode = "companion"
	player = a
	player_brain = brains[a]
	player_brain.mode = "player"
	add_text(a.hit_center() + Vector2(0, -130), "Controlling: " + a.fname, Color(1, 0.95, 0.6), 24)

func command_companions(cmd: String) -> void:
	for a in party:
		if a != player:
			a.command = cmd
	var names := {"focus": "Focus my target", "guard": "Guard me", "fallback": "Fall back"}
	add_text(player.hit_center() + Vector2(0, -130), names[cmd], Color(0.8, 1, 0.8), 22)

func auto_resolve() -> String:
	player_auto = true
	var was := headless
	headless = true
	var r := simulate(300.0)
	headless = was
	return r

# ------------------------------------------------------------------ fleeing
func engaged_enemies() -> Array:
	return hostile_actors(0).filter(func(a): return a.aggro and a.kind != "swarm")

func at_flee_edge(a: Actor) -> bool:
	if arena_radius <= 0.0:
		return false
	return absf(a.position.x - arena_center.x) > arena_radius * 0.8

func flee_chance(a: Actor) -> float:
	var foes := engaged_enemies()
	if foes.is_empty():
		return 1.0
	var fastest := 1.0
	var strongest := 0.0
	for f in foes:
		fastest = maxf(fastest, f.speed)
		strongest = maxf(strongest, f.realm_tier)
	var move_bonus: float = {"blink": 0.1, "cloud_step": 0.05}.get(a.loadout().get("move", ""), 0.0)
	var c: float = 0.5 + move_bonus + (a.speed / fastest - 1.0) * 0.5
	c -= maxf(0.0, (strongest - a.realm_tier) / 0.25) * 0.15
	if a.hp < a.max_hp * 0.3:
		c -= 0.1
	return clampf(c, 0.05, 0.95)

func attempt_flee() -> bool:
	flee_t = 0.0
	var c := flee_chance(player)
	if rng.randf() < c:
		var lost := ""
		if rng.randf() < 0.1 and hero.manuals.size() > 1:
			var equipped: Dictionary = hero.loadout().basic
			var spare := hero.manuals.filter(func(m): return m != equipped)
			if spare.size() > 0:
				var m: Dictionary = spare[rng.randi_range(0, spare.size() - 1)]
				hero.manuals.erase(m)
				lost = "\nIn the scramble you dropped: " + m.name
		var foes := engaged_enemies()
		var grudge: String = ("\n%s will remember this (grudge)." % foes[0].fname) if foes.size() > 0 else ""
		message.emit("You escaped (%d%% chance).%s%s" % [roundi(c * 100), lost, grudge], Color(0.8, 0.95, 1.0))
		_finish("fled")
		return true
	flee_cd = 5.0
	player.stun_t = 0.8
	add_text(player.hit_center() + Vector2(0, -120), "Escape failed!", Color(1, 0.5, 0.4), 26)
	message.emit("Escape failed (%d%% chance). Try again in 5 s." % roundi(c * 100), Color(1, 0.6, 0.5))
	return false

# ------------------------------------------------------------------ queries
func hostile_actors(team: int) -> Array:
	if _hostile_cache.has(team):
		return _hostile_cache[team]
	var out: Array = []
	for a in actors:
		if a.team != team and a.alive():
			out.append(a)
	_hostile_cache[team] = out
	return out

func targets_for(bullet_team: int) -> Array:
	return hostile_actors(bullet_team)

func nearest_target(from: Vector2, team: int, maxd := INF):
	var best = null
	var bd := maxd * maxd
	for a in hostile_actors(team):
		var d := from.distance_squared_to(a.position)
		if d < bd:
			bd = d
			best = a
	return best

func focus_target():
	if last_target and is_instance_valid(last_target) and last_target.alive():
		return last_target
	var t = nearest_target(player.aim, 0, 500.0)
	return t if t else nearest_target(player.position, 0, 1200.0)

## M1b.2c 1.3b: hostile techniques whose hit is a fast lane instead of a telegraph disc: the boar charge,
## serpent lunge and hawk dive (invisible hit bullets) and the ape's boulder. speed/life/radius mirror the
## bullets cast_tech spawns; the wind-up forecast uses them before the bullet exists.
const LANE_TECH := {
	"charge": {"speed": 1350.0, "life": 0.5, "radius": 56.0},
	"lunge": {"speed": 1050.0, "life": 0.26, "radius": 42.0},
	"dive": {"speed": 1550.0, "life": 0.42, "radius": 50.0},
	"boulder": {"speed": 520.0, "life": 1.6, "radius": 46.0},
}
const LANE_LIVE := 0.2   # a projectile sweeps past a spot in a fraction of a second

## M1b.2c 1.3a: hostile danger zones around actor `a` right now: every enemy telegraphed strike that is
## pending or still live and has not spent itself on `a`, every enemy ground hazard, and (1.3b) every fast
## lane: a wind-up lunge/charge/dive/boulder aimed at `a`, or a heavy projectile / lunge bullet still on
## its way. Pure query, no RNG. Disc zones: {pos, r, land, live}. Lane zones (capsules): {a, b, r, land,
## live, lane: true}. `a.position` must stay out of every zone.
##   r    = hit radius + a.radius + margin (strikes test a.hit_center(), so zone coordinates are in position space)
##   land = seconds until it starts hurting (0 = already live)
##   live = seconds it stays dangerous after landing
func danger_zones(a: Actor, margin := 12.0) -> Array:
	var out: Array = []
	if bullets == null or a == null:
		return out
	var b: BulletSystem = bullets
	var hc_off: Vector2 = a.hit_center() - a.position
	# 1.3b: fast lanes already in flight (heavy projectiles and lunge hit bullets), swept from now to their end.
	for i in b.count:
		if int(b.team[i]) == a.team:
			continue
		var m = b.meta[i]
		if m == null or m.get("telegraph", false):
			continue
		var tech: String = String(m.get("tech", ""))
		if tech == "" or not LANE_TECH.has(tech):
			continue   # ordinary bullets are left to the brain's own bullet dodge
		var bhit: Dictionary = m.get("hit", {})
		if bhit.has(a):
			continue   # a projectile hits each actor at most once
		var v: Vector2 = b.vel[i]
		var sp: float = v.length()
		if sp < 1.0:
			continue
		var dir: Vector2 = v / sp
		var q: Vector2 = b.pos[i] - hc_off
		var ahead: float = (a.position - q).dot(dir)
		if ahead < -sp * LANE_LIVE:
			continue   # well past the actor; kept a little longer so the walk guard still covers the pass
		var lf: float = float(b.life[i])
		out.append({"a": q, "b": q + dir * sp * lf, "r": float(b.radius[i]) + a.radius + margin,
			"land": maxf(0.0, minf(ahead / sp, lf)), "live": LANE_LIVE, "lane": true})
	# telegraphed strikes (discs)
	for i in b.count:
		if int(b.team[i]) == a.team:
			continue
		var m = b.meta[i]
		if m == null or not m.get("telegraph", false):
			continue
		var hit: Dictionary = m.get("hit", {})
		if hit.has(a):
			continue   # a strike hits each actor at most once
		out.append({"pos": b.pos[i] - hc_off, "r": float(b.radius[i]) + a.radius + margin,
			"land": maxf(0.0, float(b.delay[i])), "live": maxf(0.0, float(b.life[i]))})
	# 1.3b: lanes still in the wind-up: forecast from the caster along its locked aim (reacts before release).
	for e in actors:
		if e.team == a.team or not e.alive() or e.state != "cast" or e._cast_done:
			continue
		var tech: String = String(e._cast_id)
		if not LANE_TECH.has(tech):
			continue
		var d: Dictionary = LANE_TECH[tech]
		var o: Vector2 = e.hit_center()
		var dir: Vector2 = (e._cast_aim - o).normalized()
		if dir == Vector2.ZERO:
			continue
		var start: Vector2 = o - hc_off
		var speed: float = float(d.speed)
		var length: float = speed * float(d.life)
		var remain: float = maxf(0.0, float(Arts.tech(tech).get("cast", 0.0)) - e.state_t)
		var ahead: float = clampf((a.position - start).dot(dir), 0.0, length)
		var live: float = LANE_LIVE if tech == "boulder" else float(d.life)
		out.append({"a": start, "b": start + dir * length, "r": float(d.radius) + a.radius + margin,
			"land": remain + ahead / speed, "live": live, "lane": true})
	for hz in hazards:
		if int(hz.team) == a.team:
			continue
		var land: float = maxf(0.0, float(hz.get("delay", 0.0)))
		var live: float = float(hz.life) if land > 0.0 else float(hz.life) - float(hz.t)
		if live <= 0.0:
			continue
		out.append({"pos": hz.pos, "r": float(hz.r) + a.radius + margin, "land": land, "live": live})
	return out

## M1b.2b (your note 9): event and ambush foes take their realm from yours (within the region's range),
## never a fixed "Foundation Establishment 1" in front of a Qi Condensation 3 player.
const FOE_OFFSET := {"rogue": [-1, 1], "caster": [0, 2], "rival": [0, 2], "puppet": [-1, 1], "hunter": [0, 1], "digger": [1, 2]}
func _relabel_by_player(a: Actor, type: String, opts: Dictionary) -> void:
	var prl: Array = opts.get("player_rl", [])
	if prl.size() < 2:
		return
	var pr := int(prl[0])
	var pl := int(prl[1])
	var off: Array = FOE_OFFSET.get(type, [-1, 1])
	var band: Array = opts.get("band", [1, 15])
	if pr <= 1:
		var lay := clampi(pl + rng.randi_range(int(off[0]), int(off[1])), maxi(1, int(band[0]) - 2), mini(15, int(band[1]) + 2))
		a.realm_name = Cultivation.realm_label(1, lay)
		a.realm_tier = float(Cultivation.combat_stats(1, lay).tier)
	else:
		var st := clampi(pl + rng.randi_range(int(off[0]), int(off[1])), 0, 3)
		a.realm_name = Cultivation.realm_label(pr, st)
		a.realm_tier = float(Cultivation.combat_stats(pr, st).tier)
		a.set_meta("rl", [pr, st])
		return
	a.set_meta("rl", [1, Cultivation.layer_of(a.realm_name) if a.realm_name.begins_with("Qi Condensation") else 10])

## Playtest 7, note 5: the first of the strongest kind stands exactly where the text says (Foes), the others up to two steps lower.
func _leader(list: Array) -> int:
	var at := 0
	var out := 0
	var best := -9
	for e in list:
		var w := int((FOE_OFFSET.get(String(e[0]), [-1, 1]) as Array)[1]) + (3 if String(e[0]).ends_with("_alpha") else 0)
		if w > best:
			best = w
			out = at
		at += int(e[1])
	return out

func _relabel(a: Actor, opts: Dictionary, leads: bool) -> void:
	var r := int(opts.foe_rl[0])
	var lay := int(opts.foe_rl[1])
	if not leads:
		lay = maxi(1 if r <= 1 else 0, lay - rng.randi_range(0, 2 if r <= 1 else 1))
	a.realm_name = Cultivation.realm_label(r, lay) + (" · holding back" if opts.get("foe_held", false) else "")
	var prl: Array = opts.get("player_rl", [r, lay])
	a.realm_tier = float(Cultivation.combat_stats(int(prl[0]), int(prl[1])).tier) if opts.get("foe_held", false) else float(Cultivation.combat_stats(r, lay).tier)
	a.set_meta("rl", [r, lay])

## M1b.2: a human foe's root, physique, bone and divine sense (read by inspection; plundered in 2b).
func _npc_talents(a: Actor) -> void:
	var st := Talents.roll_set(rng)
	var lv := clampi(int(a.realm_tier) - 1, 0, 3)
	for k in st:
		if not (st[k] as Dictionary).is_empty():
			st[k]["stage"] = lv
			st[k]["hidden"] = false
	st["root"] = Talents.roll_root(rng)
	st["ds"] = 10.0 + 12.0 * a.realm_tier + rng.randf_range(-5.0, 5.0)
	a.set_meta("npc", st)

## Inspection level of a foe for the hero: 2 everything, 1 realm only, 0 "???".
func inspect_level(t: Actor) -> int:
	if hero == null or not t.has_meta("npc"):
		return 1
	var mine := float(hero.get_meta("inspect", 15.0))
	var theirs := float(t.get_meta("npc").get("ds", 15.0))
	if mine >= theirs + 10.0 or mine >= 99.0:
		return 2
	return 1 if mine >= theirs - 10.0 else 0

var hover_target: Actor = null
var defeated: Array = []

func hud_target():
	if hover_target and is_instance_valid(hover_target) and hover_target.alive():
		return hover_target
	if boss and boss.alive() and boss.aggro:
		return boss
	var t = focus_target()
	return t if t and t.aggro else null

func clamp_to_walkable(p: Vector2, r: float) -> Vector2:
	p.x = clampf(p.x, bounds.position.x + r, bounds.end.x - r)
	p.y = clampf(p.y, bounds.position.y + r + 40.0, bounds.end.y - r)
	if arena_radius > 0.0:
		var d := p - arena_center
		var e := Vector2(d.x, d.y * 1.45)
		if e.length() > arena_radius - r:
			e = e.normalized() * (arena_radius - r)
			p = arena_center + Vector2(e.x, e.y / 1.45)
	var key := Vector2i(int(floor(p.x / PROP_CELL)), int(floor(p.y / PROP_CELL)))
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			for idx in _prop_grid.get(key + Vector2i(dx, dy), []):
				var pr: Dictionary = props[idx]
				var d2: Vector2 = p - pr.pos
				var min_d: float = pr.r + r
				if d2.length_squared() < min_d * min_d and d2.length_squared() > 0.01:
					p = pr.pos + d2.normalized() * min_d
	return p

# ------------------------------------------------------------------ attacks
func _col(team: int, c: Color) -> Color:
	return c if team == 0 else c.lerp(Color(1, 1, 1), 0.15)

func _buff(a: Actor) -> float:
	return (1.3 if a.buff_t > 0.0 else 1.0) * (1.2 if a.domain_buff else 1.0) * a.art_k

func fire_basic(a: Actor, aim: Vector2) -> void:
	if not headless:
		Sound.swing(a)
	var s: Dictionary = a.basic_spec
	var origin := a.hit_center()
	var dir := (aim - origin).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(a.facing, 0)
	var n: int = int(s.count)
	var spread := deg_to_rad(float(s.spread))
	var knock: float = s.knock
	if int(s.get("combo_knock", 0)) > 0 and a.basic_hits % int(s.combo_knock) == 0:
		knock *= 4.0
	# M1b.2 talent buffs on basic attacks: Sword Intent (pierce + crit), Hawk Lock (homing)
	var bfx: Dictionary = s.fx
	var pierce := int(s.pierce)
	if a.tb("intent") > 0.0 or a.tb("homing") > 0.0:
		bfx = bfx.duplicate()
		if a.tb("intent") > 0.0:
			bfx["crit"] = 1.0
			pierce = -1
			a.tbuf.intent[0] = a.tb("intent") - 1.0
			if a.tb("intent") <= 0.0: a.tbuf.erase("intent")
		if a.tb("homing") > 0.0:
			bfx["homing"] = 1.0
			a.tbuf.homing[0] = a.tb("homing") - 1.0
			if a.tb("homing") <= 0.0: a.tbuf.erase("homing")
	if a.tb("lifesteal") > 0.0:
		if bfx == s.fx: bfx = bfx.duplicate()
		bfx["lifesteal"] = float(bfx.get("lifesteal", 0.0)) + a.tb("lifesteal")
	for i in n:
		var ang := 0.0 if n == 1 else -spread / 2.0 + spread * i / (n - 1)
		var d := dir.rotated(ang)
		var m := {"fx": bfx, "owner": a, "knock": knock, "angle": d.angle(), "basic": true, "trail": a.element}
		m.merge(s.get("sprite_meta", {}))
		if m.has("aura"):
			m.erase("trail")   # the painted streak replaces the procedural puffs
		bullets.spawn(origin + d * (float(s.offset) + 10.0), d * float(s.speed), float(s.radius), float(s.dmg) * _buff(a),
			a.team, int(s.shape), _col(a.team, s.col), float(s.life), pierce, m)

func shoot(a: Actor, from: Vector2, dir: Vector2, speed: float, r: float, dmg: float, shp: int, c: Color, lf: float,
		prc := 1, fx := {}, knock := 50.0, dl := 0.0, trn := 0.0, extra := {}) -> void:
	if a.blind_t > 0.0:   # blinded (Dark): shots stray
		dir = dir.rotated(rng.randf_range(-0.35, 0.35))
	var m := {"fx": fx, "owner": a, "knock": knock, "angle": dir.angle()}
	m.merge(extra)
	bullets.spawn(from, dir * speed, r, dmg * _buff(a), a.team, shp, _col(a.team, c), lf, prc, m, dl, trn)

## Telegraphed area strike at `at` (radius r, lands after `dl`). Hostile strikes (team != 0) carry a dark
## element-coloured warning (`warn` = element name, else the caster's); player strikes keep the pale look.
func strike(a: Actor, at: Vector2, r: float, dmg: float, c: Color, dl: float, fx := {}, knock := 120.0, bolt := false, drop := "", warn := "") -> void:
	var m := {"fx": fx, "owner": a, "knock": knock, "telegraph": true, "delay0": dl, "bolt": bolt, "drop": drop}
	if a.team != 0:
		m["warn_col"] = BulletSystem.warn_color(warn if warn != "" else a.element, c)
	bullets.spawn(at, Vector2.ZERO, r, dmg * _buff(a), a.team, Arts.Shape.ORB, _col(a.team, c), dl + 0.14, -1, m, dl)

func pattern_ring(at: Vector2, n: int, speed: float, team: int, c: Color, dmg: float, r := 14.0, owner = null, offset := 0.0) -> void:
	for i in n:
		var d := Vector2.RIGHT.rotated(offset + TAU * i / n)
		bullets.spawn(at, d * speed, r, dmg, team, Arts.Shape.ORB, _col(team, c), 4.0, 1, {"fx": {}, "owner": owner, "knock": 40.0})

func _fan(a: Actor, dir: Vector2, n: int, spread_deg: float, speed: float, r: float, dmg: float, shp: int, c: Color, lf: float, fx := {}, prc := 1, trail := "", painted := {}) -> void:
	var spread := deg_to_rad(spread_deg)
	var extra: Dictionary = {"trail": trail} if trail != "" else {}
	if not painted.is_empty():
		extra = painted.duplicate()
	for i in n:
		var ang := 0.0 if n == 1 else -spread / 2.0 + spread * i / (n - 1)
		shoot(a, a.hit_center(), dir.rotated(ang), speed, r, dmg, shp, c, lf, prc, fx, 50.0, 0.0, 0.0, extra)

func _sh(a: Actor) -> int:
	return int(a.basic_spec.get("shape", Arts.Shape.ORB))

func _tr(e: String) -> Dictionary:
	return {"trail": e}

## An art as its caster has mastered it (ArtBook.STEPS): stronger, wider, one strike more, a sign in the sky.
func cast_tech(a: Actor, id: String, aim: Vector2) -> void:
	var m := ArtBook.step(float(a.arts.get(id, 0.0))) if a.arts.has(id) else 0
	if a.hero:
		a.art_casts[id] = int(a.art_casts.get(id, 0)) + 1
	a.art_step = m
	a.art_k = float(ArtBook.STEPS[m][2])
	_cast_tech(a, id, aim)
	if m >= 2 and String(Arts.tech(id).get("slot", "")) == "skill" and float(Arts.tech(id).range) > 0.0:   # Great mastery: a second strike follows
		var dir2 := (aim - a.hit_center()).normalized()
		for i in 3:
			shoot(a, a.hit_center(), dir2.rotated((i - 1) * 0.16), 900.0, 15.0, 5.0 * a.power, _sh(a), Arts.ELEMENTS[a.element].col, 0.7, 1, {}, 40.0, 0.22)
	if m >= 3:
		add_glyph(aim + Vector2(0, -150), {"fire": "炎", "water": "水", "metal": "金", "wood": "木", "earth": "土", "lightning": "雷", "ice": "冰", "wind": "风"}.get(a.element, "道"), Arts.ELEMENTS[a.element].col.lightened(0.35))
		add_ring(aim, 150.0, Arts.ELEMENTS[a.element].col.lightened(0.2))
	a.art_k = 1.0
	a.art_step = 0

func _cast_tech(a: Actor, id: String, aim: Vector2) -> void:
	if not headless:
		Sound.cast(a)
	if id.begins_with("tk_"):
		_talent_skill(a, id, aim)
		return
	if id in ["slam", "stomp", "moon_spiral", "spiral", "howl_wave"]:
		shake(0.3, 12.0)
		add_dust(a.position, 2.2)
	var o := a.hit_center()
	var dir := (aim - o).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(a.facing, 0)
	var ec: Color = Arts.ELEMENTS[a.element].col
	var efx: Dictionary = a.basic_spec.get("fx", {})
	var L := a.power   # beasts: their level × the hunting ground's damage (enrage raises it further)
	var el := a.element
	match id:
		# ---- divine arts ----
		"thunder":
			var pts := [aim, aim + Vector2(120, 0), aim + Vector2(-120, 0), aim + Vector2(0, 85), aim + Vector2(0, -85)]
			for i in pts.size():
				strike(a, pts[i], 95.0, 46.0 * a.power, Color(0.8, 0.85, 1.0), 0.35 + i * 0.09, {"stun": 0.4, "chain": 1}, 220.0, true, "", "lightning")
			add_glyph(aim + Vector2(0, -60), "雷", Color(0.85, 0.9, 1.0))
		"sword_storm":
			strike(a, aim, 130.0, 40.0 * a.power, Color(0.6, 0.9, 1.0), 0.55, efx, 260.0, false, "giant_sword", el)
			emitters.append({"owner": a, "type": "storm", "t": 0.0, "dur": 1.8, "rate": 0.045, "acc": 0.0, "aim": aim})
			add_glyph(o + Vector2(0, -80), "剑", Color(0.8, 0.95, 1.0))
		"spear_halo":
			# spears gather in a halo behind you, then all fly at the target
			for i in 16:
				var ang := dir.angle() + PI + (i - 7.5) / 7.5 * 1.25
				var p0 := o + Vector2.RIGHT.rotated(ang) * 120.0 + Vector2(0, -30)
				var to_t: Vector2 = (aim + Vector2(rng.randf_range(-40, 40), rng.randf_range(-30, 30)) - p0).normalized()
				shoot(a, p0, to_t, 1250.0, 16.0, 24.0 * a.power, Arts.Shape.SPEAR, Color(1.0, 0.82, 0.35), 1.0, 2, efx, 120.0, 0.45 + i * 0.025, 0.0, {"show": true, "trail": "metal"})
			add_glyph(o + Vector2(0, -90), "日", Color(1.0, 0.82, 0.35))
		# ---- mystic ----
		"ink_domain":
			add_domain(a, a.position, 450.0, 10.0)
		# ---- skills ----
		"flame_qi":
			for i in 5:
				shoot(a, o, dir.rotated((i - 2) * 0.17), 620.0 + 40.0 * (i % 2), 17.0 * (1.0 + 0.12 * a.art_step), 9.0 * a.power, Arts.Shape.ORB, ec, 0.75, 1, {"burn": 4.0}.merged(efx), 40.0, 0.0, 0.0, _tr("fire" if el == "fire" else el))
		"flowing_qi":
			for i in 3:
				shoot(a, o, dir.rotated((i - 1) * 0.12), 560.0, 34.0 * (1.0 + 0.12 * a.art_step), 12.0 * a.power, Arts.Shape.CRESCENT, ec, 0.95, 4, {"slow": 1.4}.merged(efx), 70.0, 0.1 * i, 0.0, _tr("water" if el == "water" else el))
		"sharp_qi":
			for i in 6:
				shoot(a, o + dir.orthogonal() * (14.0 if i % 2 else -14.0), dir, 1500.0, 11.0 * (1.0 + 0.12 * a.art_step), 7.6 * a.power, Arts.Shape.NEEDLE, ec, 0.6, 1, {"armor_break": 3.0}.merged(efx), 15.0, 0.05 * i, 0.0, _tr("metal" if el == "metal" else el))
		"green_qi":
			for i in 6:
				shoot(a, o, dir.rotated((i - 2.5) * 0.3), 460.0, 14.0 * (1.0 + 0.12 * a.art_step), 7.0 * a.power, Arts.Shape.LEAF, ec, 1.5, 1, {"homing": 1.0, "heal_on_hit": 1.2}.merged(efx), 15.0, 0.0, 0.0, _tr("wood" if el == "wood" else el))
		"heavy_qi":
			shoot(a, o, dir, 480.0, 40.0 * (1.0 + 0.12 * a.art_step), 38.0 * a.power, Arts.Shape.ROCK, ec, 0.95, 3, {"stun": 0.5}.merged(efx), 260.0, 0.0, 0.0, _tr("earth" if el == "earth" else el))
		"mountain_drop":
			a.position = clamp_to_walkable(a.position + (aim - o).limit_length(380.0), a.radius)
			strike(a, a.position, 170.0 * (1.0 + 0.08 * a.art_step), 34.0 * a.power, ec, 0.12, {"stun": 0.6}.merged(efx), 420.0)
			add_ring(a.position, 170.0, ec)
			add_dust(a.position, 2.4)
			shake(0.2, 9.0)
		"returning_crane":
			for i in 3:
				var way := dir.rotated((i - 1) * 0.22)
				shoot(a, o, way, 980.0, 18.0, 9.0 * a.power, Arts.Shape.CRESCENT, ec.lightened(0.35), 0.62, -1, efx, 40.0, 0.0, 0.0, _tr(el))
				shoot(a, o + way * 600.0, -way, 980.0, 18.0, 9.0 * a.power, Arts.Shape.CRESCENT, ec.lightened(0.35), 0.62, -1, efx, 40.0, 0.66, 0.0, _tr(el))
		"still_mountain":
			a.shield = maxf(a.shield, 60.0 * (1.0 + 0.15 * a.art_step))
			a.shield_t = 5.0
			a.heal_left += 35.0 * (1.0 + 0.15 * a.art_step)
			add_glyph(o + Vector2(0, -90), "山", Color(0.85, 0.8, 0.65))
		"fan":
			_fan(a, dir, 7, 60.0, 900.0, 20.0, 11.0 * a.power, _sh(a), ec, 0.6, efx, 1, el, a.basic_spec.get("sprite_meta", {}))
		"sword_rain":
			for i in 10:
				var p := aim + Vector2(rng.randf_range(-150, 150), rng.randf_range(-100, 100))
				strike(a, p, 40.0, 16.0 * a.power, ec, 0.25 + i * 0.05, efx, 80.0, false, "sword", el)
		"frost_ring":
			_fan(a, dir, 9, 50.0, 560.0, 16.0, 9.0 * a.power, Arts.Shape.SHARD, Color(0.7, 0.95, 1.0), 0.6, {"chill": 2, "slow": 1.5}, 1, "ice")
		"spike":
			shoot(a, o, dir, 650.0, 18.0, 15.0 * a.power, Arts.Shape.NEEDLE, Color(0.85, 0.6, 1.0), 2.0, 1, {"stun": 1.0, "homing": 1.0}, 0.0, 0.0, 0.0, _tr("spirit"))
		"qi_barrier":
			a.shield = 90.0
			a.shield_t = 6.0
		"heal":
			# heals the most wounded party member in range
			var best := a
			for m in party:
				if m.alive() and m.position.distance_to(a.position) < 500.0 and m.hp / m.max_hp < best.hp / best.max_hp:
					best = m
			best.heal_left += 70.0
			add_text(best.hit_center() + Vector2(0, -90), "+70", Color(0.5, 1, 0.5), 22)
		"swords":
			a.launch_swords(aim)
		"sword_wall":
			var side := dir.orthogonal()
			for i in 7:
				var p0 := o + dir * 170.0 + side * (i - 3) * 46.0
				shoot(a, p0, dir, 1300.0, 18.0, 16.0 * a.power, Arts.Shape.SWORD, Color(0.75, 0.92, 1.0).lerp(ec, 0.5), 0.6, -1, efx, 90.0, 0.45 + absf(i - 3) * 0.04, 0.0, {"show": true, "trail": el})
		"summon_beast":
			spawn_summon(a, a.position + dir * 80.0)
		# ---- beasts ----
		"bite", "nip":
			var big := id == "bite"
			shoot(a, o + dir * (40.0 if big else 25.0), dir, 200.0, 40.0 if big else 22.0, (12.0 if big else 5.0) * L, Arts.Shape.CLAW, Color(0.95, 0.95, 1.0), 0.14, -1, {}, 120.0 if big else 40.0)
		"pounce":
			a.vel = dir * 1150.0
			shoot(a, o, dir, 1150.0, 48.0, 16.0 * L, Arts.Shape.ORB, Color(1, 1, 1, 0.0), 0.3, 1, {}, 200.0)
		"howl":
			a.buff_t = 6.0
			_fan(a, dir, 3, 30.0, 320.0, 34.0, 6.0 * L, Arts.Shape.CRESCENT, Color(0.35, 0.5, 1.0), 1.4, {}, 1, "moon")
			for b in actors:
				if b.team == a.team and b.alive() and b.position.distance_to(a.position) < 600.0:
					b.buff_t = 6.0
					if brains.has(b): brains[b].aggro_all()
		"charge":
			# iron-hide boar: a straight charge; slamming into a tree or rock stuns it
			a.vel = dir * 1350.0
			a.set_meta("charge_t", 0.5)
			a.set_meta("charge_dir", dir)
			shoot(a, o, dir, 1350.0, 56.0, 20.0 * L, Arts.Shape.ORB, Color(1, 1, 1, 0.0), 0.5, -1, {}, 380.0, 0.0, 0.0, {"tech": "charge"})
			add_dust(a.position, 1.4)
		"tusk":
			shoot(a, o + dir * 55.0, dir, 240.0, 62.0, 14.0 * L, Arts.Shape.CLAW, Color(0.95, 0.9, 0.85), 0.18, -1, {}, 240.0)
		"spit":
			_spit(a, aim, L)
		"lunge":
			a.vel = dir * 1050.0
			shoot(a, o, dir, 1050.0, 42.0, 13.0 * L, Arts.Shape.ORB, Color(1, 1, 1, 0.0), 0.26, 1, {"poison": 3.0}, 140.0, 0.0, 0.0, {"tech": "lunge"})
		"dive":
			a.vel = dir * 1550.0
			a.set_meta("charge_t", 0.42)
			shoot(a, o, dir, 1550.0, 50.0, 17.0 * L, Arts.Shape.ORB, Color(1, 1, 1, 0.0), 0.42, -1, {"chain": 1}, 220.0, 0.0, 0.0, {"tech": "dive"})
		"thunder_call":
			for i in 3:
				strike(a, aim + Vector2(rng.randf_range(-110, 110), rng.randf_range(-70, 70)), 80.0, 13.0 * L, Color(0.75, 0.8, 1.0), 0.75 + i * 0.12, {"stun": 0.25}, 120.0, true, "", "lightning")
		"boulder":
			shoot(a, o, dir, 520.0, 46.0, 22.0 * L, Arts.Shape.ROCK, Color(0.6, 0.55, 0.5), 1.6, 1, {"stun_build": 0.3}, 280.0, 0.0, 0.0, {"tech": "boulder"})
		"ape_slam":
			strike(a, a.position + dir * 110.0, 220.0, 24.0 * L, Color(0.75, 0.65, 0.5), 0.8, {"stun": 0.5}, 400.0, false, "", "earth")
			shake(0.25, 10.0)
		"swipe":
			shoot(a, o + dir * 60.0, dir, 240.0, 64.0, 15.0 * L, Arts.Shape.CLAW, Color(0.85, 0.85, 0.8), 0.2, -1, {}, 280.0)
		"venom_rain":
			for i in 6:
				_spit(a, aim + Vector2(rng.randf_range(-260, 260), rng.randf_range(-170, 170)), L, i * 0.15)
		"storm":
			for i in 9:
				strike(a, aim + Vector2(rng.randf_range(-320, 320), rng.randf_range(-210, 210)), 90.0, 15.0 * L, Color(0.75, 0.8, 1.0), 0.8 + i * 0.16, {"stun": 0.3}, 140.0, true, "", "lightning")
		"boulder_rain":
			for i in 6:
				strike(a, aim + Vector2(rng.randf_range(-280, 280), rng.randf_range(-180, 180)), 110.0, 22.0 * L, Color(0.65, 0.55, 0.45), 0.9 + i * 0.14, {"stun": 0.4}, 260.0, false, "", "earth")
		# ---- cultivators ----
		"fan3":
			_fan(a, dir, 3, 30.0, 520.0, 18.0, 10.0 * L, _sh(a), ec, 1.3, efx, 1, el, a.basic_spec.get("sprite_meta", {}))
		"ring8":
			for i in 3:
				shoot(a, o, dir.rotated((i - 1) * 0.12), 330.0 + i * 50.0, 18.0, 9.0 * L, _sh(a), ec, 2.2, 1, efx, 60.0, i * 0.12, 0.0, _tr(el))
		"mines":
			for i in 3:
				var p := aim + Vector2(rng.randf_range(-130, 130), rng.randf_range(-90, 90))
				strike(a, p, 70.0, 11.0 * L, ec, 0.9 + i * 0.15, {"slow": 1.5}, 80.0, false, "", el)
		# ---- bosses ----
		"fan7":
			_fan(a, dir, 5, 40.0, 420.0, 18.0, 12.0, Arts.Shape.PALM, ec, 3.0, {}, 1, "blood")
		"ring12":
			for i in 5:
				shoot(a, o, dir.rotated(rng.randf_range(-0.06, 0.06)), 460.0, 19.0, 12.0, Arts.Shape.PALM, ec, 2.6, 1, {}, 60.0, i * 0.1, 0.0, _tr("blood"))
		"ring16":
			for k in [-0.14, 0.0, 0.14]:
				shoot(a, o, dir.rotated(k), 950.0 if k == 0.0 else 800.0, 14.0, 16.0 if k == 0.0 else 10.0, Arts.Shape.SPEAR, Color(1, 0.3, 0.45), 1.4, 1, {}, 90.0, 0.0, 0.0, _tr("blood"))
		"spiral":
			boss_ultimates += 1
			emitters.append({"owner": a, "type": "spiral", "t": 0.0, "dur": 3.6, "rate": 0.08, "acc": 0.0,
				"angle": rng.randf() * TAU, "arms": 3, "col": Color(0.95, 0.15, 0.3)})
			add_glyph(o + Vector2(0, -150), "血", Color(0.75, 0.05, 0.12))
		"slam":
			strike(a, aim, 150.0, 35.0, Color(0.9, 0.2, 0.35), 0.85, {}, 300.0, false, "", el)
		"stomp":
			strike(a, a.position, 300.0, 40.0 * L * 0.5, Color(0.85, 0.85, 1.0), 0.75, {"stun": 0.6}, 420.0, false, "", el)
		"sweep":
			for i in 3:
				shoot(a, o + dir * (80.0 + i * 60.0), dir, 300.0, 70.0, 22.0 * L * 0.5, Arts.Shape.CLAW, Color(0.9, 0.95, 1.0), 0.22, -1, {}, 260.0, 0.35, 0.0, {"show": true})
		"howl_wave":
			_fan(a, dir, 7, 60.0, 420.0, 30.0, 10.0, Arts.Shape.CRESCENT, Color(0.3, 0.45, 1.0), 1.8, {}, 1, "moon")
			for i in 5:
				shoot(a, o, dir.rotated((i - 2) * 0.15), 300.0, 30.0, 8.0, Arts.Shape.CRESCENT, Color(0.3, 0.45, 1.0), 2.0, 1, {}, 50.0, 0.3, 0.0, _tr("moon"))
		"summon_cubs":
			var alive_swarm := actors.filter(func(x): return x.kind == "swarm" and x.alive()).size()
			var n := mini(10 if a.hp > a.max_hp * 0.5 else 16, 50 - alive_swarm)
			for i in n:
				var p2 := a.position + Vector2.RIGHT.rotated(TAU * i / maxf(1, n)) * rng.randf_range(160, 260)
				var c := spawn_enemy("cub", clamp_to_walkable(p2, 20.0), 3)
				c.aggro = true
			add_text(a.hit_center() + Vector2(0, -200), "The pack answers!", Color(0.85, 0.9, 1.0), 30)
		"moon_spiral":
			boss_ultimates += 1
			emitters.append({"owner": a, "type": "spiral", "t": 0.0, "dur": 4.0, "rate": 0.07, "acc": 0.0,
				"angle": rng.randf() * TAU, "arms": 4, "col": Color(0.5, 0.35, 1.0), "shape": Arts.Shape.CRESCENT})
			add_glyph(o + Vector2(0, -260), "月", Color(0.35, 0.4, 0.9))

func launch_sword(a: Actor, s: Dictionary, aim: Vector2) -> void:
	s.out = 1.2
	var origin := a.hit_center() + Vector2(cos(s.angle), sin(s.angle) * 0.45) * 70.0
	var dir := (aim - origin).normalized()
	shoot(a, origin, dir, 1500.0, 16.0, 16.0 * a.power, Arts.Shape.SWORD, Color(0.75, 0.95, 1.0).lerp(Arts.ELEMENTS[a.element].col, 0.45), 0.7, 2, a.basic_spec.get("fx", {}), 80.0, 0.0, 0.0, _tr(a.element))

func spawn_summon(owner: Actor, pos: Vector2) -> void:
	var s := Actor.new()
	s.fname = "Spirit Wolf (summoned)"
	s.position = clamp_to_walkable(pos, 30.0)
	entities.add_child(s)
	s.setup(self, "wolf", 0.17, owner.team)
	s.kind = "summon"
	s.ghost = true
	s.life_t = 12.0
	s.radius = 36.0
	s.max_hp = 160.0; s.hp = 160.0
	s.speed = 380.0
	s.power = owner.power * 1.2
	s.rig.tint = Color(0.6, 0.9, 1.25)
	s.enemy_techs = ["pounce", "bite"]
	actors.append(s)
	var b := Brain2D.new(s, "summon", "aggressive", rng.randi())
	b.pref_range = 70.0
	b.dodge_chance = 0.0
	brains[s] = b
	add_text(s.hit_center() + Vector2(0, -60), "Spirit Wolf answers!", Color(0.7, 0.95, 1.0), 22)

# ------------------------------------------------------------------ M1b.2: awakened talent skills (V / B / N)
func _talent_level(a: Actor, id: String) -> int:
	for t in a.talent_skills:
		if String(t[0]) == id:
			return int(t[1])
	return 1

func _hostiles_in(a: Actor, at: Vector2, r: float) -> Array:
	return hostile_actors(a.team).filter(func(b): return b.alive() and b.position.distance_to(at) < r)

func _talent_skill(a: Actor, id: String, aim: Vector2) -> void:
	var d := Arts.tech(id)
	var p: Dictionary = d.get("p", {})
	var lv := _talent_level(a, id)
	var k := 1.0 + 0.25 * float(lv - 1)
	var o := a.hit_center()
	var dir := (aim - o).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(a.facing, 0)
	var col: Color = p.get("col", Color(1.0, 0.85, 0.4))
	add_glyph(o + Vector2(0, -90), String(d.get("glyph", "")), col.darkened(0.2))
	add_text(o + Vector2(0, -150), String(d.name), Color(0.95, 0.85, 0.5), 24)
	match String(d.kind):
		"buff":
			var dur := float(p.get("dur", 6.0)) * (1.0 + 0.15 * float(lv - 1))
			for key in p:
				if key in ["dur", "hp_cost"]:
					continue
				var v := float(p[key])
				if key in ["power", "dr", "lifesteal", "atk_speed", "cd_rate", "crit"]:
					v *= k
				if key == "defy":   # Rebel Bone: the more attention you carry, the stronger you hit
					key = "power"
					v = clampf(0.1 + 0.002 * float(a.talent.get("attention", 0.0)), 0.1, 0.45) * k
				a.add_tbuf(key, v, dur)
			if float(p.get("hp_cost", 0.0)) > 0.0 and lv < 2:
				a.hp = maxf(1.0, a.hp - a.max_hp * float(p.hp_cost))
			if id == "tk_roar" and lv >= 3:
				a.add_tbuf("unstoppable", 1.0, 2.0)
			add_ring(a.position, 120.0, col)
		"heal":
			a.heal_left += a.max_hp * float(p.get("pct", 0.2)) * k
			if p.has("qi"):
				a.qi = minf(a.max_qi, a.qi + float(p.qi) * k)
			if p.get("cleanse", false):
				for v in ["burn_t", "poison_t", "slow_t", "root_t", "blind_t", "timeslow_t", "weak_t"]:
					a.set(v, 0.0)
				a.chill = 0
			if p.has("shield"):
				a.shield = maxf(a.shield, float(p.shield) * k * a.power)
				a.shield_t = 6.0
			add_ring(a.position, 140.0, Color(0.6, 1.0, 0.7))
		"shock":
			strike(a, a.position, float(p.r), float(p.dmg) * k * a.power, col, 0.05, p.get("fx", {}), 260.0, bool(p.get("bolt", false)), "", a.element)
			if p.has("weaken"):
				for b in _hostiles_in(a, a.position, float(p.r)):
					b.weak_t = float(p.weaken)
			add_ring(a.position, float(p.r), col)
			shake(0.2, 8.0)
		"strike":
			strike(a, a.position + dir * float(p.get("at", 120.0)), float(p.r), float(p.dmg) * k * a.power, col, 0.1, p.get("fx", {}), float(p.get("knock", 200.0)), false, "", a.element)
			add_ring(a.position + dir * float(p.get("at", 120.0)), float(p.r), col)
		"blast":
			strike(a, aim, float(p.r) * (1.0 + 0.1 * float(lv - 1)), float(p.dmg) * k * a.power, col, 0.45, p.get("fx", {}), 300.0, false, "", a.element)
			add_ring(aim, float(p.r), col)
			shake(0.3, 12.0)
		"ring":
			var n := int(p.get("n", 12))
			for i in n:
				var dd := Vector2.RIGHT.rotated(TAU * i / n)
				shoot(a, o, dd, 620.0, 16.0, float(p.dmg) * k * a.power, Arts.Shape.SHARD, col, 0.55, 2, p.get("fx", {}), 60.0)
			add_ring(a.position, 300.0, col)
		"fan":
			_fan(a, dir, int(p.get("n", 3)), float(p.get("spread", 20.0)), 1300.0, 22.0, float(p.dmg) * k * a.power, Arts.Shape.SWORD if id == "tk_bone_sword" else Arts.Shape.ORB, col, 0.7, p.get("fx", {}), -1 if id == "tk_bone_sword" else 1, "")
		"volley":
			for i in int(p.get("n", 6)):
				var dd := dir.rotated(rng.randf_range(-0.9, 0.9))
				var dmg := float(p.dmg) * k * a.power * (a.soul_mult if p.get("soul", false) else 1.0)
				shoot(a, o + dd * 40.0, dd, 700.0, 14.0, dmg, Arts.Shape.NEEDLE, col, 1.6, 1, p.get("fx", {}), 20.0, i * 0.05)
		"beam":
			var w := float(p.get("w", 30.0)) * (1.0 + 0.15 * float(lv - 1))
			shoot(a, o, dir, 2600.0, w, float(p.dmg) * k * a.power * (a.soul_mult if id == "tk_pupil_light" else 1.0), Arts.Shape.NEEDLE, col, 0.4, -1, p.get("fx", {}), 120.0)
			add_beam(o, o + dir * float(d.get("range", 900.0)), w, col)
		"cone":
			var ang := deg_to_rad(float(p.get("angle", 45.0)))
			for b in _hostiles_in(a, a.position, float(d.get("range", 600.0))):
				if absf(dir.angle_to((b.position - a.position).normalized())) > ang:
					continue
				if p.has("vuln"): b.vuln_t = float(p.vuln) * k
				if p.has("fear") and b.kind != "boss": b.fear_t = float(p.fear) + 0.5 * float(lv - 1)
				if p.get("dispel", false):
					b.shield = 0.0
					b.buff_t = 0.0
					b.tbuf.clear()
					if lv >= 2: b.silence_t = 2.0
				if p.has("stun") and b.kind != "boss": b.stun_t = maxf(b.stun_t, float(p.stun))
				add_ring(b.position, 50.0, col)
			add_beam(o, o + dir * float(d.get("range", 600.0)), 60.0, Color(col, 0.5))
		"zone":
			emitters.append({"owner": a, "type": "zone", "t": 0.0, "dur": float(p.dur) * (1.0 + 0.15 * float(lv - 1)), "rate": 0.25, "acc": 0.0,
				"pos": a.position, "r": float(p.r) * (1.0 + 0.1 * float(lv - 1)), "slow": float(p.slow), "col": col})
		"aura":
			emitters.append({"owner": a, "type": "aura", "t": 0.0, "dur": float(p.dur), "rate": 0.5, "acc": 0.0,
				"r": float(p.r), "dps": float(p.dps) * k * a.power, "fx": p.get("fx", {}), "col": col})
		"aura_heal":
			emitters.append({"owner": a, "type": "aura_heal", "t": 0.0, "dur": float(p.dur) * k, "rate": 0.5, "acc": 0.0,
				"r": float(p.r), "hp": float(p.hp), "qi": float(p.qi), "col": col})
		"seal":
			var t = nearest_target(aim, a.team, 300.0)
			if t == null:
				t = nearest_target(a.position, a.team, float(d.get("range", 700.0)))
			if t:
				var hit: Array = [t] if lv < 2 else _hostiles_in(a, t.position, float(p.r))
				for b in hit:
					b.silence_t = float(p.silence)
					if b.kind != "boss": b.stun_t = maxf(b.stun_t, float(p.stun))
					add_ring(b.position, 70.0, Color(0.9, 0.95, 0.7))
		"drain":
			var t2 = nearest_target(a.position, a.team, float(d.get("range", 500.0)))
			if t2:
				var got: float = t2.take_hit(float(p.dmg) * k * a.power, a.position, 60.0, {}, a)
				a.hp = minf(a.max_hp, a.hp + got)
				a.qi = minf(a.max_qi, a.qi + float(p.get("qi", 0.0)))
				add_beam(a.hit_center(), t2.hit_center(), 14.0, Color(0.6, 0.1, 0.2))
				if lv >= 2:
					for b in _hostiles_in(a, t2.position, 180.0):
						if b != t2:
							b.take_hit(float(p.dmg) * 0.5 * k * a.power, a.position, 40.0, {}, a)
		"summon":   # Soul Banner: wraiths fight beside you
			for i in int(p.get("n", 2)) + (1 if lv >= 2 else 0):
				spawn_summon(a, a.position + dir.rotated(0.6 * (i - 0.5)) * 90.0)
		"supreme":
			match String(a.get_meta("supreme", "palm")):
				"light":
					shoot(a, o, dir, 2600.0, 40.0, float(p.dmg) * k * a.power, Arts.Shape.NEEDLE, Color(1.0, 0.95, 0.7), 0.4, -1, {"pierce_def": 0.5}, 150.0)
					add_beam(o, o + dir * 900.0, 40.0, Color(1.0, 0.95, 0.7))
				"seal":
					strike(a, aim, 160.0, float(p.dmg) * 0.8 * k * a.power, Color(1.0, 0.85, 0.4), 0.4, {"stun": 1.2}, 300.0, false, "", a.element)
					add_ring(aim, 160.0, Color(1.0, 0.85, 0.4))
				_:
					strike(a, aim, 200.0, float(p.dmg) * k * a.power, Color(1.0, 0.9, 0.55), 0.35, {}, 420.0, false, "", a.element)
					add_ring(aim, 200.0, Color(1.0, 0.9, 0.55))
			shake(0.25, 10.0)

func add_ring(at: Vector2, r: float, col: Color) -> void:
	if headless:
		return
	fx.append({"type": "ring", "pos": at, "r": r, "col": col, "t": 0.0, "life": 0.45})

func add_beam(a_pt: Vector2, b_pt: Vector2, w: float, col: Color) -> void:
	if headless:
		return
	fx.append({"type": "beam", "a": a_pt, "b": b_pt, "w": w, "col": col, "t": 0.0, "life": 0.35})

func _step_emitters(dt: float) -> void:
	var keep: Array = []
	for e in emitters:
		var a: Actor = e.owner
		if not is_instance_valid(a) or not a.alive():
			continue
		e.t += dt
		e.acc += dt
		while e.acc >= e.rate:
			e.acc -= e.rate
			match e.type:
				"spiral":
					e.angle += 0.32
					for k in e.arms:
						var d := Vector2.RIGHT.rotated(e.angle + TAU * k / e.arms)
						shoot(a, a.hit_center(), d, 280.0, 14.0, 10.0, e.get("shape", Arts.Shape.DROP), e.get("col", Color(0.95, 0.15, 0.3)), 5.0, 1, {}, 40.0)
				"aura":   # M1b.2: damage around the owner (Blazing Sun, Calamity Miasma)
					for b in _hostiles_in(a, a.position, float(e.r)):
						b.take_hit(float(e.dps) * float(e.rate), a.position, 0.0, e.fx, a)
					add_ring(a.position, float(e.r), e.col)
				"aura_heal":   # Immortal Aura: you and allies regenerate
					for m in party:
						if m.alive() and m.position.distance_to(a.position) < float(e.r):
							m.hp = minf(m.max_hp, m.hp + m.max_hp * float(e.hp) * float(e.rate))
							m.qi = minf(m.max_qi, m.qi + float(e.qi) * float(e.rate))
					if int(e.t / e.rate) % 2 == 0:
						add_ring(a.position, float(e.r), e.col)
				"zone":   # Emperor's Domain: foes inside are slowed and take +15%
					for b in _hostiles_in(a, e.pos, float(e.r)):
						b.slow_t = maxf(b.slow_t, 0.4)
						b.vuln_t = maxf(b.vuln_t, 0.4)
					if int(e.t / e.rate) % 3 == 0:
						add_ring(e.pos, float(e.r), e.col)
				"storm":
					var start := a.hit_center() + Vector2(rng.randf_range(-160, 160), rng.randf_range(-140, 40))
					var tgt: Vector2 = e.aim + Vector2(rng.randf_range(-90, 90), rng.randf_range(-60, 60))
					var t = nearest_target(e.aim, a.team, 250.0)
					if t: tgt = t.hit_center()
					shoot(a, start, (tgt - start).normalized(), 1300.0, 14.0, 9.0 * a.power, Arts.Shape.SWORD, Color(0.8, 0.95, 1.0), 0.8, 1, {"homing": 1.0}, 30.0, 0.0, 0.0, _tr("metal"))
		if e.t < e.dur:
			keep.append(e)
	emitters = keep

# ------------------------------------------------------------------ domains (ink domain)
func add_domain(a: Actor, pos: Vector2, r: float, dur: float) -> void:
	var d := {"pos": pos, "r": r, "t": 0.0, "dur": dur, "team": a.team, "node": null}
	if not headless:
		var node := Sprite2D.new()
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		node.texture = ImageTexture.create_from_image(img)
		node.scale = Vector2(r * 2.0, r * 2.0 / 1.45) / 4.0
		node.position = pos
		node.z_index = -30
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/domain.gdshader")
		node.material = mat
		add_child(node)
		d.node = node
	domains.append(d)
	add_glyph(pos + Vector2(0, -120), "墨", Color(0.1, 0.1, 0.12))
	message.emit("Ink Mountain Domain: allies +20% damage and double Qi regeneration; enemies slowed, wards broken.", Color(0.85, 0.85, 0.9))

func _step_domains(dt: float) -> void:
	for a in actors:
		a.domain_buff = false
	var keep: Array = []
	for d in domains:
		d.t += dt
		for a in actors:
			if not a.alive():
				continue
			var off: Vector2 = a.position - d.pos
			if Vector2(off.x, off.y * 1.45).length() > d.r:
				continue
			if a.team == d.team:
				a.domain_buff = true
			else:
				a.slow_t = maxf(a.slow_t, 0.2)
				if a.warding():
					a.ward_held = false
					a.state = "idle"
		if d.node:
			var k: float = clampf(minf(d.t / 0.6, (d.dur - d.t) / 0.8), 0.0, 1.0)
			d.node.modulate.a = k
		if d.t < d.dur:
			keep.append(d)
		elif d.node:
			d.node.queue_free()
	domains = keep

# ------------------------------------------------------------------ hits
func bullet_hit(i: int, t: Actor) -> void:
	var m: Dictionary = bullets.meta[i]
	var fx_d: Dictionary = m.get("fx", {})
	var src = m.get("owner")
	var p: Vector2 = bullets.pos[i]
	var v: Vector2 = bullets.vel[i]
	var from := p - (v.normalized() * 40.0 if v.length_squared() > 1.0 else (t.position - p).normalized() * 40.0)
	var dealt := t.take_hit(bullets.dmg[i], from, m.get("knock", 50.0), fx_d, src)
	if dealt <= 0.0:
		return
	if m.get("telegraph", false) and t.hero:
		strike_hits += 1   # M1b.2c 1.3a: only hits that really dealt damage count (iframe/evade = 0)
	var tech_id: String = String(m.get("tech", ""))
	if tech_id != "" and t.hero:
		tech_hits[tech_id] = int(tech_hits.get(tech_id, 0)) + 1   # M1b.2c 1.3b (dodge tests)
	if src and is_instance_valid(src) and src is Actor:
		src.stats.dealt += dealt
		if src.team == 0:
			src.add_charge(dealt * 0.25)
			if src == player and t.team != 0:
				last_target = t
		if fx_d.has("lifesteal") and fx_d.lifesteal > 0.0:
			src.hp = minf(src.max_hp, src.hp + dealt * fx_d.lifesteal)
			add_text(src.hit_center() + Vector2(40, -70), "Reap +%d" % roundi(dealt * fx_d.lifesteal), Color(0.95, 0.4, 0.6), 18)
		if fx_d.has("heal_on_hit"): src.hp = minf(src.max_hp, src.hp + fx_d.heal_on_hit)
		if fx_d.has("qi_refund"): src.qi = minf(src.max_qi, src.qi + fx_d.qi_refund)
		# calligraphy combo: 5th and 9th consecutive basic hits stamp a glyph with bonus damage
		if m.get("basic", false) and src.team == 0 and t.alive():
			src.combo_n += 1
			src.combo_t = 2.5
			if src.combo_n == 5 or src.combo_n == 9:
				combo_glyphs += 1
				var mult := 3.0 if src.combo_n == 5 else 5.0
				add_glyph(t.hit_center() + Vector2(0, -20), "五" if src.combo_n == 5 else "九", Color(0.08, 0.07, 0.06))
				t.take_hit(bullets.dmg[i] * mult, src.position, 160.0, {}, src)
				if src.combo_n == 9:
					src.combo_n = 0
	if not headless:
		fx.append({"type": "spark", "pos": p, "t": 0.0, "life": 0.15, "col": bullets.col[i]})
	if m.get("child", false):
		return
	var team: int = bullets.team[i]
	if fx_d.has("explode"):
		bullets.spawn(p, Vector2.ZERO, fx_d.explode, bullets.dmg[i] * 0.6, team, Arts.Shape.ORB, bullets.col[i], 0.12, -1,
			{"fx": {"burn": fx_d.get("burn", 0.0)}, "owner": src, "child": true, "hit": {t: true}})
	if int(fx_d.get("chain", 0)) > 0:
		var hit := {t: true}
		var cur := t
		for c in int(fx_d.chain):
			var nxt = _nearest_other(cur.position, team, hit, 320.0)
			if nxt == null:
				break
			hit[nxt] = true
			var cfx := fx_d.duplicate()
			cfx.erase("chain")
			nxt.take_hit(bullets.dmg[i] * 0.6, cur.position, 30.0, cfx, src)
			if not headless:
				fx.append({"type": "arc", "a": cur.hit_center(), "b": nxt.hit_center(), "t": 0.0, "life": 0.15})
			cur = nxt
	if int(fx_d.get("split", 0)) > 0:
		for k in int(fx_d.split):
			var d := Vector2.RIGHT.rotated(TAU * k / fx_d.split + v.angle())
			bullets.spawn(p + d * 30.0, d * 600.0, bullets.radius[i] * 0.6, bullets.dmg[i] * 0.4, team, bullets.shape[i], bullets.col[i], 0.35, 1,
				{"fx": {}, "owner": src, "child": true, "hit": {t: true}, "knock": 20.0})
	if int(fx_d.get("bounce", 0)) > 0:
		var nb = _nearest_other(t.position, team, {t: true}, 450.0)
		if nb:
			var d2: Vector2 = (nb.hit_center() - t.hit_center()).normalized()
			var cfx2 := fx_d.duplicate()
			cfx2.bounce = int(fx_d.bounce) - 1
			bullets.spawn(t.hit_center() + d2 * (t.radius + 10.0), d2 * maxf(600.0, v.length()), bullets.radius[i], bullets.dmg[i] * 0.8, team,
				bullets.shape[i], bullets.col[i], 0.6, 1, {"fx": cfx2, "owner": src, "hit": {t: true}, "knock": 30.0})

func _nearest_other(from: Vector2, team: int, exclude: Dictionary, maxd: float):
	var best = null
	var bd := maxd * maxd
	for a in hostile_actors(team):
		if exclude.has(a):
			continue
		var d := from.distance_squared_to(a.position)
		if d < bd:
			bd = d
			best = a
	return best

func on_death(a: Actor) -> void:
	if a.team == 0:
		_on_party_fall(a)
		return
	var type: String = a.get_meta("type", "")
	kills_by_type[type] = int(kills_by_type.get(type, 0)) + 1
	var spar := bool((ENCOUNTERS.get(String(life_opts.get("encounter", "")), {}) as Dictionary).get("spar", false))
	if a.has_meta("npc") and not spar:   # M1b.2b: a defeated cultivator for the Spoils panel
		var rl: Array = a.get_meta("rl", [1, 10])
		defeated.append({"type": type, "name": a.fname, "realm": int(rl[0]), "layer": int(rl[1]), "realm_name": a.realm_name, "npc": a.get_meta("npc")})
	if type != "cub":
		message.emit(("%s yields." if spar and a.kind == "human" else "%s defeated.") % a.fname, Color(1, 0.85, 0.6))
	var at := a.position
	if spar:
		pass   # nothing is taken in a friendly fight
	elif a.has_meta("inventory"):
		# a cultivator drops exactly what they carried: their own manual, pouch, pills, talismans, herbs
		var inv: Dictionary = a.get_meta("inventory")
		if inv.has("manual"):
			var art: Dictionary = inv.manual
			_drop(at, {"kind": "manual", "icon": "manual_" + String(art.grade), "grade": art.grade, "art": art})
		if int(inv.get("stones", 0)) > 0:
			_drop(at, {"kind": "stones", "icon": "spirit_stone", "grade": "spirit", "count": int(inv.stones)})
		for it in inv.get("items", []):
			for k in int(it[1]):
				_drop(at, {"kind": "item", "icon": "vitality_pill" if String(it[0]).begins_with("pill") else "talisman", "grade": "spirit", "item": it[0]})
		if int(inv.get("herbs", 0)) > 0:
			_drop(at, {"kind": "herb", "icon": "spirit_herb", "grade": "spirit", "count": int(inv.herbs)})
		for gid in inv.get("gear", []):
			_drop(at, {"kind": "gear", "icon": gid, "grade": String(Gear.ITEMS[gid].grade), "id": gid})
	else:
		# beasts: cores and spirit stones (your choice for M1a.1)
		var bd: Dictionary = BEAST_DROPS.get(type, {"stones": 2, "core": 0.3})
		if int(bd.stones) > 0:
			_drop(at, {"kind": "stones", "icon": "spirit_stone", "grade": "spirit", "count": int(bd.stones)})
		if rng.randf() < float(bd.core):
			var king: bool = a.kind == "boss"
			_drop(at, {"kind": "core", "icon": "beast_core", "grade": "earth" if king else "spirit", "name": "%s Core" % a.fname})
		if a.kind == "boss" and rng.randf() < 0.3:   # M1b.1: kings may drop an earth-grade piece
			var gid2: String = Gear.EARTH_DROPS[rng.randi_range(0, Gear.EARTH_DROPS.size() - 1)]
			_drop(at, {"kind": "gear", "icon": gid2, "grade": "earth", "id": gid2})
		if bd.has("mat") and rng.randf() < float(bd.mat[1]):
			var mname: String = bd.mat[0]
			for k in int(bd.mat[2]):
				_drop(at, {"kind": "material", "icon": MAT_ICON.get(mname, "beast_core"), "grade": "earth" if a.kind == "boss" else "spirit", "name": mname, "count": 1})
		# M1b.3: every beast also leaves common hide and bone (body forging, stages 1–3); its own dice, so the
		# fight's rolls stay as they were
		if type != "cub":
			for mname in COMMON_MATS:
				for k in (4 if a.kind == "boss" else 1):
					if a.kind == "boss" or _common_rng.randf() < COMMON_CHANCE:
						_drop(at, {"kind": "material", "icon": MAT_ICON[mname], "grade": "mortal", "name": mname, "count": 1}, _common_rng)
	if a == boss:
		bullets.clear_team(1)
		emitters.clear()
		for x in actors:
			if x.kind == "swarm" and x.alive():
				x.hp = 0.0
				x._enter("dead")

## stones, core chance, material [name, chance, count] (materials sell at the market; kept for crafting later)
const BEAST_DROPS := {
	"cub": {"stones": 0, "core": 0.0},
	"wolf": {"stones": 3, "core": 0.35, "mat": ["Spirit Wolf Pelt", 0.3, 1]},
	"wolf_alpha": {"stones": 12, "core": 1.0, "mat": ["Spirit Wolf Pelt", 1.0, 1]},
	"wolf_king": {"stones": 300, "core": 1.0, "mat": ["Spirit Wolf Pelt", 1.0, 4]},
	"boar": {"stones": 5, "core": 0.4, "mat": ["Iron Tusk", 0.5, 1]},
	"ape": {"stones": 7, "core": 0.45, "mat": ["Spirit Ape Hide", 0.5, 1]},
	"serpent": {"stones": 8, "core": 0.45, "mat": ["Venom Sac", 0.5, 1]},
	"hawk": {"stones": 9, "core": 0.5, "mat": ["Thunder Feather", 0.55, 1]},
	"boar_king": {"stones": 200, "core": 1.0, "mat": ["Iron Tusk", 1.0, 4]},
	"ape_king": {"stones": 280, "core": 1.0, "mat": ["Spirit Ape Hide", 1.0, 4]},
	"serpent_queen": {"stones": 360, "core": 1.0, "mat": ["Venom Sac", 1.0, 4]},
	"hawk_lord": {"stones": 450, "core": 1.0, "mat": ["Thunder Feather", 1.0, 4]},
}
## Common materials from any beast (also sold in every market: WorldMap / Life.material_price).
const COMMON_MATS := ["Coarse Beast Hide", "Beast Bone"]
const COMMON_CHANCE := 0.5
var _common_rng := RandomNumberGenerator.new()
const MAT_ICON := {"Coarse Beast Hide": "mat_pelt", "Beast Bone": "mat_tusk", "Spirit Wolf Pelt": "mat_pelt", "Iron Tusk": "mat_tusk", "Spirit Ape Hide": "mat_hide", "Venom Sac": "mat_venom", "Thunder Feather": "mat_feather"}

## Hunting grounds (M1a.1): realm band, population mix, beast king. Beasts keep the ground's level (open world).
const GROUNDS := {
	"baishou": {"name": "Baishou Forest", "band": [1, 5], "hp": 0.9, "dmg": 1.25, "king": "wolf_king", "king_hp": 0.45, "king_dmg": 1.35,
		"pop": [["wolf", 60], ["boar", 20], ["hawk", 10], ["serpent", 10]], "tint": Color(1, 1, 1)},
	"hills": {"name": "Iron-Tusk Hills", "band": [4, 9], "hp": 1.0, "dmg": 1.3, "king": "boar_king", "king_hp": 1.0, "king_dmg": 2.2,
		"pop": [["boar", 55], ["wolf", 20], ["ape", 15], ["hawk", 10]], "tint": Color(1.04, 0.98, 0.9)},
	"ravine": {"name": "Rockfall Ravine", "band": [7, 12], "hp": 1.1, "dmg": 1.4, "king": "ape_king", "king_hp": 1.05, "king_dmg": 1.8,
		"pop": [["ape", 50], ["boar", 20], ["hawk", 15], ["serpent", 15]], "tint": Color(0.95, 0.94, 0.92)},
	"marsh": {"name": "Mistvenom Marsh", "band": [10, 15], "hp": 1.15, "dmg": 1.1, "king": "serpent_queen", "king_hp": 1.05, "king_dmg": 1.4,
		"pop": [["serpent", 55], ["ape", 15], ["hawk", 15], ["boar", 15]], "tint": Color(0.9, 1.0, 0.92)},
	"cliffs": {"name": "Thundercloud Cliffs", "band": [14, 17], "hp": 1.25, "dmg": 1.25, "king": "hawk_lord", "king_hp": 1.15, "king_dmg": 1.5,
		"pop": [["hawk", 50], ["ape", 25], ["serpent", 25]], "tint": Color(0.93, 0.95, 1.02)},
	# M1b: sect training grounds (QC 1–6, sect members only, no king): early hunts for Xuanji and Xuesha disciples
	"beast_garden": {"name": "Xuanji Beast Garden", "band": [1, 6], "hp": 0.75, "dmg": 1.0, "king": "", "king_hp": 1.0, "king_dmg": 1.0,
		"pop": [["boar", 45], ["hawk", 30], ["ape", 25]], "tint": Color(1, 1, 1), "members": "Xuanji Sect"},
	"blood_pens": {"name": "Xuesha Blood Pens", "band": [1, 6], "hp": 0.75, "dmg": 1.0, "king": "", "king_hp": 1.0, "king_dmg": 1.0,
		"pop": [["serpent", 45], ["wolf", 35], ["boar", 20]], "tint": Color(1, 1, 1), "members": "Xuesha Sect"},
}
var ground_band := [1, 5]
var hazards: Array = []   # poison puddles: {pos, r, t, life, dps, team, owner, delay, delay0, tick, kind}

func _drop(at: Vector2, l: Dictionary, dice: RandomNumberGenerator = null) -> void:
	if dice == null:
		dice = rng
	var pos := at + Vector2(dice.randf_range(-45, 45), dice.randf_range(-25, 25))
	# never leave loot on top of a rock or under a tree: slide it out past the prop's base
	for k in 3:
		var idx := prop_at(pos, 60.0)
		if idx < 0:
			break
		var pr: Dictionary = props[idx]
		var away: Vector2 = (pos - pr.pos).normalized() if pos != pr.pos else Vector2.DOWN
		pos = pr.pos + away * (pr.r + 75.0)
	l["pos"] = pos
	l["t"] = 0.0
	loot.append(l)

## Party member fell. The hero falling ends the fight: companions try to flee with you (design rule).
func _on_party_fall(a: Actor) -> void:
	if a.kind == "summon":
		return
	if not a.hero:
		message.emit("%s has fallen and is out of the fight." % a.fname, Color(1, 0.6, 0.5))
		if a == player:
			_set_controlled(hero)
		return
	var helpers := party.filter(func(m): return m.alive() and m != hero)
	if helpers.is_empty():
		message.emit("You have fallen.", Color(1, 0.4, 0.35))
		_finish("defeat")
		return
	var best := 0.0
	for h in helpers:
		best = maxf(best, flee_chance(h))
	if rng.randf() < best:
		message.emit("You fall — your companions carry you out (%d%% escape).\nBadly wounded: on hard lifespan this costs years of life." % roundi(best * 100), Color(0.9, 0.85, 0.6))
		_finish("rescued")
	else:
		message.emit("You fall — your companions fail to escape (%d%%).\nThe enemy will decide your fate: death, capture or robbery." % roundi(best * 100), Color(1, 0.45, 0.4))
		_finish("captured")

var spirit_stones := 0
var beast_cores: Array = []
var spirit_herbs := 0
var materials := {}
var gear_loot: Array = []

func _step_loot(dt: float) -> void:
	var keep: Array = []
	for l in loot:
		l.t += dt
		var d: float = l.pos.distance_to(player.position) if player else 1e9
		if d < 220.0 and player.alive() and l.t > 0.35:
			# loot flies to you
			l.pos = l.pos.move_toward(player.position, (500.0 + (220.0 - d) * 6.0) * dt)
			d = l.pos.distance_to(player.position)
		if d < 40.0 and player.alive():
			_pick(l)
		else:
			keep.append(l)
	loot = keep

## Everything still lying on the field is gathered when the fight is won.
func collect_all_loot() -> void:
	for l in loot:
		_pick(l)
	loot.clear()

func _pick(l: Dictionary) -> void:
	var col: Color = Affixes.GRADE_COL.get(l.grade, Color.WHITE)
	match l.kind:
		"manual":
			hero.manuals.append(l.art)
			message.emit("Obtained: %s\n%s" % [l.art.name, Affixes.describe(l.art.affixes, l.art.mastery)], col)
			add_text(player.hit_center() + Vector2(0, -120), l.art.name, col, 22)
		"stones":
			spirit_stones += int(l.count)
			message.emit("+%d spirit stones (total %d)" % [l.count, spirit_stones], Color(0.55, 0.75, 1.0))
		"herb":
			spirit_herbs += int(l.count)
			message.emit("+%d Spirit Herb (alchemy material, total %d)" % [l.count, spirit_herbs], col)
		"core":
			beast_cores.append(l.name)
			message.emit("Obtained: %s" % l.name, col)
		"gear":
			gear_loot.append(String(l.id))
			message.emit("Obtained: %s (equipment)" % Gear.item_name(String(l.id), hero.basic_spec.get("form", "sword") if hero else "sword"), col)
		"material":
			materials[l.name] = int(materials.get(l.name, 0)) + int(l.count)
			message.emit("Obtained: %s (material, %d)" % [l.name, materials[l.name]], col)
		"item":
			for it in hero.items:
				if it.id == l.item:
					it.count += 1
					message.emit("Obtained: %s (pouch)" % it.name, col)
					break

# ------------------------------------------------------------------ fx
func add_text(pos: Vector2, text: String, col: Color, size := 22) -> void:
	if headless:
		return
	Sound.word(text)
	fx.append({"type": "text", "pos": pos, "text": text, "col": col, "t": 0.0, "life": 0.9, "size": size})

func add_glyph(pos: Vector2, ch: String, col: Color) -> void:
	if headless:
		return
	fx.append({"type": "glyph", "pos": pos, "ch": ch, "col": col, "t": 0.0, "life": 1.1})

func add_death_puff(a: Actor) -> void:
	if headless:
		return
	Sound.play("death", -6.0)
	fx.append({"type": "puff", "pos": a.position + Vector2(0, -a.body_h * 0.3), "t": 0.0, "life": 0.6, "r": a.radius * 1.6})

func add_afterimage(a: Actor) -> void:
	if headless:
		return
	if a.rig and a.rig.v2:
		# ink afterimage: a snapshot of the posed figure that fades in the element colour
		var col: Color = Arts.ELEMENTS.get(a.element, Arts.ELEMENTS["none"]).col
		fx.append({"type": "ghost", "parts": a.snapshot(), "t": 0.0, "life": 0.3, "col": col})
		return
	fx.append({"type": "after", "pos": a.position, "t": 0.0, "life": 0.25, "h": a.body_h, "r": a.radius})

func add_dust(pos: Vector2, size := 1.0) -> void:
	if headless:
		return
	fx.append({"type": "dust", "pos": pos, "t": 0.0, "life": 0.45, "r": 26.0 * size,
		"seed": _fx_rng.randi()})

func _step_fx(dt: float) -> void:
	if headless:
		fx.clear()
		return
	var keep: Array = []
	for e in fx:
		e.t += dt
		if e.type == "text":
			e.pos.y -= 60.0 * dt
		if e.t < e.life:
			keep.append(e)
	fx = keep
	fx_layer.queue_redraw()


## Poison puddles on the ground (under the actors): a murky green pool that bubbles, then dries up.
## M1b.2c: hostile pools and their landing warning use the dark element warning palette (readable on pale ground).
class HazardLayer extends Node2D:
	var world
	func _process(_dt: float) -> void:
		queue_redraw()
	func _draw() -> void:
		for hz in world.hazards:
			var magma: bool = hz.get("kind", "") == "magma"
			var hostile: bool = int(hz.get("team", 0)) != 0
			if hz.delay > 0.0:
				# M1b.2c: the warning circle shows while the puddle is about to land (dark green / dark red)
				if hostile:
					var wc: Color = BulletSystem.warn_color("fire" if magma else "poison", Color(0.45, 0.9, 0.3))
					var wk: float = clampf(1.0 - hz.delay / maxf(0.01, float(hz.get("delay0", 1.0))), 0.0, 1.0)
					draw_circle(hz.pos, hz.r, Color(wc, lerpf(0.15, 0.45, wk)))
					draw_arc(hz.pos, hz.r, 0, TAU, 48, Color(wc.darkened(0.25), 1.0), 3.0)
					draw_arc(hz.pos, hz.r * wk, 0, TAU, 48, Color(wc.lightened(0.2), 0.7), 2.0)
				continue
			var life_k: float = clampf(hz.t / 0.25, 0, 1) * clampf((hz.life - hz.t) / 0.6, 0, 1)
			draw_set_transform(hz.pos, 0, Vector2(1, 0.5))
			var pc: Color = BulletSystem.warn_color("fire" if magma else "poison", Color(0.45, 0.9, 0.3))
			var c_out: Color = Color(pc, 0.42 * life_k) if hostile else (Color(0.55, 0.12, 0.02) if magma else Color(0.28, 0.55, 0.16)) * Color(1, 1, 1, 0.38 * life_k)
			var c_in: Color = Color(pc.lightened(0.12), 0.3 * life_k) if hostile else (Color(1.0, 0.45, 0.08) if magma else Color(0.42, 0.78, 0.22)) * Color(1, 1, 1, 0.32 * life_k)
			var c_bub: Color = Color(pc.lightened(0.35), 0.5 * life_k) if hostile else (Color(1.0, 0.8, 0.3) if magma else Color(0.7, 0.95, 0.45)) * Color(1, 1, 1, 0.5 * life_k)
			draw_circle(Vector2.ZERO, hz.r, c_out)
			draw_circle(Vector2.ZERO, hz.r * 0.72, c_in)
			if hostile:
				draw_arc(Vector2.ZERO, hz.r, 0, TAU, 48, Color(pc.darkened(0.25), life_k), 5.0)
			for k in 4:
				var ang: float = k * 1.7 + hz.t * 0.6
				var rr: float = 6.0 + 5.0 * absf(sin(hz.t * 3.0 + k))
				draw_circle(Vector2(cos(ang), sin(ang)) * hz.r * 0.45, rr, c_bub)
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

class FxLayer extends Node2D:
	var world
	var brush: Font

	var tex := {}
	var icons := {}

	func _ready() -> void:
		brush = load("res://fonts/MaShanZheng-Regular.ttf")
		for n in ["giant_sword", "lightning", "fireball"]:
			tex[n] = load("res://art/fx/%s.png" % n)
		tex["sword"] = load("res://art/fx/sword_rgba.png")

	## Falling objects for delayed strikes: shown during the final part of the telegraph.
	func _draw_drop(b: BulletSystem, i: int) -> void:
		var drop: String = b.meta[i].get("drop", "")
		if drop == "":
			return
		var d0: float = maxf(0.01, b.meta[i].get("delay0", 1.0))
		var k: float = clampf(1.0 - b.delay[i] / d0, 0, 1)   # 0 → 1 as it lands
		var p: Vector2 = b.pos[i]
		match drop:
			"sword":
				if k < 0.55: return
				var kk := (k - 0.55) / 0.45
				var t: Texture2D = tex.sword
				var ln := 120.0
				var c := Color(b.col[i], 0.5 + 0.5 * kk)
				draw_set_transform(p + Vector2(0, -260.0 * (1.0 - kk) - ln * 0.5), PI / 2, Vector2(ln / t.get_width(), 22.0 / t.get_height()))
				draw_texture(t, -Vector2(t.get_width(), t.get_height()) * 0.5, c)
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
			"fireball":
				if k < 0.35: return
				var kk2 := (k - 0.35) / 0.65
				var t2: Texture2D = tex.fireball
				var from := p + Vector2(-420, -560)
				var at := from.lerp(p + Vector2(0, -40), kk2)
				var sc := 0.7
				draw_set_transform(at, (p - from).angle() + PI, Vector2(sc, sc))
				draw_texture(t2, -Vector2(t2.get_width(), t2.get_height()) * 0.5)
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
			"giant_sword":
				var t3: Texture2D = tex.giant_sword
				var kk3 := k
				var at3 := p + Vector2(0, -620.0 * (1.0 - kk3 * kk3) - 230.0)
				var sc3 := 520.0 / t3.get_width()
				draw_set_transform(at3, PI / 2, Vector2(sc3, sc3))
				draw_texture(t3, -Vector2(t3.get_width(), t3.get_height()) * 0.5, Color(1, 1, 1, 0.4 + 0.6 * kk3))
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		var w = world
		for l in w.loot:
			var c: Color = Affixes.GRADE_COL.get(l.get("grade", "mortal"), Color.WHITE)
			var bob := sin(l.t * 3.0) * 6.0
			var ico: String = l.get("icon", "")
			# ground glow by grade, then the item's painted icon bobbing above it
			draw_set_transform(l.pos, 0, Vector2(1, 0.4))
			draw_circle(Vector2.ZERO, 30.0, Color(c, 0.35 + 0.1 * sin(l.t * 4.0)))
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
			if not icons.has(ico):
				icons[ico] = load("res://art/items/%s.png" % ico) if ResourceLoader.exists("res://art/items/%s.png" % ico) else null
			var it: Texture2D = icons[ico]
			if it:
				var sz := 64.0
				draw_texture_rect(it, Rect2(l.pos + Vector2(-sz / 2, -sz - 8 + bob), Vector2(sz, sz)), false)
			else:
				draw_rect(Rect2(l.pos + Vector2(-12, -34 + bob), Vector2(24, 28)), Color(0.9, 0.85, 0.7))
				draw_rect(Rect2(l.pos + Vector2(-12, -34 + bob), Vector2(24, 28)), c, false, 3.0)
		var b: BulletSystem = w.bullets
		for i in b.count:
			if b.delay[i] > 0.0 and b.meta[i].get("telegraph", false):
				_draw_drop(b, i)
				continue
			if b.delay[i] <= 0.0 and b.meta[i].get("telegraph", false) and not b.meta[i].get("bolt", false):
				var k: float = clampf(b.life[i] / 0.14, 0, 1)
				var wc: Color = b.meta[i].get("warn_col", Color(0, 0, 0, 0))
				draw_set_transform(b.pos[i], 0, Vector2(1, 0.7))
				if wc.a > 0.0:
					# M1b.2c: hostile impact: the dark element-coloured flash (a pale ring over a dark puddle read as a halo)
					draw_circle(Vector2.ZERO, b.radius[i], Color(wc, 0.4 * k))
					draw_arc(Vector2.ZERO, b.radius[i] * (1.15 - 0.15 * k), 0, TAU, 40, Color(wc.darkened(0.2), 0.9 * k), 5.0)
				else:
					draw_circle(Vector2.ZERO, b.radius[i], Color(b.col[i], 0.3 * k))
					draw_arc(Vector2.ZERO, b.radius[i] * (1.15 - 0.15 * k), 0, TAU, 40, Color(1, 1, 1, 0.8 * k), 5.0)
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
				continue
			if b.delay[i] <= 0.0 and b.meta[i].get("bolt", false):
				var x: float = b.pos[i].x
				var top: float = b.pos[i].y - 520.0
				var pts := PackedVector2Array()
				var r2 := RandomNumberGenerator.new()
				r2.seed = int(b.pos[i].x * 7.0 + b.pos[i].y)
				var y := top
				while y < b.pos[i].y:
					pts.append(Vector2(x + r2.randf_range(-22, 22), y))
					y += 70.0
				pts.append(b.pos[i])
				var lt: Texture2D = tex.lightning
				var hgt := b.pos[i].y - top
				draw_texture_rect(lt, Rect2(b.pos[i].x - hgt * 0.34, top, hgt * 0.68, hgt), false)
				draw_polyline(pts, Color(1, 1, 1, 0.85), 3.0)
				draw_circle(b.pos[i], b.radius[i], Color(b.col[i], 0.35))
		for e in w.fx:
			var a: float = 1.0 - e.t / e.life
			match e.type:
				"text":
					# readable on the painted ground: light letters with a dark edge
					var c: Color = e.col.lightened(0.6)
					var fs := int(e.size * 1.3)
					draw_string_outline(font, e.pos - Vector2(250, 0), e.text, HORIZONTAL_ALIGNMENT_CENTER, 500, fs, 9, Color(0.05, 0.03, 0.05, 0.9 * a))
					draw_string(font, e.pos - Vector2(250, 0), e.text, HORIZONTAL_ALIGNMENT_CENTER, 500, fs, Color(c, a))
				"spark":
					draw_circle(e.pos, 10.0 + 26.0 * (1.0 - a), Color(e.col, 0.5 * a))
				"arc":
					draw_line(e.a, e.b, Color(0.8, 0.8, 1.0, a), 4.0)
				"ring":
					var rr: float = e.r * (0.6 + 0.4 * (1.0 - a))
					draw_set_transform(e.pos, 0, Vector2(1, 0.5))
					draw_arc(Vector2.ZERO, rr, 0, TAU, 48, Color(e.col, 0.75 * a), 6.0)
					draw_circle(Vector2.ZERO, rr, Color(e.col, 0.12 * a))
					draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
				"beam":
					draw_line(e.a, e.b, Color(e.col, 0.35 * a), e.w * 1.6)
					draw_line(e.a, e.b, Color(e.col.lightened(0.5), 0.9 * a), e.w * 0.45)
				"puff":
					# ink dissolving into the air
					for k in 6:
						var ang: float = TAU * k / 6.0 + e.t * 2.0
						var off: Vector2 = Vector2(cos(ang), sin(ang) * 0.6) * e.r * (0.4 + e.t * 1.6)
						draw_circle(e.pos + off, e.r * 0.35 * a, Color(0.15, 0.15, 0.17, 0.35 * a))
				"after":
					draw_rect(Rect2(e.pos.x - e.r, e.pos.y - e.h, e.r * 2, e.h), Color(0.6, 0.85, 1.0, 0.22 * a))
				"ghost":
					var inv := get_global_transform().affine_inverse()
					var gc: Color = e.col.lerp(Color(0.15, 0.12, 0.1), 0.35)
					for pp in e.parts:
						draw_set_transform_matrix(inv * pp[1])
						draw_texture(pp[0], pp[2], Color(gc, 0.38 * a))
					draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
				"dust":
					var dr := RandomNumberGenerator.new()
					dr.seed = int(e.seed)
					var k5: float = clampf(e.t / e.life, 0, 1)
					for q in 5:
						var off: Vector2 = Vector2(dr.randf_range(-1.2, 1.2), dr.randf_range(-0.3, 0.2)) * e.r
						var rr: float = e.r * (0.35 + 0.6 * k5) * dr.randf_range(0.7, 1.2)
						draw_set_transform(e.pos + off + Vector2(0, -rr * 0.3 * k5), 0, Vector2(1.0, 0.55))
						draw_circle(Vector2.ZERO, rr, Color(0.55, 0.48, 0.38, 0.35 * (1.0 - k5)))
					draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
				"glyph":
					# gold brush smear behind a big ink character, stamped in then fading
					var k: float = clampf(e.t / 0.12, 0, 1)
					var sc: float = lerpf(1.8, 1.0, k)
					var size := int(150 * sc)
					var alpha: float = clampf((e.life - e.t) / 0.35, 0, 1)
					draw_set_transform(e.pos, -0.25, Vector2(1.0, 0.55))
					draw_rect(Rect2(-110, -40, 220, 80), Color(0.95, 0.75, 0.2, 0.55 * alpha))
					draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
					draw_string(brush, e.pos + Vector2(-size * 0.5, size * 0.35), e.ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(e.col, alpha))
