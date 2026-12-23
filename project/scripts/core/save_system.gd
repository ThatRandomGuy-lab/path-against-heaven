class_name SaveSystem
extends RefCounted
## M0.9: versioned JSON saves in user://saves/, with migrations.
## Layout: { version, meta, world, characters[] }; world + character list supports legacy continuation.

const VERSION := 7
const DIR := "user://saves/"

## Each migration takes a save dict at version N and returns it at N+1.
static var MIGRATIONS := {
	1: func(d: Dictionary) -> Dictionary:
		# v1 stored a single "player"; v2 stores a "characters" list (legacy continuation).
		d["characters"] = [d.get("player", {})]
		d.erase("player")
		d["version"] = 2
		return d,
	2: func(d: Dictionary) -> Dictionary:
		# v3 (M1a): a "life" section holds the playable cultivator and its RNG/fatigue state.
		if not d.has("life"):
			d["life"] = {}
		d["version"] = 3
		return d,
	3: func(d: Dictionary) -> Dictionary:
		# v4 (M1b): the life gets a world section (events, rumours, world events, peddler); the cultivator a map
		# location and caves (filled in from the start by Life.from_dict).
		var life: Dictionary = d.get("life", {})
		if not life.is_empty() and not life.has("world"):
			life["world"] = {}
		d["life"] = life
		d["version"] = 4
		return d,
	4: func(d: Dictionary) -> Dictionary:
		# v5 (M1b.2): new roots, talents and attributes. You chose "new game required": the life is kept on disk
		# but marked so Continue refuses it and explains why.
		var life: Dictionary = d.get("life", {})
		if not life.is_empty():
			life["incompatible"] = "M1b.1"
		d["life"] = life
		d["version"] = 5
		return d,
	5: func(d: Dictionary) -> Dictionary:
		# v6 (M1b.2c): origins became starts (with sect and rank), and every life carries the black seed.
		# New game required: the life is kept on disk, marked so Continue refuses it and explains why.
		var life: Dictionary = d.get("life", {})
		if not life.is_empty():
			life["incompatible"] = "M1b.2c"
		d["life"] = life
		d["version"] = 6
		return d,
	6: func(d: Dictionary) -> Dictionary:
		# v7 (L2): your own look. You chose "start fresh": the life is kept on disk, marked as from an older version.
		var life: Dictionary = d.get("life", {})
		if not life.is_empty() and not life.has("incompatible"):
			life["incompatible"] = "L2"
		d["life"] = life
		d["version"] = 7
		return d,
}

static func _encode(v):
	# Packed arrays -> tagged dicts so JSON round-trips them exactly.
	if v is PackedFloat32Array: return {"__pf32": Marshalls.raw_to_base64(v.to_byte_array())}
	if v is PackedByteArray: return {"__pb": Marshalls.raw_to_base64(v)}
	if v is Dictionary:
		var o := {}
		for k in v: o[str(k)] = _encode(v[k])
		return o
	if v is Array:
		var a := []
		for x in v: a.append(_encode(x))
		return a
	return v

static func _decode(v):
	if v is Dictionary:
		if v.has("__pf32"): return Marshalls.base64_to_raw(v["__pf32"]).to_float32_array()
		if v.has("__pb"): return Marshalls.base64_to_raw(v["__pb"])
		var o := {}
		for k in v: o[k] = _decode(v[k])
		return o
	if v is Array:
		var a := []
		for x in v: a.append(_decode(x))
		return a
	return v

static func save(slot: String, data: Dictionary) -> Error:
	DirAccess.make_dir_recursive_absolute(DIR)
	data["version"] = VERSION
	data["meta"] = {"saved_unix": Time.get_unix_time_from_system()}
	var tmp := DIR + slot + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return FileAccess.get_open_error()
	f.store_string(JSON.stringify(_encode(data), "", false))
	f.close()
	# Atomic-ish replace so a crash mid-write never corrupts the slot.
	return DirAccess.rename_absolute(tmp, DIR + slot + ".json")

## A life from an older version makes room for a new one: its file is renamed, never deleted.
static func set_aside(slot: String) -> void:
	var n := 1
	while FileAccess.file_exists(DIR + "%s_old%d.json" % [slot, n]):
		n += 1
	DirAccess.rename_absolute(DIR + slot + ".json", DIR + "%s_old%d.json" % [slot, n])

static func load_slot(slot: String) -> Dictionary:
	var path := DIR + slot + ".json"
	if not FileAccess.file_exists(path): return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY: return {}
	return migrate(_decode(parsed))

static func migrate(d: Dictionary) -> Dictionary:
	var v := int(d.get("version", 1))
	while v < VERSION:
		d = MIGRATIONS[v].call(d)
		v = int(d["version"])
	return d
