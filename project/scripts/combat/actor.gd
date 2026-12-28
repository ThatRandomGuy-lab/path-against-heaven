class_name Actor
extends Node2D
## Top-down combatant (hero, companion, NPC cultivator, beast, boss, swarm minion, summon).
## Logic runs in step(dt) only. Position = feet on the ground plane; figures face left/right (ToI style).
## Controllers (keyboard+mouse or Brain2D) write the intent fields before each step.

var world                       # CombatWorld
var rig: CutoutRig
var fname := "Actor"
var realm_name := "Qi Condensation, 5th Layer"
var realm_tier := 1.5           # QC=1, FE=2, CF=3, NS=4; +0.25 per minor stage
var team := 0
var kind := "human"             # human | beast | boss | swarm | summon
var hero := false               # the protagonist
var radius := 30.0
var body_h := 150.0
var level := 1.0
var armor := 0.0              # M1a.1: flat damage reduction (iron-hide boar)
var fly_h := 0.0              # flight height in screen px (thunder hawk): raises the hit centre
var enraged := false
var ghost := false              # summons draw translucent
var life_t := -1.0              # summons expire

# --- stats ---
var max_hp := 300.0
var hp := 300.0
var max_qi := 100.0
var qi := 100.0
var qi_regen := 7.0
var gear_crit := 0.0             # M1b.1: crit chance from equipment
var max_stamina := 3.0
var stamina := 3.0
var stamina_regen := 0.9
var max_ds := 30.0
var ds := 30.0
var ds_regen := 2.0
var speed := 330.0
var power := 1.0
var divine_charge := 0.0        # 0..100, fills from damage dealt and taken

# --- build ---
var element := "fire"
var loadouts: Array = []        # [{basic, techs[3], divine, mystic, move, auto{}}]
var loadout_idx := 0
var arts := {}                 # the hero: {art: practice}, for its mastery (ArtBook)
var art_casts := {}            # what was used in this fight
var art_step := 0              # while an art is cast: its mastery, and the damage that goes with it
var art_k := 1.0
var manuals: Array = []
var enemy_techs: Array = []
var items: Array = []           # [{id, name, short, count}]
var basic_spec := {}
var cds := {}
var basic_cd := 0.0
var swap_cd := 0.0
var item_cd := 0.0
var basic_hits := 0
# --- M0g animation context (visual only; never read by gameplay) ---
var chain_idx := 0          # which motion of the 3-hit chain the last basic used
var atk_t0 := -10.0         # clock at the last basic attack
var atk_move := ""          # its move name (keeps playing its follow-through after the state ends)
var item_anim := ""         # one-arm overlay move for quick items
var item_anim_t := 0.0
var hit_back := false       # last hit came from behind
var blinked := false        # last movement art was a blink
var _ghost_t := 0.0
# --- painted frames (M0g demo: hero, sword form) ---
var frameset := {}            # frames.json of the set in use ({} = cut-out rig only)
var frameset_dir := ""
var frame_form := ""          # the basic form the painted set was drawn for
var _frame_tex := {}          # "clip_NN" -> Texture2D (lazy)
var frame_spr: Sprite2D = null

## Use a painted frame set (art/frames/<set>/) for the clips it contains, while the basic form matches.
func use_frames(set_name: String, form: String) -> void:
	var dir := "res://art/frames/%s/" % set_name
	if not FileAccess.file_exists(dir + "frames.json"):
		return
	frameset = JSON.parse_string(FileAccess.get_file_as_string(dir + "frames.json"))
	frameset_dir = dir
	frame_form = form
	if frame_spr == null:
		frame_spr = Sprite2D.new()
		frame_spr.centered = false
		add_child(frame_spr)
		move_child(frame_spr, 0)   # behind the rig: the live blade overlay draws on top
		frame_spr.visible = false

func _frame_for(mv: String, t: float) -> Texture2D:
	if frameset.is_empty() or String(basic_spec.get("form", "")) != frame_form:
		return null
	var clips: Dictionary = frameset.get("clips", {})
	if not clips.has(mv):
		return null
	var c: Dictionary = clips[mv]
	var n: int = int(c["n"])
	var loop_len: float = float(c.get("loop", 0.0))
	var idx: int
	if loop_len > 0.0:
		idx = int(fposmod(t, loop_len) / loop_len * n) % n
	else:
		idx = mini(int(t * float(frameset.get("fps", 12.0))), n - 1)
	var key := "%s_%02d" % [mv, idx]
	if not _frame_tex.has(key):
		var path := frameset_dir + key + ".png"
		_frame_tex[key] = load(path) if ResourceLoader.exists(path) else null
	return _frame_tex[key]
var arc: Node2D = null       # swing-arc drawer (child after the rig, so it draws on top)
# --- M1a animation polish (visual only) ---
var _paint_a := 0.0          # painted-frame dissolve 0..1
var _turn_t := 0.0           # flip-turn progress timer
var _last_facing := -1
var _lean_t := 0.0           # run start lean
var _skid_t := 0.0           # run stop skid
var _prev_state := ""
var _run_phase := 0.0        # leg cycle time, advanced by actual movement speed
var hurt_heavy := false
var hurt_t0 := -10.0
var combo_n := 0
var combo_t := 0.0
var command := "focus"          # companions: focus | guard | fallback

# --- intents ---
var move := Vector2.ZERO
var aim := Vector2.ZERO
var want_basic := false
var want_tech := -1             # 0 RMB, 1 Q, 2 E
var want_divine := false
var want_mystic := false
var want_move_art := false
var ward_held := false
var want_item := -1
var want_swap := false
var want_enemy_tech := ""

# --- state ---
var state := "idle"
var state_t := 0.0
var state_dur := 0.0
var clock := 0.0
var facing := -1
var vel := Vector2.ZERO
var _cast_id := ""
var _cast_aim := Vector2.ZERO
var _cast_done := false
var aggro := false
var home := Vector2.ZERO
var ward_t := 0.0               # seconds since the ward was raised
var _dt := 1.0 / 60.0

# --- statuses ---
var iframes := 0.0
var stun_t := 0.0
var slow_t := 0.0
var root_t := 0.0
var burn_t := 0.0
var burn_dps := 0.0
var poison_t := 0.0
var chill := 0
# M1b.2: new element states and talent effects
var poison_stacks := 0
var confuse_t := 0.0
var blind_t := 0.0
var timeslow_t := 0.0
var fear_t := 0.0
var vuln_t := 0.0             # takes +15% damage (Qi Sight, Emperor's Domain)
var weak_t := 0.0             # deals −15% damage (Tyrant's Roar)
var silence_t := 0.0          # cannot use techniques (Dao Seal)
var impure := false           # demonic, puppet, undead foes (Light deals more)
var talent := {}              # hero only: mods from physique/bone/eye (hero_stats.mods)
var tbuf := {}                # talent buffs: key -> [value, time left]
var crit_dmg := 0.8           # crit multiplier bonus (1 + this)
var kill_stacks := 0
var revived := false
var qi_cost_mult := 1.0
var cd_mult := 1.0
var soul_mult := 1.0
var hp_regen := 0.0           # fraction of max HP per second
var talent_skills: Array = [] # [[tech id, level] x3]: V physique, B bone, N eye
var aura_col := Color(0, 0, 0, 0)
var want_talent := -1
var rage := 0.0               # Tyrant Body: fills from damage taken
var rage_hits := 0
var last_stand_used := false  # Sword Bone
var _aura_t := 0.0
var freeze_t := 0.0
var armor_break_t := 0.0
var stun_build := 0.0
var shield := 0.0
var shield_t := 0.0
var heal_left := 0.0
var buff_t := 0.0
var domain_buff := false
var flash_t := 0.0
var super_armor := false
var _dot_tick := 0.0

# --- flying swords ---
var swords: Array = []

var stats := {"dealt": 0.0, "taken": 0.0, "dodges": 0, "casts": 0, "kills": 0, "neutralized": 0, "items": 0}

## `body` = BodyShape sliders (looks only: the hit point stays where the painted body has it).
func setup(p_world, rig_name: String, rig_scale: float, p_team: int, body := {}, style := "", outfit := "") -> void:
	world = p_world
	team = p_team
	rig = CutoutRig.new()
	add_child(rig)
	rig.load_rig(rig_name, rig_scale, body, style, outfit)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # circling swords are drawn at a tenth of their size
	body_h = rig.foot_offset * 1.9 / BodyShape.height(body)
	if rig.v2:
		arc = SwingArc.new()
		arc.actor = self
		add_child(arc)
	home = position

var look := {}   # Looks: figure, robe and hair colours ({} for beasts)

func set_look(p_look: Dictionary) -> void:
	look = p_look
	if not look.is_empty():
		rig.apply_look(look)

func set_sword_count(n: int) -> void:
	swords.clear()
	for i in n:
		swords.append({"angle": TAU * i / maxf(1, n), "out": 0.0})

func loadout() -> Dictionary:
	return loadouts[loadout_idx] if loadouts.size() > 0 else {}

func alive() -> bool:
	return state != "dead"

func disabled() -> bool:
	return stun_t > 0.0 or freeze_t > 0.0

func hit_center() -> Vector2:
	return position + Vector2(0, -body_h * 0.42 - fly_h)

func busy() -> bool:
	return state in ["cast", "ult", "dash", "hit", "stun", "dead"]

func warding() -> bool:
	return state == "ward"

func rebuild_basic() -> void:
	var lo := loadout()
	var art: Dictionary = lo.get("basic", {"form": "spell", "affixes": [], "mastery": 5})
	basic_spec = Arts.basic_spec(art.get("form", "spell"), element, art, power)
	# M1b.2 talents: Calamity Poison hits poison; Hawk-Spirit Eye reaches further
	if float(talent.get("hit_poison", 0.0)) > 0.0:
		basic_spec.fx["poison"] = 3.0
		basic_spec.fx["poison_stack"] = 1
	if float(talent.get("range", 0.0)) > 0.0:
		basic_spec["life"] = float(basic_spec.life) * (1.0 + float(talent.range))
	# M1b.2b: five-element combos and talent passives on the basic attack
	var combos: Array = talent.get("combos", [])
	if combos.has("metal_water") and element == "water" and int(basic_spec.pierce) > 0:
		basic_spec["pierce"] = int(basic_spec.pierce) + 1
	if combos.has("water_wood") and basic_spec.fx.has("heal_on_hit"):
		basic_spec.fx["heal_on_hit"] = float(basic_spec.fx.heal_on_hit) * 2.0
	if String(talent.get("physique", "")) == "fiend_body":
		basic_spec.fx["lifesteal"] = float(basic_spec.fx.get("lifesteal", 0.0)) + 0.05
	if rig and rig.v2:
		var sm: Dictionary = basic_spec.get("sprite_meta", {})
		rig.set_weapon(String(sm.get("sprite", "")), String(basic_spec.form))

func auto_on(key: String) -> bool:
	return bool(loadout().get("auto", {}).get(key, false))

## id for a slot key: t0/t1/t2, divine, mystic, move
func slot_tech(key: String) -> String:
	var lo := loadout()
	if key.begins_with("t") and key.length() == 2:
		var t: Array = lo.get("techs", [])
		var i := int(key.substr(1))
		return t[i] if i < t.size() else ""
	return lo.get(key, "")

func mystic_unlocked() -> bool:
	return realm_tier >= 2.0

func tech_ready(id: String) -> bool:
	var d := Arts.tech(id)
	if d.is_empty():
		return false
	if silence_t > 0.0 and d.slot != "move":
		return false
	if d.slot == "divine":
		return divine_charge >= 100.0
	if d.slot == "mystic" and not mystic_unlocked():
		return false
	if id == "swords" and (swords.is_empty() or swords.all(func(s): return s.out > 0.0)):
		return false
	return cds.get(id, 0.0) <= 0.0 and qi >= d.get("qi", 0) * qi_cost_mult and ds >= d.get("ds", 0)

## Active talent buff value (0 when not active).
func tb(k: String) -> float:
	return float(tbuf[k][0]) if tbuf.has(k) else 0.0

func add_tbuf(k: String, v: float, dur: float) -> void:
	tbuf[k] = [v, dur]

func add_charge(v: float) -> void:
	divine_charge = minf(100.0, divine_charge + v)

# ------------------------------------------------------------------ step
func step(dt: float) -> void:
	_dt = dt
	clock += dt
	state_t += dt
	if life_t > 0.0:
		life_t -= dt
		if life_t <= 0.0 and alive():
			world.add_text(hit_center(), "fades", Color(0.7, 0.9, 1, 0.8), 16)
			_die()
	_tick(dt)
	if state == "dead":
		if rig.v2:
			rig.animate({"move": "death", "t": state_t, "facing": facing}, dt)
			if frame_spr and frame_spr.visible:
				_show_frame("death", state_t)
		else:
			rig.pose("dead", clock, state_t)
		# dissolve: fall, then fade out and leave the field (no bodies left on screen)
		var k := clampf((state_t - 0.55) / 0.5, 0.0, 1.0)
		modulate.a = 1.0 - k
		if k >= 1.0 and visible:
			visible = false
			world.add_death_puff(self)
		queue_redraw()
		return
	if disabled():
		if state != "stun":
			_enter("stun")
	elif state == "stun":
		_enter("idle")
	if state == "dash":
		_ghost_t -= dt
		if _ghost_t <= 0.0:
			_ghost_t = 0.05
			world.add_afterimage(self)
	if state_dur > 0.0 and state_t >= state_dur:
		if state == "dash":
			world.add_dust(position, 1.0)
		_enter("idle")
		super_armor = false
	if not disabled():
		_intents()
		_casting()
	_move(dt)
	_tick_swords(dt)
	_view()

func _enter(s: String, dur := 0.0) -> void:
	if hero and state == "cast" and not s in ["cast", "ult"] and not _cast_done and _cast_id != "":   # broken off before it was released: Qi comes back, ready again soon
		_cast_done = true
		var cd: Dictionary = Arts.tech(_cast_id)
		qi = minf(max_qi, qi + float(cd.get("qi", 0)) * qi_cost_mult)
		if cds.has(_cast_id):
			cds[_cast_id] = minf(cds[_cast_id], 1.0)
	state = s
	state_t = 0.0
	state_dur = dur

func _tick(dt: float) -> void:
	var qr := qi_regen * (2.0 if domain_buff else 1.0)
	if not warding():
		qi = minf(max_qi, qi + qr * dt)
	ds = minf(max_ds, ds + ds_regen * dt)
	stamina = minf(max_stamina, stamina + stamina_regen * dt)
	var cd_rate := (0.5 if timeslow_t > 0.0 else 1.0) * (1.0 + tb("cd_rate")) * (1.15 if hero and element == "time" else 1.0)
	for k in cds.keys():
		cds[k] = maxf(0.0, cds[k] - dt * cd_rate)
	basic_cd = maxf(0.0, basic_cd - dt)
	swap_cd = maxf(0.0, swap_cd - dt)
	item_cd = maxf(0.0, item_cd - dt)
	combo_t = maxf(0.0, combo_t - dt)
	if combo_t <= 0.0:
		combo_n = 0
	for v in ["iframes", "stun_t", "slow_t", "root_t", "burn_t", "poison_t", "freeze_t", "armor_break_t", "shield_t", "buff_t", "flash_t",
			"confuse_t", "blind_t", "timeslow_t", "fear_t", "vuln_t", "weak_t", "silence_t"]:
		set(v, maxf(0.0, get(v) - dt))
	if poison_t <= 0.0:
		poison_stacks = 0
	for k in tbuf.keys():
		tbuf[k][1] = float(tbuf[k][1]) - dt
		if float(tbuf[k][1]) <= 0.0:
			tbuf.erase(k)
	if shield_t <= 0.0:
		shield = 0.0
	stun_build = maxf(0.0, stun_build - dt * 0.1)
	if hero and alive():
		_aura_t -= dt
		var ph := String(talent.get("physique", ""))
		if _aura_t <= 0.0 and ph in ["nine_yang", "nine_yin"]:
			_aura_t = 1.0   # Nine Yang heat / Nine Yin chill around you
			for f in world.hostile_actors(team):
				if f.alive() and f.position.distance_to(position) < 150.0:
					f.take_hit(4.0 * power, position, 0.0, {"burn": 3.0} if ph == "nine_yang" else {"slow": 1.0, "chill": 1}, self)
	if hp_regen < 0.0 and alive():   # DESIGN/32: poison that weakens but does not kill
		hp = maxf(minf(hp, max_hp * 0.05), hp + max_hp * hp_regen * dt)
	if hp_regen > 0.0 and alive() and hp < max_hp:
		hp = minf(max_hp, hp + max_hp * hp_regen * dt)
	if heal_left > 0.0:
		var h := minf(heal_left, 40.0 * dt)
		heal_left -= h
		hp = minf(max_hp, hp + h)
	_dot_tick += dt
	if _dot_tick >= 0.5:
		_dot_tick -= 0.5
		var dot := 0.0
		if burn_t > 0.0: dot += burn_dps * 0.5
		if poison_t > 0.0: dot += 3.0 * 0.5 * maxf(1.0, float(poison_stacks)) * (1.0 - clampf(float(talent.get("poison_res", 0.0)), 0.0, 1.0))
		if dot > 0.0 and alive():
			hp -= dot
			stats.taken += dot
			world.add_text(hit_center() + Vector2(0, -40), "-%d" % roundi(dot), Color(1, 0.6, 0.2) if burn_t > 0.0 else Color(0.5, 1, 0.4), 18)
			if hp <= 0.0:
				_die()

func _intents() -> void:
	if want_swap and swap_cd <= 0.0 and loadouts.size() > 1:
		loadout_idx = (loadout_idx + 1) % loadouts.size()
		swap_cd = 3.0
		rebuild_basic()
		world.add_text(hit_center() + Vector2(0, -90), "Set %d" % (loadout_idx + 1), Color(0.95, 0.85, 0.5), 24)
	if state in ["hit", "dead"]:
		return
	if want_item >= 0 and item_cd <= 0.0:
		_use_item(want_item)
	# ward (hold Shift): absorbs hits, drains qi, perfect timing neutralizes
	if ward_held and qi > 1.0 and state in ["idle", "run", "attack", "ward"]:
		if state != "ward":
			_enter("ward")
			ward_t = 0.0
		ward_t += _dt
		qi = maxf(0.0, qi - 12.0 * _dt)
		return
	elif state == "ward":
		_enter("idle")
	if want_move_art and stamina >= 1.0 and state not in ["dash", "ult"]:
		_movement_art()
		return
	if busy():
		return
	if want_divine and tech_ready(slot_tech("divine")):
		divine_charge = 0.0
		_start_cast(slot_tech("divine"), "ult")
		return
	if want_mystic and tech_ready(slot_tech("mystic")):
		_start_cast(slot_tech("mystic"), "cast")
		return
	if want_tech >= 0:
		var id := slot_tech("t%d" % want_tech)
		if tech_ready(id):
			_start_cast(id, "cast")
			return
	if want_talent >= 0 and want_talent < talent_skills.size():
		var tid := String(talent_skills[want_talent][0])
		if tid != "" and tech_ready(tid) and String(Arts.tech(tid).get("kind", "")) != "passive":
			_start_cast(tid, "cast")
			return
	if want_enemy_tech != "" and tech_ready(want_enemy_tech):
		_start_cast(want_enemy_tech, "cast")
		return
	if want_basic and basic_cd <= 0.0 and not basic_spec.is_empty():
		_fire_basic()

func _use_item(i: int) -> void:
	if i >= items.size() or items[i].count <= 0:
		return
	var it: Dictionary = items[i]
	it.count -= 1
	item_cd = 1.0
	stats.items += 1
	match it.id:
		"pill_vitality": heal_left += max_hp * 0.3
		"pill_qi": qi = minf(max_qi, qi + 60.0)
		"tal_edge": buff_t = 8.0
		"tal_bind":
			for a in world.hostile_actors(team):
				if a.position.distance_to(position) < 320.0 and a.kind != "boss":
					a.root_t = 2.5
		"tal_meteor": world.strike(self, aim, 140.0, 60.0 * power, Color(1, 0.75, 0.3), 0.8, {"burn": 4.0}, 300.0, false, "fireball")
	world.add_text(hit_center() + Vector2(0, -100), it.name, Color(0.9, 1, 0.8), 20)
	if not world.headless:
		Sound.play("pill" if String(it.id).begins_with("pill") else "seal")
	item_anim = "item_pill" if String(it.id).begins_with("pill") else "item_talisman"
	item_anim_t = 0.0

func _movement_art() -> void:
	var id: String = loadout().get("move", "cloud_step")
	stamina -= 1.0
	stats.dodges += 1
	if not world.headless:
		Sound.play("dodge", -4.0 if hero else -12.0)
	var dir := move.normalized() if move.length() > 0.1 else (aim - position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(facing, 0)
	var space := hero and element == "space"
	blinked = (id == "blink" and qi >= 6) or space
	if hero and element == "illusion":   # a mirror image: nearby foes lose track of you
		for f in world.hostile_actors(team):
			if f.position.distance_to(position) < 300.0 and f.kind != "boss":
				f.confuse_t = maxf(f.confuse_t, 1.0)
	if space or (id == "blink" and qi >= 6):
		if not space:
			qi -= 6
		world.add_afterimage(self)
		position = world.clamp_to_walkable(position + dir * 300.0, radius)
		iframes = 0.25
		_enter("dash", 0.12)
	else:
		vel = dir * (1650.0 if id == "crane_step" else 1300.0)
		iframes = 0.42 if id == "crane_step" else 0.32
		_enter("dash", 0.24)
		world.add_afterimage(self)

func _start_cast(id: String, st: String) -> void:
	var d := Arts.tech(id)
	var ms := ArtBook.step(float(arts.get(id, 0.0))) if arts.has(id) else 0
	qi -= d.get("qi", 0) * qi_cost_mult * float(ArtBook.STEPS[ms][3])
	ds -= d.get("ds", 0)
	if d.get("cd", 0.0) > 0.0:
		cds[id] = d.cd * cd_mult * (0.8 if ms >= 3 else 1.0)
	_cast_id = id
	_cast_aim = aim
	_cast_done = false
	stats.casts += 1
	if st == "ult":
		super_armor = true
		world.shake(0.3, 10.0)
	_enter(st, d.cast + 0.2)
	if team != 0 or st == "ult" or d.slot == "mystic":
		world.add_text(hit_center() + Vector2(0, -110), d.name, Color(0.75, 0.9, 1.0) if team == 0 else Color(1, 0.55, 0.45), 24)
	if d.cast <= 0.0:
		_cast_done = true
		world.cast_tech(self, id, _cast_aim)

func _casting() -> void:
	if state in ["cast", "ult"] and not _cast_done:
		var d := Arts.tech(_cast_id)
		if state_t >= d.cast:
			_cast_done = true
			world.cast_tech(self, _cast_id, _cast_aim)

func _fire_basic() -> void:
	basic_cd = basic_spec.interval / (1.0 + tb("atk_speed"))
	if hero and String(talent.get("physique", "")) == "sword_body" and basic_spec.form in ["sword", "saber"] and (basic_hits + 1) % 10 == 0:
		add_tbuf("intent", minf(3.0, tb("intent") + 1.0), 30.0)   # Innate Sword Body: sword-intent stacks
	basic_hits += 1
	if basic_spec.get("hp_cost", 0.0) > 0.0:
		hp = maxf(1.0, hp - basic_spec.hp_cost)
	world.fire_basic(self, aim)
	chain_idx = 0 if clock - atk_t0 > 0.8 else (chain_idx + 1) % 3
	atk_t0 = clock
	atk_move = "atk_%s_%d" % [basic_spec.form, chain_idx]
	if state in ["idle", "run", "attack"]:
		_enter("attack", minf(0.3, basic_spec.interval))

func launch_swords(target_point: Vector2) -> void:
	for s in swords:
		if s.out <= 0.0:
			world.launch_sword(self, s, target_point)

func _tick_swords(dt: float) -> void:
	for s in swords:
		s.angle += dt * 2.4
		s.out = maxf(0.0, s.out - dt)

func _move(dt: float) -> void:
	var spd := speed * (0.5 if slow_t > 0.0 else 1.0) * (1.0 - minf(chill, 4) * 0.1)
	if warding():
		spd *= 0.5
	var can := state in ["idle", "run", "attack", "ward"] and not disabled() and root_t <= 0.0
	var mv := Vector2.ZERO
	if can and move.length() > 0.05:
		var atk_mult := 0.65
		if state == "attack" and frame_spr != null and frame_spr.visible and clock - atk_t0 < 0.2:
			atk_mult = 0.3   # painted strike frames can't run their legs: plant the feet instead of gliding
		mv = move.limit_length(1.0) * spd * (atk_mult if state == "attack" else 1.0)
	vel = vel.move_toward(Vector2.ZERO, 5200.0 * dt) if state != "dash" else vel
	if state == "dash" and state_t >= state_dur * 0.8:
		vel *= 0.5
	position = world.clamp_to_walkable(position + (mv + vel) * dt, radius)
	if state in ["idle", "run"]:
		state = "run" if mv.length() > 10.0 else "idle"
	if state in ["attack", "cast", "ult", "ward"] or (team != 0 and aggro):
		if absf(aim.x - position.x) > 8.0:
			facing = -1 if aim.x < position.x else 1
	elif absf(mv.x) > 5.0:
		facing = -1 if mv.x < 0 else 1

func _view() -> void:
	rig.set_facing(facing)
	if rig.v2:
		_view_v2()
		return
	var k := state_t / state_dur if state_dur > 0.0 else 0.0
	var v := state
	match state:
		"ult": v = "ultimate"
		"ward": v = "cast"
	if state == "cast" and _cast_id != "" and kind in ["beast", "swarm", "summon", "boss"]:
		v = "cast:" + _cast_id   # beast rigs pick their own pose per technique
	rig.pose(v, clock, state_t, 0.3 if state == "ward" else k)
	rig.flash(flash_t / 0.12 if flash_t > 0.0 else 0.0)
	var a := 0.5 if iframes > 0.0 else (0.68 if ghost else 1.0)
	rig.modulate.a = a
	if freeze_t > 0.0:
		rig.modulate = Color(0.6, 0.85, 1.3, a)
	queue_redraw()

## M0g: pick the move for the current state and drive the keyframed rig.
func _view_v2() -> void:
	# flip-turn: squash through zero width instead of an instant mirror
	if facing != _last_facing:
		_last_facing = facing
		_turn_t = 0.09
	_turn_t = maxf(0.0, _turn_t - _dt)
	rig.turn_k = absf(1.0 - 2.0 * (_turn_t / 0.09)) if _turn_t > 0.0 else 1.0
	rig.set_facing(facing)
	# run start lean / stop skid (+ dust)
	if state == "run" and _prev_state == "idle":
		_lean_t = 0.16
	elif state == "idle" and _prev_state == "run":
		_skid_t = 0.2
		if world and not world.headless and rig.v2:
			world.add_dust(position + Vector2(-facing * 10.0, 0.0), 0.6)
	_prev_state = state
	_lean_t = maxf(0.0, _lean_t - _dt)
	_skid_t = maxf(0.0, _skid_t - _dt)
	var moving_speed := (move.limit_length(1.0) * speed).length() if state in ["run", "attack", "cast", "ult"] else 0.0
	_run_phase += _dt * clampf(moving_speed / 330.0, 0.0, 1.6)
	var mv := "idle"
	var t := state_t
	var prog := state_t / state_dur if state_dur > 0.0 else 0.0
	match state:
		"dead": mv = "death"
		"stun": mv = "stun"
		"hit":
			mv = "hurt_heavy" if hurt_heavy else "hurt"
			t = clock - hurt_t0
		"dash": mv = "blink" if blinked else "dash"
		"ward": mv = "ward"
		"attack":
			mv = atk_move if atk_move != "" else "atk_spell_0"
			t = clock - atk_t0
		"cast", "ult":
			mv = RigAnim.tech_move(_cast_id)
		"run": mv = "run"
		_:
			mv = "idle"
	# let a basic attack finish its flowing follow-through after the short attack state ends
	if state == "idle" and atk_move != "" and RigAnim.has_move(atk_move):
		var al: float = float(RigAnim.MOVES[atk_move]["len"])
		if clock - atk_t0 < al:
			mv = atk_move
			t = clock - atk_t0
	# a heavy stagger plays its full recovery once control returns
	if state == "idle" and hurt_heavy and clock - hurt_t0 < 0.6:
		mv = "hurt_heavy"
		t = clock - hurt_t0
	if mv in ["idle", "stun", "ward"]:
		t = clock
	if mv == "run":
		t = _run_phase
	var origin := hit_center()
	var pitch := 0.0
	if mv.begins_with("atk_") or mv.begins_with("tech_") or mv.begins_with("item_"):
		var d := aim - origin
		pitch = rad_to_deg(atan2(-d.y, absf(d.x) + 1.0))
	if item_anim != "":
		item_anim_t += _dt
		if item_anim_t > float(RigAnim.MOVES[item_anim]["len"]):
			item_anim = ""
	var stance: String = String(basic_spec.get("form", "")) if not basic_spec.is_empty() else ""
	var painted_mv := frame_spr != null and _frame_for(mv, t) != null
	var legs := _run_phase if moving_speed > 40.0 and (mv.begins_with("atk_") or mv.begins_with("tech_")) else -1.0
	rig.animate({"move": mv, "t": t, "prog": prog, "stance": stance, "no_blend": painted_mv, "legs_run": legs,
		"lean": _lean_t / 0.16, "skid": _skid_t / 0.2, "vx": vel.x + move.x * speed * (1.0 if state == "run" else 0.0),
		"facing": facing, "backwards": move.x * facing < -0.1, "pitch": pitch, "hit_back": hit_back, "flee": hero and bool(world.fleeing),
		"overlay": item_anim, "overlay_t": item_anim_t}, _dt)
	_show_frame(mv, t)
	rig.flash(flash_t / 0.12 if flash_t > 0.0 else 0.0)
	var a := 0.78 if iframes > 0.0 else (0.68 if ghost else 1.0)
	rig.modulate.a = a
	if freeze_t > 0.0:
		rig.modulate = Color(0.6, 0.85, 1.3, a)
	if frame_spr and frame_spr.visible:
		frame_spr.modulate = rig.modulate
	if arc:
		arc.queue_redraw()
	queue_redraw()

func _show_frame(mv: String, t: float) -> void:
	if frame_spr == null:
		return
	var tex := _frame_for(mv, t)
	var painted := tex != null
	# 0.1 s cross-dissolve between painted frames and the cut-out rig (no art-style pop)
	_paint_a = move_toward(_paint_a, 1.0 if painted else 0.0, _dt / 0.1)
	frame_spr.visible = _paint_a > 0.01
	frame_spr.self_modulate.a = _paint_a
	rig.set_body_alpha(1.0 - _paint_a)
	rig.set_weapon_part("blade" if _paint_a > 0.5 else "full")
	if painted or frame_spr.visible:
		if painted:
			frame_spr.texture = tex
		var k: float = rig.scale.y / float(frameset.get("scale", 0.78))
		var anc: Array = frameset.get("anchor", [360, 1186])
		frame_spr.offset = Vector2(-float(anc[0]), -float(anc[1]))
		frame_spr.scale = Vector2(k * (1.0 if facing == 1 else -1.0) * maxf(rig.turn_k, 0.08), k)   # painted facing right

var _orbit_cache: Texture2D = null
var _orbit_key := ""
func _orbit_tex() -> Texture2D:
	var key := "combo_sword_%s" % element
	if key != _orbit_key:
		_orbit_key = key
		var path := "res://art/fx/gen/%s.png" % key
		_orbit_cache = load(path) if ResourceLoader.exists(path) else null
	return _orbit_cache

## Posed look for afterimages: painted frame (if showing) + the live rig parts.
func snapshot() -> Array:
	var out: Array = rig.snapshot()
	if frame_spr and frame_spr.visible and frame_spr.texture:
		out.push_front([frame_spr.texture, frame_spr.get_global_transform(), frame_spr.offset])
	return out

## Ink-brush smear along the weapon tip / striking fist path, in the element colour.
class SwingArc extends Node2D:
	var actor
	func _draw() -> void:
		if actor == null or actor.rig == null:
			return
		var tr: Array = actor.rig.trail
		if tr.size() < 2:
			return
		var col: Color = Arts.ELEMENTS.get(actor.element, Arts.ELEMENTS["none"]).col
		var ink := col.lerp(Color(0.12, 0.1, 0.08), 0.25)
		var life: float = actor.rig.TRAIL_LIFE
		var w0: float = 34.0 * actor.rig.scale.y / 0.17
		for i in tr.size() - 1:
			var p0: Vector2 = to_local(tr[i][0])
			var p1: Vector2 = to_local(tr[i + 1][0])
			var k0: float = 1.0 - clampf(float(tr[i][1]) / life, 0.0, 1.0)
			var k1: float = 1.0 - clampf(float(tr[i + 1][1]) / life, 0.0, 1.0)
			var d := (p1 - p0)
			if d.length() < 0.5:
				continue
			var n := d.normalized().orthogonal()
			var pts := PackedVector2Array([p0 + n * w0 * k0 * 0.5, p1 + n * w0 * k1 * 0.5, p1 - n * w0 * k1 * 0.15, p0 - n * w0 * k0 * 0.15])
			var cs := PackedColorArray([Color(ink, 0.55 * k0), Color(ink, 0.55 * k1), Color(col, 0.25 * k1), Color(col, 0.25 * k0)])
			draw_primitive(pts, cs, PackedVector2Array())

# ------------------------------------------------------------------ damage
## Returns damage actually dealt.
func take_hit(amount: float, from: Vector2, knock: float, fx: Dictionary, src) -> float:
	if not alive():
		return 0.0
	if iframes > 0.0:
		if team == 0 and kind != "swarm":
			world.add_text(hit_center() + Vector2(0, -70), "Evade", Color(0.7, 1, 0.8), 20)
		return 0.0
	# ward: perfect timing neutralizes, otherwise absorbs 70%
	if warding():
		if ward_t <= 0.18:
			stats.neutralized += 1
			qi = minf(max_qi, qi + 5.0)
			world.add_text(hit_center() + Vector2(0, -80), "Neutralize", Color(1, 1, 1), 26)
			return 0.0
		var absorbed := amount * 0.7
		amount -= absorbed
		qi = maxf(0.0, qi - absorbed * 0.3)
		world.add_text(hit_center() + Vector2(30, -95), "Shield %d" % roundi(absorbed), Color(0.95, 0.95, 1.0), 20)
	# M1b.2b artifacts: the Mirror of Reflection sends hits back; the Gourd swallows them and turns them into qi
	if tb("reflect") > 0.0 and src is Actor and src != self and src.alive():
		src.take_hit(amount * 0.6, position, 60.0, {}, self)
		world.add_text(hit_center() + Vector2(0, -80), "Reflect", Color(0.85, 0.9, 1.0), 22)
		return 0.0
	if tb("absorb") > 0.0:
		qi = minf(max_qi, qi + 8.0)
		world.add_text(hit_center() + Vector2(0, -80), "Swallowed", Color(0.6, 1.0, 0.7), 20)
		return 0.0
	var crit := false
	var cc: float = float(fx.get("crit", 0.0)) + (float(src.gear_crit) if src is Actor else 0.0)
	if src is Actor:
		cc += src.tb("crit")
		if float(src.talent.get("far_crit", 0.0)) > 0.0 and src.position.distance_to(position) > 450.0:
			cc += float(src.talent.far_crit)
	if cc > 0.0 and world.rng.randf() < cc:
		amount *= 1.0 + (float(src.crit_dmg) if src is Actor else 0.8)
		crit = true
	# M1b.2 talents and elements
	if src is Actor:
		if src.weak_t > 0.0: amount *= 0.85
		amount *= 1.0 + src.tb("power")
		if src.kill_stacks > 0:   # Primordial War Body: each kill in this fight
			amount *= 1.0 + minf(float(src.talent.get("kill_power", 0.0)) * src.kill_stacks, float(src.talent.get("kill_cap", 0.0)))
		if float(src.talent.get("higher_realm", 0.0)) > 0.0 and realm_tier > src.realm_tier + 0.2:
			amount *= 1.0 + float(src.talent.higher_realm)
		if impure and fx.has("vs_impure"):
			amount *= 1.0 + float(fx.vs_impure)
		if float(talent.get("same_realm_dr", 0.0)) > 0.0 and absf(src.realm_tier - realm_tier) < 0.3:
			amount *= 1.0 - float(talent.same_realm_dr)
	if vuln_t > 0.0: amount *= 1.15
	amount *= 1.0 - clampf(tb("dr"), 0.0, 0.9)
	# M1b.2b: element resistance (your own elements −15%, the one that overcomes your main element +15%)
	if hero and src is Actor:
		if src.element == "light" and float(talent.get("karma", 0.0)) < 0.0:   # Light judges the wicked
			amount *= 1.0 - 0.002 * float(talent.karma)
		if (talent.get("resist", []) as Array).has(src.element):
			amount *= 0.85
		elif (talent.get("weak", []) as Array).has(src.element):
			amount *= 1.15
		if String(talent.get("bone", "")) == "dragon_bone" and src.kind in ["beast", "swarm"] and src.realm_tier < realm_tier + 0.3:
			amount *= 0.8   # True Dragon Bone: lesser beasts fear your blood
		if String(talent.get("physique", "")) == "thunder_body" and (src.element == "lightning" or fx.has("chain")):
			qi = minf(max_qi, qi + amount * 0.3)   # Thunder Body: lightning feeds you
	if src is Actor and src.hero and src.rage_hits > 0:   # Tyrant Body: a rage blow
		src.rage_hits -= 1
		amount *= 1.3
		if kind != "boss": stun_t = maxf(stun_t, 0.5)
	var breach := armor_break_t > 0.0
	if breach:
		amount *= 1.2
	elif armor > 0.0:
		amount *= 1.0 - armor * (1.0 - float(fx.get("pierce_def", 0.0)))
	if fx.get("vs_disabled", 0.0) > 0.0 and disabled():
		amount *= 1.0 + fx.vs_disabled
	if shield > 0.0:
		var ab := minf(shield, amount)
		shield -= ab
		amount -= ab
		if ab >= 1.0:
			world.add_text(hit_center() + Vector2(-30, -95), "Shield %d" % roundi(ab), Color(0.95, 0.95, 1.0), 20)
	hp -= amount
	stats.taken += amount
	flash_t = 0.12
	if has_meta("enrage") and not enraged and hp > 0.0 and hp < max_hp * 0.3:
		# stone-arm ape: below 30% it rages (faster, harder-hitting, reddened)
		enraged = true
		speed *= 1.4
		power *= 1.3
		rig.tint = Color(1.3, 0.62, 0.55)
		world.message.emit("%s flies into a rage!" % fname, Color(1, 0.5, 0.4))
	if team == 0:
		add_charge(amount * 0.35)
	if fx.has("chaos") or (src is Actor and src.tb("chaos") > 0.0) or (src is Actor and src.tb("burn_hits") > 0.0 and not fx.has("burn")):
		if src is Actor and src.tb("burn_hits") > 0.0 and src.tb("chaos") <= 0.0 and not fx.has("chaos"):
			fx = fx.duplicate()
			fx["burn"] = 4.0
	if fx.has("chaos") or (src is Actor and src.tb("chaos") > 0.0):   # Chaos: every hit carries a random element's effect
		fx = fx.duplicate()
		match world.rng.randi_range(0, 5):
			0: fx["burn"] = 4.0
			1: fx["slow"] = 1.5
			2: fx["poison"] = 3.0
			3: fx["chill"] = 1
			4: fx["armor_break"] = 2.0
			5: fx["stun_build"] = 0.25
	if fx.has("burn") and float(talent.get("burn_immune", 0.0)) <= 0.0:
		burn_dps = fx.burn if burn_t <= 0.0 else maxf(burn_dps, fx.burn)
		burn_t = 3.0 * (1.5 if src is Actor and (src.talent.get("combos", []) as Array).has("wood_fire") else 1.0)
	if fx.has("slow"): slow_t = maxf(slow_t, fx.slow)
	if fx.has("poison") and float(talent.get("poison_res", 0.0)) < 1.0:
		poison_t = maxf(poison_t, fx.poison)
		if fx.has("poison_stack"):
			poison_stacks = mini(5, poison_stacks + 1)
	if fx.has("blind"): blind_t = maxf(blind_t, fx.blind)
	if fx.has("time_slow"):
		timeslow_t = maxf(timeslow_t, fx.time_slow)
		slow_t = maxf(slow_t, fx.time_slow * 0.5)
	if fx.has("confuse") and kind != "boss" and float(talent.get("illusion_immune", 0.0)) <= 0.0 and world.rng.randf() < float(fx.confuse):
		confuse_t = 1.5
	if fx.has("pull") and kind != "boss" and src is Actor:
		vel += (src.position - position).normalized() * 260.0
	if fx.has("ground_burn") and world.rng.randf() < 0.25:
		world.add_hazard(position, 70.0, 6.0 * (float(src.power) if src is Actor else 1.0), 2.5, src, "magma")
	if fx.has("cleanse") and src is Actor:
		src.burn_t = maxf(0.0, src.burn_t - 0.5)
		src.poison_t = maxf(0.0, src.poison_t - 0.5)
		src.slow_t = maxf(0.0, src.slow_t - 0.5)
	if fx.has("armor_break"): armor_break_t = float(fx.armor_break) * (2.0 if src is Actor and (src.talent.get("combos", []) as Array).has("earth_metal") else 1.0)
	if src is Actor and src.hero and src.element == "earth" and (src.talent.get("combos", []) as Array).has("fire_earth") and world.rng.randf() < 0.2:
		world.add_hazard(position, 60.0, 5.0 * src.power, 2.0, src, "magma")   # Fire feeds Earth
	if fx.has("chill") and float(talent.get("chill_immune", 0.0)) <= 0.0:
		chill += int(fx.chill)
		if chill >= 5:
			chill = 0
			freeze_t = 1.2
	if fx.has("stun_build"):
		stun_build += fx.stun_build
		if stun_build >= 1.0:
			stun_build = 0.0
			stun_t = 0.8
	var vajra := String(talent.get("physique", "")) == "vajra" and hp > max_hp * 0.5   # Vajra Body: unshakeable above half HP
	if fx.has("stun") and kind != "boss" and not vajra: stun_t = maxf(stun_t, fx.stun)
	if not super_armor and knock > 0.0 and kind != "boss" and tb("unstoppable") <= 0.0 and not vajra:
		vel += (position - from).normalized() * knock * (2.0 if kind in ["beast", "swarm"] else 3.0) * (1.0 - clampf(float(talent.get("kb_res", 0.0)), 0.0, 1.0))
		if amount >= max_hp * 0.08 and state in ["idle", "run", "attack"]:
			hit_back = (from.x - position.x) * float(facing) < 0.0
			hurt_heavy = amount >= max_hp * 0.15
			hurt_t0 = clock
			_enter("hit", 0.18)
	if amount >= 0.5:
		var txt := ("Breach -%d" if breach else "-%d") % roundi(amount)
		if crit: txt += "!"
		var col := Color(0.55, 0.12, 0.6) if team == 0 else (Color(0.9, 0.1, 0.05) if (crit or breach) else Color(0.78, 0.1, 0.08))
		world.add_text(hit_center() + Vector2(world.rng.randf_range(-24, 24), -60), txt, col, 32 if crit else (24 if kind != "swarm" else 18))
	world.hit_feedback(self, src, amount)
	if hero and amount > 0.0:
		if String(talent.get("physique", "")) == "tyrant" and rage_hits <= 0:
			rage += amount / max_hp * 160.0
			if rage >= 100.0:
				rage = 0.0
				rage_hits = 5
				world.add_text(hit_center() + Vector2(0, -150), "Tyrant's rage!", Color(1, 0.35, 0.25), 28)
		if String(talent.get("bone", "")) == "sword_bone" and not last_stand_used and hp > 0.0 and hp < max_hp * 0.3:
			last_stand_used = true
			add_tbuf("power", 2.0, 4.0)
			world.add_glyph(hit_center() + Vector2(0, -80), "骨", Color(0.95, 0.95, 0.9))
			world.add_text(hit_center() + Vector2(0, -150), "The bone sword emerges!", Color(0.95, 0.95, 0.9), 26)
	if hp <= 0.0 and hero and _phoenix():
		return amount
	if hp <= 0.0:
		_die()
		if src and src is Actor:
			src.stats.kills += 1
			src.kill_stacks += 1
	return amount

## M1b.2 Phoenix Bone: Rebirth Flame (awakened, once per fight) or Nirvana (dormant, once per life).
func _phoenix() -> bool:
	var lv := 0
	for t in talent_skills:
		if String(t[0]) == "tk_rebirth_flame":
			lv = int(t[1])
	var pct := 0.0
	if lv >= 1 and not revived:
		revived = true
		pct = 0.5 if lv >= 3 else 0.3
	elif float(talent.get("nirvana", 0.0)) > 0.0 and not world.get_meta("nirvana_used", false):
		world.set_meta("nirvana_used", true)
		pct = 0.5
	if pct <= 0.0:
		return false
	hp = max_hp * pct
	iframes = 1.5
	burn_t = 0.0
	poison_t = 0.0
	world.add_glyph(hit_center() + Vector2(0, -80), "凤", Color(1.0, 0.45, 0.15))
	world.add_text(hit_center() + Vector2(0, -150), "Rebirth Flame", Color(1.0, 0.6, 0.2), 28)
	world.add_ring(position, 260.0, Color(1.0, 0.5, 0.15))
	return true

func _die() -> void:
	hp = 0.0
	_enter("dead")
	super_armor = false
	world.on_death(self)

const FIGURE_GLOW := preload("res://art/scene/fx_glow.png")
const CONTACT_SHADOW := preload("res://art/scene/fx_shadow.png")

func _draw() -> void:
	if aura_col.a > 0.0 and alive():
		# M1b.2: an awakened physique glows under you
		var pulse := 0.5 + 0.5 * sin(clock * 2.4)
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.42))
		draw_circle(Vector2.ZERO, radius * 2.6, Color(aura_col, 0.10 + 0.06 * pulse))
		draw_arc(Vector2.ZERO, radius * (2.2 + 0.3 * pulse), 0, TAU, 40, Color(aura_col, 0.45), 3.0)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	var sh := 1.4 if kind != "swarm" else 1.1
	if alive() and not ghost:
		var glow_size := Vector2(maxf(radius * 5.0, body_h * 1.1), body_h * 1.5)
		var glow_center := Vector2(0, -body_h * 0.5 - fly_h)
		var glow_tint := Color(0.78, 1.0, 0.91, 0.42) if team == 0 else Color(1.0, 0.38, 0.21, 0.38)
		draw_texture_rect(FIGURE_GLOW, Rect2(glow_center - glow_size * 0.5, glow_size), false, glow_tint)
	var shadow_size := Vector2(3.6, 1.4) * radius * sh
	var shadow_alpha := (0.36 if ghost else 0.85) / (1.0 + maxf(fly_h, 0.0) / 85.0)
	draw_texture_rect(CONTACT_SHADOW, Rect2(-shadow_size * 0.5, shadow_size), false, Color(1, 1, 1, shadow_alpha))
	if not alive():
		return
	var top := -body_h - 18.0 - fly_h
	if team != 0:
		# M1b.1: an HP bar and a realm badge over every foe
		var bw := 46.0 if kind == "swarm" else (130.0 if kind == "boss" else 84.0)
		draw_rect(Rect2(-bw / 2 - 2, top - 1, bw + 4, 9), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(-bw / 2, top + 1, bw * clampf(hp / max_hp, 0, 1), 5), Color(0.9, 0.22, 0.18) if kind != "boss" else Color(0.95, 0.35, 0.1))
		if kind != "swarm" and realm_name != "":
			var rn := Cultivation.short_realm(realm_name).replace(" · Beast King", " · King")
			var f := ThemeDB.fallback_font
			var tw := f.get_string_size(rn, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			draw_rect(Rect2(-tw / 2 - 5, top - 20, tw + 10, 16), Color(0.45, 0.08, 0.06, 0.85) if kind == "boss" else Color(0.05, 0.05, 0.06, 0.7))
			draw_string(f, Vector2(-tw / 2, top - 7), rn, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.92, 0.75))
	if team == 0 and not hero and kind == "human":
		# companion: small green HP bar like the references
		draw_rect(Rect2(-36, top, 72, 7), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-35, top + 1, 70 * hp / max_hp, 5), Color(0.45, 0.85, 0.35))
	var px := -40.0
	if team != 0:
		top -= 24.0
	for s in [[burn_t, Color(1, 0.5, 0.1)], [slow_t, Color(0.3, 0.6, 1)], [poison_t, Color(0.4, 1, 0.3)], [freeze_t, Color(0.7, 0.95, 1)], [stun_t, Color(1, 1, 0.4)], [root_t, Color(0.8, 0.6, 0.3)]]:
		if s[0] > 0.0:
			draw_circle(Vector2(px, top - 10), 5, s[1])
			px += 12
	var c := Vector2(0, -body_h * 0.5)
	var stex := _orbit_tex()
	for s in swords:
		if s.out > 0.0:
			continue
		var p := c + Vector2(cos(s.angle), sin(s.angle) * 0.45) * 70.0
		var d := Vector2(cos(s.angle + PI / 2), sin(s.angle + PI / 2) * 0.45).normalized()
		if stex:
			# painted spirit sword (the M0f sprite in your element), pointing along the orbit, with a faint trail
			var ln := 62.0
			var hh := ln * float(stex.get_height()) / float(stex.get_width())
			for k in 3:
				var back: float = s.angle - 0.18 * (k + 1)
				var pb: Vector2 = c + Vector2(cos(back), sin(back) * 0.45) * 70.0
				draw_circle(pb, 4.0 - k, Color(Arts.ELEMENTS.get(element, Arts.ELEMENTS["none"]).col, 0.18 - k * 0.05))
			draw_set_transform(p, d.angle(), Vector2.ONE)
			draw_texture_rect(stex, Rect2(-ln * 0.5, -hh * 0.5, ln, hh), false)
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		else:
			draw_line(p - d * 18, p + d * 18, Color(0.75, 0.95, 1.0, 0.95), 3.0)
			draw_circle(p - d * 18, 3.0, Color(0.95, 0.8, 0.4))
	if shield > 0.0:
		draw_arc(c, 90.0, 0, TAU, 40, Color(0.5, 0.85, 1, 0.3 + 0.4 * minf(1.0, shield / 80.0)), 4.0)
	if warding():
		var perfect := ward_t <= 0.18
		draw_arc(c, 70.0, -1.3 + (PI if facing == -1 else 0.0), 1.3 + (PI if facing == -1 else 0.0), 24,
			Color(1, 1, 1, 0.95) if perfect else Color(0.9, 0.85, 0.6, 0.8), 7.0 if perfect else 5.0)
