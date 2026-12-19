class_name WorldSim
extends RefCounted
## M0.8 prototype world simulation: tiered NPCs plus a regional market.
## T1 = full NPC dictionaries (goals, relations, memories); T2 = struct-of-arrays (coarse).
## The data layout is the benchmark target; the rules are placeholders until M1.

const REGIONS := 12
const CATEGORIES := 150
const REALM_LIFESPAN := [80, 150, 300, 600, 1200]  # mortal..NS (placeholder)

var rng := RandomNumberGenerator.new()
var month := 0

# --- T1 (named / important) ---
var t1: Array[Dictionary] = []

# --- T2 (procedural, struct-of-arrays) ---
var t2_count := 0
var t2_age := PackedFloat32Array()
var t2_realm := PackedByteArray()
var t2_base := PackedFloat32Array()
var t2_region := PackedByteArray()
var t2_faction := PackedByteArray()
var t2_wealth := PackedFloat32Array()
var t2_attention := PackedFloat32Array()
var t2_alive := PackedByteArray()

# --- Market: price[region * CATEGORIES + cat], supply, demand ---
var price := PackedFloat32Array()
var supply := PackedFloat32Array()
var demand := PackedFloat32Array()
var base_value := PackedFloat32Array()

var culls := 0
var deaths := 0

func setup(n_t1: int, n_t2: int, seed_val: int = 1) -> void:
	rng.seed = seed_val
	t1.clear()
	for i in n_t1:
		var rels := {}
		for r in 8:
			rels[rng.randi_range(0, n_t1 - 1)] = rng.randf_range(-100, 100)
		t1.append({
			"id": i, "age": rng.randf_range(18, 300), "realm": rng.randi_range(1, 4),
			"base": rng.randf(), "region": rng.randi_range(0, REGIONS - 1),
			"faction": rng.randi_range(0, 15), "wealth": rng.randf_range(10, 10000),
			"attention": rng.randf_range(0, 40), "alive": true, "goal": rng.randi_range(0, 5),
			"relations": rels, "memories": [], "karma": rng.randf_range(-50, 50),
		})
	t2_count = n_t2
	for arr in [t2_age, t2_base, t2_wealth, t2_attention]:
		arr.resize(n_t2)
	for arr in [t2_realm, t2_region, t2_faction, t2_alive]:
		arr.resize(n_t2)
	for i in n_t2:
		t2_realm[i] = rng.randi_range(0, 3)
		t2_age[i] = rng.randf_range(16, REALM_LIFESPAN[t2_realm[i]] * 0.8)
		t2_base[i] = rng.randf()
		t2_region[i] = rng.randi_range(0, REGIONS - 1)
		t2_faction[i] = rng.randi_range(0, 15)
		t2_wealth[i] = rng.randf_range(1, 1000)
		t2_attention[i] = rng.randf_range(0, 20)
		t2_alive[i] = 1
	var n := REGIONS * CATEGORIES
	for arr in [price, supply, demand]:
		arr.resize(n)
	base_value.resize(CATEGORIES)
	for c in CATEGORIES:
		base_value[c] = rng.randf_range(1, 500)
	for i in n:
		supply[i] = rng.randf_range(50, 150)
		demand[i] = rng.randf_range(50, 150)
		price[i] = base_value[i % CATEGORIES]

func tick_month() -> void:
	month += 1
	var dt := 1.0 / 12.0
	# T2 coarse pass
	for i in t2_count:
		if t2_alive[i] == 0:
			continue
		t2_age[i] += dt
		var realm := t2_realm[i]
		t2_base[i] += 0.01 * rng.randf()
		if t2_base[i] >= 1.0:
			t2_base[i] = 0.0
			if rng.randf() < 0.3 and realm < 4:
				t2_realm[i] = realm + 1
				t2_attention[i] += 5.0
		t2_wealth[i] += rng.randf_range(-2, 3)
		if t2_age[i] > REALM_LIFESPAN[t2_realm[i]]:
			t2_alive[i] = 0
			deaths += 1
		elif t2_attention[i] > 60.0 and rng.randf() < 0.002:
			t2_alive[i] = 0
			culls += 1
	# T1 full pass
	for npc in t1:
		if not npc.alive:
			continue
		npc.age += dt
		npc.base += 0.012 * rng.randf()
		if npc.base >= 1.0:
			npc.base = 0.0
			npc.attention += 3.0
		# relation drift + memory
		for other in npc.relations.keys():
			npc.relations[other] = clampf(npc.relations[other] * 0.995 + rng.randf_range(-1, 1), -100, 100)
		if rng.randf() < 0.05:
			npc.memories.append({"m": month, "k": rng.randi_range(0, 3), "who": rng.randi_range(0, t1.size() - 1)})
			if npc.memories.size() > 32:
				npc.memories.pop_front()
		# goal-driven travel and trade
		if rng.randf() < 0.1:
			npc.region = rng.randi_range(0, REGIONS - 1)
		var idx: int = npc.region * CATEGORIES + rng.randi_range(0, CATEGORIES - 1)
		demand[idx] += 1.0
		if npc.age > REALM_LIFESPAN[npc.realm]:
			npc.alive = false
			deaths += 1
	# Market pass
	for i in price.size():
		supply[i] = supply[i] * 0.98 + rng.randf_range(0, 3)
		demand[i] = demand[i] * 0.98 + rng.randf_range(0, 3)
		var ratio := clampf(demand[i] / maxf(supply[i], 1.0), 0.25, 4.0)
		price[i] = lerpf(price[i], base_value[i % CATEGORIES] * ratio, 0.2)

func to_dict() -> Dictionary:
	return {
		"month": month, "rng_state": rng.state, "t1": t1,
		"t2": {"age": t2_age, "realm": t2_realm, "base": t2_base, "region": t2_region,
			"faction": t2_faction, "wealth": t2_wealth, "attention": t2_attention, "alive": t2_alive},
		"market": {"price": price, "supply": supply, "demand": demand, "base": base_value},
	}
