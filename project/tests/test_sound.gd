extends SceneTree
## L8: music, surroundings and effects (scripts/ui/sound.gd). The files themselves are checked as soon as there is one: while
## res://audio is empty the game is silent, and this test says so (SKIP) instead of passing them. The player is tried with
## streams made here, so it is tested with or without files.

const LICENCES := ["CC0 1.0", "CC-BY 3.0", "CC-BY 4.0", "OGA-BY 3.0", "OGA-BY 4.0"]
const LENGTH := {"music": [90.0, 240.0], "ambience": [15.0, 180.0], "effects": [0.03, 6.0]}
const MAX_MB := 45.0

var fails := 0
var cfg := "user://settings.cfg"

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	Sound.ensure()
	check(Sound.me == null and root.get_node_or_null("Sound") == null, "without a window there is no sound node")
	Sound.play("coin")
	Sound.music("title")
	Sound.place(null)
	Sound.feel("0=weep")
	check(Sound.me == null, "and every call does nothing")
	_names()
	_files()
	_choices()
	await _player()
	await _settings()
	print("RESULT %s" % ("OK" if fails == 0 else "%d FAILED" % fails))
	quit(0 if fails == 0 else 1)

# ---------------------------------------------------------------- names and files
func _scripts(dir: String) -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_scripts(dir + "/" + d))
	return out

func _names() -> void:
	var bad := []
	var uses := 0
	var re := RegEx.create_from_string("Sound\\.(play|music|ambience)\\(([^\\n]*)")
	var word := RegEx.create_from_string("\"([a-z_]+)\"")
	for p in _scripts("res://scenes") + _scripts("res://scripts"):
		for m in re.search_all(FileAccess.get_file_as_string(p)):
			uses += 1
			var list: Array = {"play": Sound.EFFECTS.keys(), "music": Sound.MUSIC, "ambience": Sound.AMBIENCE}[m.get_string(1)]
			for w in word.search_all(m.get_string(2)):
				if not w.get_string(1) in list and not w.get_string(1) in ["bolt", "pill_vitality"]:
					bad.append("%s: %s" % [p, w.get_string(1)])
	check(uses > 15 and bad.is_empty(), "every sound the scripts ask for has a name in Sound (%d calls) %s" % [uses, bad])
	var tables := Sound.WORDS.all(func(w): return Sound.EFFECTS.has(w[1])) and Sound.PARTS.all(func(w): return w[1] in Sound.AMBIENCE) \
		and Sound.PLACES.values().all(func(w): return w[0] in Sound.MUSIC and w[1] in Sound.AMBIENCE) \
		and Sound.HEART.values().all(func(w): return w[0] in Sound.MUSIC) and Sound.KINDS.values().all(func(w): return w in Sound.MUSIC) \
		and Sound.CHATTER.all(func(w): return Sound.EFFECTS.has(w))
	check(tables, "so do its own tables")
	check(Sound.HEART.keys().all(func(k): return Mood.KEYS.has(k)), "the moods are moods of faces")
	var want: Array = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../tools/sound/sources.json")))
	var listed := want.map(func(e): return "res://audio/%s.ogg" % e.name)
	var asked := Sound.files()
	check(asked.all(func(f): return f in listed) and listed.size() == asked.size(), "tools/sound/sources.json lists the same %d files" % asked.size())

func _files() -> void:
	var asked := Sound.files()
	var there := asked.filter(func(f): return ResourceLoader.exists(f))
	if there.is_empty():
		print("SKIP the game is silent: 0 of %d sound files are in res://audio (tools/sound/prepare.py --list)" % asked.size())
		check(Sound.credits() == "", "and nobody is thanked yet")
		return
	check(there.size() == asked.size(), "every file is there; missing: %s" % [asked.filter(func(f): return not f in there)])
	var rows := {}
	for l in FileAccess.get_file_as_string("res://audio/LICENSES.md").split("\n"):
		var c := l.split("|")
		if c.size() >= 6 and c[1].strip_edges().ends_with(".ogg"):
			rows["res://audio/" + c[1].strip_edges()] = c
	var no_paper := []
	var wrong := []
	var bytes := 0
	for f in there:
		var r: PackedStringArray = rows.get(f, PackedStringArray())
		if r.is_empty() or not r[4].strip_edges() in LICENCES or r[3].strip_edges() == "" or not r[2].contains("https://"):
			no_paper.append(f)
		bytes += FileAccess.get_file_as_bytes(f).size() if FileAccess.file_exists(f) else 0
		var s := Sound.stream(f) as AudioStreamOggVorbis
		var kind: String = f.get_slice("/", 3)
		if s == null:
			wrong.append(f + " does not load")
			continue
		var len := s.get_length()
		if s.loop != (kind != "effects"):
			wrong.append(f + " loop")
		if len < LENGTH[kind][0] or len > LENGTH[kind][1]:
			wrong.append("%s %.1f s" % [f, len])
		if _peak(s, len, kind) > db_to_linear(-2.9):
			wrong.append(f + " peak")
	check(no_paper.is_empty(), "every file has its source, author and licence %s" % [no_paper])
	check(wrong.is_empty(), "lengths, loops and peaks are in the limits %s" % [wrong])
	check(bytes < MAX_MB * 1048576.0, "together %.1f MB" % (bytes / 1048576.0))
	check(Sound.credits() != "", "the title screen can thank their makers")

## The loudest sample: an effect whole, a long piece at six spots (prepare.py measures all of it).
func _peak(s: AudioStream, len: float, kind: String) -> float:
	var top := 0.0
	for i in (1 if kind == "effects" else 6):
		var pb := s.instantiate_playback()
		pb.start(len * i / 6.0)
		for v in pb.mix_audio(1.0, int(AudioServer.get_mix_rate() * (len if kind == "effects" else 1.0))):
			top = maxf(top, maxf(absf(v.x), absf(v.y)))
	return top

# ---------------------------------------------------------------- what is chosen
func _life() -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	return Life.start_new(Cultivator.create("Listener", "male", "qingxu", Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()}), 5, "test_sound")

func _choices() -> void:
	var l := _life()
	var bad := []
	var heard := {}
	for id in WorldMap.LOCATIONS:
		l.c.location = id
		var t := Sound.of_place(l)
		heard[t[0]] = true
		if not t[0] in Sound.MUSIC or not t[1] in Sound.AMBIENCE:
			bad.append(id)
	check(bad.is_empty() and heard.size() >= 7, "every place on the map has its music and its surroundings (%d pieces) %s" % [heard.size(), bad])
	l.c.location = "willow_ferry"
	var calm := Sound.of_place(l)
	l.world.flags["burned_willow_ferry"] = l.c.day + 10.0
	check(calm == ["qinghe", "river"] and Sound.of_place(l) == ["sad", "fire"], "a burned village sounds burned")
	l.world.flags.erase("burned_willow_ferry")
	var stage: Variant = l.world.tide.get("stage", "")
	l.world.tide["stage"] = "active"
	check(Sound.of_place(l) == ["tense", "river"], "a beast tide is heard")
	l.world.tide["stage"] = stage
	l.c.alive = false
	check(Sound.of_place(l)[0] == "death", "and so is the end of a life")
	bad = []
	var hours := {}
	for nm in Cast.data().places:
		var t := Sound.of_picture(Cast.data().places[nm], nm)
		hours[t[0]] = true
		if (t[0] != "" and not t[0] in Sound.MUSIC) or (t[1] != "" and not t[1] in Sound.AMBIENCE):
			bad.append(nm)
	check(bad.is_empty() and hours.has("evening") and hours.has(""), "pictures of events know their hour and their weather %s" % [bad])
	check(Sound.of_picture(Cast.data().places.roof_night) == ["evening", "night"], "a roof at night: evening and insects")
	var sum := {}
	check(Sound.weigh(sum, "you=sad") == "" and Sound.weigh(sum, "0=sad") == "sad" and sum.is_empty(), "one sad face is not a sad scene, two are")
	check(Sound.weigh({}, "you=calm, 0=love") == "tender" and Sound.weigh({}, "0=rage") == "tense" and Sound.weigh({}, "you=calm") == "", "love and rage are heard at once, calm never")
	check(Sound.of_fight({"mode": "tribulation"}) == "tribulation" and Sound.of_fight({"mode": "map", "fight": "king:hills"}) == "king"
		and Sound.of_fight({"mode": "encounter", "fight": "event:thief"}) == "fight" and Sound.of_fight({"prologue": true}) == "king", "each kind of fight has its music")
	Life.current = null

# ---------------------------------------------------------------- the player
func _tone(sec: float) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	var d := PackedByteArray()
	d.resize(int(sec * 22050) * 2)
	for i in d.size() / 2:
		d.encode_s16(i * 2, int(8000.0 * sin(i * 0.12)))
	w.data = d
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD if sec > 5.0 else AudioStreamWAV.LOOP_DISABLED
	w.loop_end = d.size() / 2
	return w

## By the clock: a timer would count the long frame that went before.
func _wait(sec: float) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame

func _playing() -> int:
	return Sound.me._voices.filter(func(v): return v.playing).size()

func _player() -> void:
	Sound.testing = true
	Sound.ensure()
	Sound.music("qinghe")   # asked before the node is in the tree
	await process_frame
	await process_frame
	var me := Sound.me
	check(me != null and me.is_inside_tree() and me.tune == "qinghe", "with a window there is one node under the root")
	Sound.bank.clear()
	Sound.play("coin")
	check(me.played == ["coin"] and _playing() == 0 or ResourceLoader.exists(Sound.path("effects", "coin", 1)), "a missing file is silence, not an error")
	var long := _tone(8.0)
	for f in Sound.files():
		Sound.bank[f] = long if not f.contains("/effects/") else _tone(1.5)
	me.played.clear()
	Sound.play("sword_hit")
	Sound.play("sword_hit")
	check(me.played == ["sword_hit"], "the same hit is not heard twice within 40 ms")
	await _wait(0.06)
	Sound.play("sword_hit")
	check(me.played == ["sword_hit", "sword_hit"], "but after them")
	for id in Sound.EFFECTS:
		if not id in Sound.CHATTER:
			Sound.play(id)
	check(_playing() == Sound.VOICES, "never more than %d effects at once" % Sound.VOICES)
	me.played.clear()
	Sound.play("qi_shot")
	Sound.play("victory")
	check(me.played == ["victory"] or me.played.is_empty(), "in a crowd a blow gives way")
	var pitches := {}
	for v in me._voices:
		pitches[snappedf(v.pitch_scale, 0.0001)] = true
	check(pitches.size() > 3 and pitches.keys().all(func(p): return absf(p - 1.0) <= Sound.PITCH + 0.001), "each time a little higher or lower")
	await _wait(1.8)
	check(_playing() == 0, "effects end")
	# music
	Sound.music("sad")
	var a: AudioStreamPlayer = me._decks["Music"][0]
	check(a.playing and a.volume_linear < 0.2, "new music starts quietly")
	await _wait(Sound.FADE + 0.4)
	check(a.playing and is_equal_approx(a.volume_linear, 1.0) and not (me._decks["Music"][1] as AudioStreamPlayer).playing, "after two seconds it is alone")
	Sound.music("sad")
	check(me._decks["Music"][0] == a, "the same piece is not started again")
	Sound.music("fight")
	Sound.music("sad")
	check((me._decks["Music"][0] as AudioStreamPlayer).get_playback_position() > 1.0, "a piece goes on where it stopped")
	Sound.music("")
	await _wait(Sound.FADE + 0.4)
	check(not me._decks["Music"].any(func(p): return p.playing), "and silence is silence")
	# buttons, stones
	var said := []
	for t in ["Go on", "Write a letter", "Close"]:
		var b := Button.new()
		b.text = t
		root.add_child(b)
		await _wait(0.05)
		me.played.clear()
		b.pressed.emit()
		said.append_array(me.played)
		b.queue_free()
	check(said == ["button", "letter", "close"], "every button sounds, whoever made it %s" % [said])
	var b2 := Button.new()
	b2.pressed.connect(func(): Sound.play("breakthrough"))
	root.add_child(b2)
	await _wait(0.05)
	me.played.clear()
	b2.pressed.emit()
	check(me.played == ["breakthrough"], "a button whose work has its own sound stays quiet")
	b2.queue_free()
	Life.current = _life()
	await _wait(0.05)
	me.played.clear()
	Life.current.c.spirit_stones += 5
	await _wait(0.05)
	check(me.played == ["coin"], "spirit stones ring when they come or go")
	Sound.event("people")
	Sound.scene(Cast.data().places.roof_night)
	check(me.tune == "evening" and me.air == "night", "an event at night")
	Sound.feel("0=weep")
	check(me.tune == "sad", "turns sad when somebody weeps")
	Sound.scene(Cast.data().places.roof_night)
	check(me.tune == "sad", "and stays so when the picture changes")
	Sound.feel("0=love")
	Sound.feel("0=rage")
	check(me.tune == "tender", "but turns only twice in one event")
	Life.current.c.location = "willow_ferry"
	Sound.place(Life.current)
	check(me.tune == "qinghe" and me.air == "river", "afterwards the village is heard again")
	me.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(AudioServer.is_bus_mute(0), "silent while another window is in front")
	me.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not AudioServer.is_bus_mute(0), "and back again")
	Life.current = null

# ---------------------------------------------------------------- the settings
func _settings() -> void:
	var had := FileAccess.file_exists(cfg)
	var old := FileAccess.get_file_as_bytes(cfg) if had else PackedByteArray()
	var p := SettingsPanel.new()
	root.add_child(p)
	p.open()
	check(p._sliders.size() == 3, "Settings has three volumes")
	var s: HSlider = p._sliders.music
	s.value = 0.0
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "music at zero is off at once")
	s.value = 0.5
	s.drag_ended.emit(true)
	var db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) and is_equal_approx(db, linear_to_db(0.25)), "half way is a quarter of the power")
	p._mute_b.pressed.emit()
	check(GameSettings.muted and AudioServer.is_bus_mute(0) and p._mute_b.text == "Sound: Off", "one switch for silence")
	GameSettings.volume = GameSettings.VOLUMES.duplicate()
	GameSettings.muted = false
	GameSettings._loaded = false
	GameSettings.load_once()
	check(is_equal_approx(GameSettings.volume.music, 0.5) and GameSettings.muted and is_equal_approx(GameSettings.volume.effects, 0.8), "all of it is saved")
	p._mute_b.pressed.emit()
	check(not AudioServer.is_bus_mute(0), "and can be switched on again")
	var h: Control = p.get_child(1).get_child(0)
	await process_frame
	check(h.get_combined_minimum_size().y <= 1080.0, "the panel still fits the screen (%d px)" % int(h.get_combined_minimum_size().y))
	p.queue_free()
	if had:
		var f := FileAccess.open(cfg, FileAccess.WRITE)
		f.store_buffer(old)
		f.close()
	else:
		DirAccess.remove_absolute(cfg)
	await process_frame
