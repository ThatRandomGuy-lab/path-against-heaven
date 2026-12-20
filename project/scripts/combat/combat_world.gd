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
var _prop_set := "baishou"
var combo_glyphs := 0
var situational := "none"         # "friend": a friend happens to be nearby (prototype stand-in for the world sim)
var _friend_joined := false
var boss_ultimates := 0

const ENEMIES := {
	"wolf":       {"name": "Spirit Wolf", "realm": "Qi Condensation 6", "tier": 1.5, "rig": "wolf", "scale": 0.15, "kind": "beast", "hp": 70.0, "speed": 300.0, "radius": 34.0, "techs": ["bite", "pounce"], "range": 70.0, "dodge": 0.0, "level": 1.0},
	"wolf_alpha": {"name": "Wolf Alpha", "realm": "Qi Condensation 10", "tier": 1.75, "rig": "wolf", "scale": 0.20, "kind": "beast", "hp": 170.0, "speed": 320.0, "radius": 44.0, "techs": ["howl", "pounce", "bite"], "range": 80.0, "dodge": 0.0, "level": 1.2},
	"cub":        {"name": "Wolf Cub", "realm": "Qi Condensation 2", "tier": 1.0, "rig": "wolf", "scale": 0.085, "kind": "swarm", "hp": 16.0, "speed": 370.0, "radius": 20.0, "techs": ["nip"], "range": 40.0, "dodge": 0.0, "level": 0.6},
	"wolf_king":  {"name": "Silvermane Wolf King", "realm": "Foundation Peak · Beast King", "tier": 2.75, "rig": "wolf", "scale": 0.55, "kind": "boss", "hp": 5200.0, "speed": 250.0, "radius": 110.0, "techs": ["sweep", "stomp", "howl_wave", "summon_cubs"], "range": 200.0, "dodge": 0.0, "level": 2.0},
	"rogue":      {"name": "Rogue Disciple", "realm": "Qi Condensation 12", "tier": 1.75, "rig": "m_v2", "scale": 0.17, "kind": "human", "hp": 170.0, "speed": 290.0, "radius": 28.0, "element": "fire", "form": "sword", "techs": ["fan3"], "range": 360.0, "dodge": 0.35, "level": 1.0, "tint": Color(1.0, 0.72, 0.62)},
	"caster":     {"name": "Tide Adept", "realm": "Foundation Establishment 1", "tier": 2.0, "rig": "m_v2", "scale": 0.17, "kind": "human", "hp": 150.0, "speed": 270.0, "radius": 28.0, "element": "water", "form": "spell", "techs": ["mines", "ring8"], "range": 480.0, "dodge": 0.45, "level": 1.3, "tint": Color(0.7, 0.85, 1.1)},
	"elder":      {"name": "Rogue Elder", "realm": "Core Formation 1", "tier": 3.0, "rig": "m_v2", "scale": 0.25, "kind": "boss", "hp": 2600.0, "speed": 230.0, "radius": 40.0, "element": "blood", "form": "palm", "techs": ["slam", "ring12", "fan7"], "range": 420.0, "dodge": 0.0, "level": 3.0, "tint": Color(0.75, 0.45, 0.8)},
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
var trib_phase := -1                # tribulation: 0..2 lightning waves, 3 = shadow self
var trib_t := 0.0
var trib_next := 0.0

func setup(p_mode: String, opts: Dictionary = {}) -> void:
	mode = p_mode
	headless = opts.get("headless", false)
	rng.seed = int(opts.get("seed", 1))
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
	_add_companions(int(opts.get("companions", 0)) if mode != "stress" else 0)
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
	hero.setup(self, "m_v2", 0.17, 0)
	hero.radius = 26.0
	hero.max_hp = 420.0; hero.hp = 420.0
	var fe: bool = opts.get("realm", "fe") == "fe"
	hero.realm_tier = 2.0 if fe else 1.75
	hero.realm_name = "Foundation Establishment 1" if fe else "Qi Condensation 12"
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
		var ci: Dictionary = opts.get("combat_items", {})
		for it in hero.items:
			it.count = int(ci.get(it.id, 0))
		var mans: Array = opts.get("manuals", [])
		if mans.size() > 0:
			hero.manuals = mans.duplicate(true)
	hero.rebuild_basic()
	hero.use_frames("hero_sword", "sword")   # M0g painted-frame demo (sword form only)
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
		a.setup(self, "m_v2", 0.16, 0)
		a.radius = 26.0
		a.max_hp = 320.0; a.hp = 320.0
		a.realm_tier = hero.realm_tier
		a.realm_name = hero.realm_name
		a.element = d.element
		a.rig.tint = d.tint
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

func spawn_enemy(type: String, pos: Vector2, pack := -1) -> Actor:
	var d: Dictionary = ENEMIES[type]
	var a := Actor.new()
	a.fname = d.name
	a.realm_name = d.realm
	a.realm_tier = d.tier
	a.position = pos
	entities.add_child(a)
	a.setup(self, d.rig, d.scale, 1)
	a.home = pos
	a.kind = d.kind
	a.radius = d.radius
	a.max_hp = d.hp; a.hp = d.hp
	a.speed = d.speed
	a.level = d.level
	a.power = d.level
	if enemy_scale != 1.0 and mode != "stress":
		a.max_hp *= enemy_scale; a.hp = a.max_hp
		a.power *= lerpf(1.0, enemy_scale, 0.75)
	a.enemy_techs = d.techs.duplicate()
	a.set_meta("type", type)
	a.set_meta("pack", pack)
	if d.has("tint"):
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
	actors.append(a)
	var b := Brain2D.new(a, "swarm" if d.kind == "swarm" else "enemy", "aggressive" if d.kind in ["beast", "swarm"] else "balanced", rng.randi())
	b.pref_range = d.range
	b.dodge_chance = d.dodge
	brains[a] = b
	return a

## M1a.1: a cultivator carries real things, and drops exactly those (no random loot rolls).
const NPC_KIT := {
	"rogue": {"grade": "spirit", "stones": [15, 35], "items": [["pill_vitality", 1], ["tal_edge", 1]], "herbs": 0},
	"caster": {"grade": "earth", "stones": [25, 45], "items": [["pill_qi", 2], ["tal_bind", 1]], "herbs": 1},
	"rival": {"grade": "earth", "stones": [40, 70], "items": [["pill_vitality", 2], ["tal_meteor", 1]], "herbs": 0},
	"elder": {"grade": "heaven", "stones": [180, 260], "items": [["pill_vitality", 3], ["tal_meteor", 2], ["pill_qi", 2]], "herbs": 3},
}
func _make_inventory(type: String, d: Dictionary) -> Dictionary:
	var kit: Dictionary = NPC_KIT.get(type, {"grade": "mortal", "stones": [5, 15], "items": [], "herbs": 0})
	var grade: String = kit.grade
	var form: String = d.get("form", "sword")
	var art := {"form": form, "grade": grade, "affixes": Affixes.roll(grade, rng), "mastery": 5}
	art["name"] = Arts.manual_name(form, grade, d.get("element", "fire"))
	var st: Array = kit.stones
	return {"manual": art, "stones": rng.randi_range(int(st[0]), int(st[1])), "items": (kit.items as Array).duplicate(true), "herbs": int(kit.herbs)}

func _build_map(opts: Dictionary) -> void:
	title = "Hunt · Baishou Forest"
	zoom_target = 0.72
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
	_scatter_decals(110, 34, [])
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
	zoom_target = 1.15 if foe == "rival" else 0.95
	bounds = Rect2(0, 0, 2400, 1500)
	arena_center = Vector2(1200, 760)
	arena_radius = 640.0
	if not headless:
		_make_ground()
	for i in 6:
		var a := TAU * i / 6.0 + 0.5
		var kind := ("bamboo" if i % 2 == 0 else _tree()) if foe == "rival" else _rock()
		add_prop(kind, arena_center + Vector2(cos(a) * 980, sin(a) * 690))
	_scatter_decals(28, 12, [[arena_center, arena_radius * 0.45]])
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

## M1a tribulation: three waves of heavenly lightning, then the heart demon (your shadow self).
func _build_tribulation(opts: Dictionary) -> void:
	title = "Foundation Tribulation"
	zoom_target = 0.95
	bounds = Rect2(0, 0, 2400, 1500)
	arena_center = Vector2(1200, 760)
	arena_radius = 640.0
	if not headless:
		_make_ground()
	for i in 6:
		add_prop(_rock(), arena_center + Vector2(cos(TAU * i / 6.0 + 0.3) * 980, sin(TAU * i / 6.0 + 0.3) * 690))
	_make_hero(arena_center, opts)
	heaven = Actor.new()
	heaven.fname = "Heaven"
	heaven.visible = false
	heaven.position = arena_center + Vector2(0, -2000)
	entities.add_child(heaven)
	heaven.setup(self, "m_v2", 0.01, 1)
	heaven.power = float(opts.get("trib_power", 1.0))
	trib_phase = 0
	trib_t = 0.0
	trib_next = 1.2
	message.emit("Heavenly Tribulation descends. Endure three waves of lightning.", Color(0.85, 0.85, 1.0))

func _step_tribulation(dt: float) -> void:
	if trib_phase < 0 or trib_phase >= 3:
		return
	trib_t += dt
	trib_next -= dt
	var wave_len := 11.0
	if trib_next <= 0.0 and hero.alive():
		# one telegraphed bolt aimed at the cultivator (dodge it) + scattered bolts that deny ground; denser each wave.
		# Tuned so a typical player ends the three waves at roughly a third of their health.
		var n := 1 + trib_phase
		var dmg: float = hero.max_hp * 0.05 * float(life_opts.get("trib_dmg", 1.0))
		for k in n:
			var off := Vector2.ZERO
			if k > 0:
				off = Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(150.0, 420.0) * Vector2(1.0, 0.65)
			strike(heaven, hero.position + off, 90.0, dmg, Color(0.8, 0.85, 1.0), 0.8, {"stun": 0.25}, 140.0, true)
		trib_next = [1.2, 1.0, 0.8][trib_phase] * rng.randf_range(0.85, 1.15)
	if trib_t >= wave_len:
		trib_t = 0.0
		trib_phase += 1
		if trib_phase < 3:
			message.emit("Wave %d." % (trib_phase + 1), Color(0.85, 0.85, 1.0))
			shake(0.3, 10.0)
		else:
			_spawn_shadow()

func _spawn_shadow() -> void:
	var a := Actor.new()
	a.fname = "Heart Demon · " + hero.fname
	a.realm_name = hero.realm_name
	a.realm_tier = hero.realm_tier
	a.position = arena_center + Vector2(380, 0)
	entities.add_child(a)
	a.setup(self, "m_v2", 0.17, 1)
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
	message.emit("Your heart demon steps out of the lightning: yourself, without mercy.", Color(0.8, 0.6, 1.0))
	shake(0.4, 12.0)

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
	return ["ink_pine", "ink_broad", "ink_pine2", "ink_vine"][rng.randi_range(0, 3)]

func _rock() -> String:
	return ["rock1", "rock2", "ink_rock"][rng.randi_range(0, 2)]

func _near_path(p: Vector2, d: float) -> bool:
	for i in PATH.size() - 1:
		if Geometry2D.get_closest_point_to_segment(p, PATH[i], PATH[i + 1]).distance_to(p) < d:
			return true
	return false

const PATH := [Vector2(300, 1550), Vector2(900, 1450), Vector2(1500, 1350), Vector2(2100, 1500), Vector2(2700, 1450), Vector2(3200, 1100), Vector2(3550, 850)]

func _make_ground() -> void:
	var rect := ColorRect.new()
	rect.size = bounds.size
	rect.position = bounds.position
	rect.z_index = -50
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/ground.gdshader")
	mat.set_shader_parameter("detail_tex", load("res://art/ground/ink_earth.jpg"))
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
		for i in PATH.size() - 1:
			var a: Vector2 = PATH[i] / 8.0
			var b: Vector2 = PATH[i + 1] / 8.0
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

var _ink_mat: ShaderMaterial
func add_prop(name: String, pos: Vector2) -> void:
	var meta: Dictionary = _prop_meta().get(name, {})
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
		_ink_mat.shader = load("res://shaders/ink_prop.gdshader")
	var s := Sprite2D.new()
	s.texture = load("res://art/props/%s/%s.png" % [_prop_set, name])
	s.centered = false
	s.offset = -Vector2(meta.size[0] / 2.0, meta.size[1])
	s.position = pos
	s.material = _ink_mat
	if name.begins_with("tree") or name.begins_with("rock") or name == "bamboo":
		s.scale = Vector2.ONE * rng.randf_range(0.85, 1.1)
		s.flip_h = rng.randf() < 0.5
	if meta.get("decal", false):
		s.offset = -Vector2(meta.size[0] / 2.0, meta.size[1] / 2.0)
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
func _prop_meta() -> Dictionary:
	if _pm.is_empty():
		_pm = JSON.parse_string(FileAccess.get_file_as_string("res://art/props/%s/props.json" % _prop_set))
	return _pm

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
	for a in actors:
		a.step(dt)
	_check_situational()
	_step_domains(dt)
	_step_emitters(dt)
	bullets.step(dt)
	_step_loot(dt)
	_step_tribulation(dt)
	_step_fx(dt)
	if camera:
		var engaged := boss != null and boss.alive() and boss.aggro and mode == "map"
		var zt := 0.85 if engaged else zoom_target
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
	return {"fight": life_opts.get("fight", ""), "result": result, "kills": kills_by_type.duplicate(),
		"spirit_stones": spirit_stones, "cores": beast_cores.size(), "herbs": spirit_herbs,
		"manuals": hero.manuals.duplicate(true) if hero else [], "combat_items": items,
		"hp_frac": (hero.hp / hero.max_hp) if hero and hero.max_hp > 0.0 else 0.0, "elapsed": elapsed}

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
	if mode == "tribulation" and trib_phase < 3:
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
	p.want_divine = Input.is_action_just_pressed("divine")
	p.want_mystic = Input.is_action_just_pressed("mystic")
	p.want_move_art = Input.is_action_just_pressed("move_art")
	p.ward_held = Input.is_action_pressed("ward")
	p.want_swap = Input.is_action_just_pressed("swap")
	p.want_item = -1
	for i in 5:
		if Input.is_action_just_pressed("item%d" % (i + 1)):
			p.want_item = i

func _autocast() -> void:
	var p := player
	if p.busy() or p.want_tech >= 0 or p.want_divine or p.want_mystic or p.warding():
		return
	var t = nearest_target(p.position, 0, 900.0)
	if t == null:
		return
	var b: Brain2D = brains[p]
	for k in ["divine", "mystic", "t0", "t1", "t2"]:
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
	a.setup(self, "m_v2", 0.16, 0)
	a.radius = 26.0
	a.max_hp = 360.0; a.hp = 360.0
	a.realm_tier = hero.realm_tier
	a.realm_name = hero.realm_name
	a.element = "wind"
	a.rig.tint = Color(0.85, 1.05, 0.95)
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

func hud_target():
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
	return (1.3 if a.buff_t > 0.0 else 1.0) * (1.2 if a.domain_buff else 1.0)

func fire_basic(a: Actor, aim: Vector2) -> void:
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
	for i in n:
		var ang := 0.0 if n == 1 else -spread / 2.0 + spread * i / (n - 1)
		var d := dir.rotated(ang)
		var m := {"fx": s.fx, "owner": a, "knock": knock, "angle": d.angle(), "basic": true, "trail": a.element}
		m.merge(s.get("sprite_meta", {}))
		if m.has("aura"):
			m.erase("trail")   # the painted streak replaces the procedural puffs
		bullets.spawn(origin + d * (float(s.offset) + 10.0), d * float(s.speed), float(s.radius), float(s.dmg) * _buff(a),
			a.team, int(s.shape), _col(a.team, s.col), float(s.life), int(s.pierce), m)

func shoot(a: Actor, from: Vector2, dir: Vector2, speed: float, r: float, dmg: float, shp: int, c: Color, lf: float,
		prc := 1, fx := {}, knock := 50.0, dl := 0.0, trn := 0.0, extra := {}) -> void:
	var m := {"fx": fx, "owner": a, "knock": knock, "angle": dir.angle()}
	m.merge(extra)
	bullets.spawn(from, dir * speed, r, dmg * _buff(a), a.team, shp, _col(a.team, c), lf, prc, m, dl, trn)

func strike(a: Actor, at: Vector2, r: float, dmg: float, c: Color, dl: float, fx := {}, knock := 120.0, bolt := false, drop := "") -> void:
	bullets.spawn(at, Vector2.ZERO, r, dmg * _buff(a), a.team, Arts.Shape.ORB, _col(a.team, c), dl + 0.14, -1,
		{"fx": fx, "owner": a, "knock": knock, "telegraph": true, "delay0": dl, "bolt": bolt, "drop": drop}, dl)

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

func cast_tech(a: Actor, id: String, aim: Vector2) -> void:
	if id in ["slam", "stomp", "moon_spiral", "spiral", "howl_wave"]:
		shake(0.3, 12.0)
		add_dust(a.position, 2.2)
	var o := a.hit_center()
	var dir := (aim - o).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(a.facing, 0)
	var ec: Color = Arts.ELEMENTS[a.element].col
	var efx: Dictionary = a.basic_spec.get("fx", {})
	var L := a.level
	var el := a.element
	match id:
		# ---- divine arts ----
		"thunder":
			var pts := [aim, aim + Vector2(120, 0), aim + Vector2(-120, 0), aim + Vector2(0, 85), aim + Vector2(0, -85)]
			for i in pts.size():
				strike(a, pts[i], 95.0, 46.0 * a.power, Color(0.8, 0.85, 1.0), 0.35 + i * 0.09, {"stun": 0.4, "chain": 1}, 220.0, true)
			add_glyph(aim + Vector2(0, -60), "雷", Color(0.85, 0.9, 1.0))
		"sword_storm":
			strike(a, aim, 130.0, 40.0 * a.power, Color(0.6, 0.9, 1.0), 0.55, efx, 260.0, false, "giant_sword")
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
		"fan":
			_fan(a, dir, 7, 60.0, 900.0, 20.0, 11.0 * a.power, _sh(a), ec, 0.6, efx, 1, el, a.basic_spec.get("sprite_meta", {}))
		"sword_rain":
			for i in 10:
				var p := aim + Vector2(rng.randf_range(-150, 150), rng.randf_range(-100, 100))
				strike(a, p, 40.0, 16.0 * a.power, ec, 0.25 + i * 0.05, efx, 80.0, false, "sword")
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
		# ---- cultivators ----
		"fan3":
			_fan(a, dir, 3, 30.0, 520.0, 18.0, 10.0 * L, _sh(a), ec, 1.3, efx, 1, el, a.basic_spec.get("sprite_meta", {}))
		"ring8":
			for i in 3:
				shoot(a, o, dir.rotated((i - 1) * 0.12), 330.0 + i * 50.0, 18.0, 9.0 * L, _sh(a), ec, 2.2, 1, efx, 60.0, i * 0.12, 0.0, _tr(el))
		"mines":
			for i in 3:
				var p := aim + Vector2(rng.randf_range(-130, 130), rng.randf_range(-90, 90))
				strike(a, p, 70.0, 11.0 * L, ec, 0.9 + i * 0.15, {"slow": 1.5}, 80.0)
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
			strike(a, aim, 150.0, 35.0, Color(0.9, 0.2, 0.35), 0.85, {}, 300.0)
		"stomp":
			strike(a, a.position, 300.0, 40.0 * L * 0.5, Color(0.85, 0.85, 1.0), 0.75, {"stun": 0.6}, 420.0)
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
	add_text(s.hit_center() + Vector2(0, -60), "Spirit wolf answers!", Color(0.7, 0.95, 1.0), 22)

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
	message.emit("Ink Mountain Domain: allies +20% damage and double qi regeneration; enemies slowed, wards broken.", Color(0.85, 0.85, 0.9))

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
	if type != "cub":
		message.emit("%s defeated." % a.fname, Color(1, 0.85, 0.6))
	var at := a.position
	if a.has_meta("inventory"):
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
	else:
		# beasts: cores and spirit stones (your choice for M1a.1)
		var bd: Dictionary = BEAST_DROPS.get(type, {"stones": 2, "core": 0.3})
		if int(bd.stones) > 0:
			_drop(at, {"kind": "stones", "icon": "spirit_stone", "grade": "spirit", "count": int(bd.stones)})
		if rng.randf() < float(bd.core):
			var king: bool = a.kind == "boss"
			_drop(at, {"kind": "core", "icon": "beast_core", "grade": "earth" if king else "spirit", "name": "%s Core" % a.fname})
	if a == boss:
		bullets.clear_team(1)
		emitters.clear()
		for x in actors:
			if x.kind == "swarm" and x.alive():
				x.hp = 0.0
				x._enter("dead")

const BEAST_DROPS := {
	"cub": {"stones": 0, "core": 0.0}, "wolf": {"stones": 3, "core": 0.35}, "wolf_alpha": {"stones": 12, "core": 1.0},
	"wolf_king": {"stones": 300, "core": 1.0},
}

func _drop(at: Vector2, l: Dictionary) -> void:
	var pos := at + Vector2(rng.randf_range(-45, 45), rng.randf_range(-25, 25))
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
		"item":
			for it in hero.items:
				if it.id == l.item:
					it.count += 1
					message.emit("Obtained: %s (quick slot)" % it.name, col)
					break

# ------------------------------------------------------------------ fx
func add_text(pos: Vector2, text: String, col: Color, size := 22) -> void:
	if headless:
		return
	fx.append({"type": "text", "pos": pos, "text": text, "col": col, "t": 0.0, "life": 0.9, "size": size})

func add_glyph(pos: Vector2, ch: String, col: Color) -> void:
	if headless:
		return
	fx.append({"type": "glyph", "pos": pos, "ch": ch, "col": col, "t": 0.0, "life": 1.1})

func add_death_puff(a: Actor) -> void:
	if headless:
		return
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
				draw_set_transform(b.pos[i], 0, Vector2(1, 0.7))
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
					# readable on the pale ground: light paper outline, light colours pushed darker
					var c: Color = e.col
					if c.get_luminance() > 0.55:
						c = c.darkened(0.55)
					draw_string_outline(font, e.pos - Vector2(200, 0), e.text, HORIZONTAL_ALIGNMENT_CENTER, 400, e.size, 5, Color(0.97, 0.95, 0.9, 0.9 * a))
					draw_string(font, e.pos - Vector2(200, 0), e.text, HORIZONTAL_ALIGNMENT_CENTER, 400, e.size, Color(c, a))
				"spark":
					draw_circle(e.pos, 10.0 + 26.0 * (1.0 - a), Color(e.col, 0.5 * a))
				"arc":
					draw_line(e.a, e.b, Color(0.8, 0.8, 1.0, a), 4.0)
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
