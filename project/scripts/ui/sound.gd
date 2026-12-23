class_name Sound
extends Node
## L8 (DESIGN/08 §5): music, the sounds of a place, and effects. Everything is asked for by name: Sound.play("coin"),
## Sound.music("qinghe"), Sound.place(life). One node under the root makes the sound, so music goes on when the scene
## changes. It is no autoload: scripts run with -s (all tests) are compiled before autoloads exist.
## A file that is missing is silence, never an error. Headless runs make no node, so nothing here does anything there.

## res://audio/music/<name>.ogg
const MUSIC := ["title", "last_night", "qinghe", "evening", "sect", "heights", "forest", "marsh", "wanbao", "seclusion",
	"sad", "tender", "tense", "fight", "king", "tribulation", "death"]
## res://audio/ambience/<name>.ogg
const AMBIENCE := ["river", "wind", "birds", "night", "rain", "crowd", "fire", "marsh"]
## res://audio/effects/<name>.ogg, or <name>_1.ogg … where there is more than one take
const EFFECTS := {"button": 2, "page": 3, "read_on": 2, "open": 1, "close": 1, "coin": 3, "gift": 1, "letter": 1, "seal": 1,
	"swing": 3, "sword_hit": 3, "blunt_hit": 3, "block": 2, "qi_shot": 3, "qi_burst": 2, "dodge": 2, "explosion": 2,
	"lightning": 3, "growl": 3, "hurt": 2, "death": 2, "victory": 1, "defeat": 1, "breakthrough": 1, "failure": 1,
	"pill": 1, "furnace": 2, "hammer": 3, "brush": 2, "herb": 1, "sect_bell": 1, "heartbeat": 1}

const BUSES := {"Music": "music", "Ambience": "ambience", "Effects": "effects"}   # -> GameSettings.volume
const FADE := 2.0
const VOICES := 8          # effects at the same time
const GAP := 40            # ms before the same effect may sound again
const PITCH := 0.05        # small random difference, so that no two coins ring alike
const LOW := 0.25          # health share below which the heart is heard
## In a crowded fight these give way instead of cutting something else off.
const CHATTER := ["swing", "sword_hit", "blunt_hit", "qi_shot", "qi_burst", "growl", "block"]

## Buttons sound like wood, except where their words say what they do.
const WORDS := [["Write a letter", "letter"], ["Give ", "gift"], ["Send a gift", "gift"], ["Read on", "read_on"], ["Search", "herb"],
	["Use ", "pill"], ["Swallow ", "pill"], ["Begin", "seal"],
	["Take ", "seal"], ["Hand in", "seal"], ["Write your name", "seal"], ["Close", "close"], ["Leave", "close"], ["Cancel", "close"], ["Back", "close"]]

## What a region sounds like: [music, surroundings]; a place of its own comes first.
const PLACES := {"qingxu_sect": ["sect", "birds"], "xuanji_sect": ["heights", "wind"], "xuesha_sect": ["marsh", "marsh"],
	"qinghe_city": ["qinghe", "river"], "willow_ferry": ["qinghe", "river"], "hunters_camp": ["forest", "fire"],
	"spirit_spring": ["forest", "river"],
	"qinghe": ["qinghe", "birds"], "baishou": ["forest", "birds"], "yunmu": ["heights", "wind"], "xuezhao": ["marsh", "marsh"],
	"wanbao": ["wanbao", "crowd"]}
## What a part in a picture sounds like; the first one that is in the picture counts.
const PARTS := [["sky_storm", "rain"], ["obj_campfire", "fire"], ["fx_flame", "fire"], ["fx_blaze", "fire"], ["ground_marsh", "marsh"],
	["fx_fall", "river"], ["ground_water", "river"], ["obj_boat", "river"], ["obj_boat_small", "river"], ["fx_snow", "wind"]]
const NIGHT := ["sky_night", "fx_moon", "fx_stars", "obj_window_moon"]
const TAVERN := ["ev_tavern_gossip", "ev_hunters_tale", "ev_pleasure_house"]

## Faces add up; at 2 the music of an event turns. (Mood.KEYS)
const HEART := {"weep": ["sad", 2.0], "hollow": ["sad", 2.0], "sad": ["sad", 1.0], "bitter": ["sad", 0.5], "pain": ["tense", 1.0],
	"love": ["tender", 2.0], "warm": ["tender", 1.0], "shy": ["tender", 1.0], "moved": ["tender", 0.5],
	"terror": ["tense", 2.0], "threat": ["tense", 2.0], "rage": ["tense", 2.0], "fear": ["tense", 1.0], "hurt": ["tense", 1.0]}
## What an event starts with: its kind in ink/events_index.json. The others keep the music of the place.
const KINDS := {"ambush": "tense", "fight": "tense", "dark": "tense", "realm": "tense", "bounty": "tense", "adult": "tender"}

static var me: Sound
static var testing := false       # test_sound.gd: make the node without a window too
static var bank := {}             # path -> stream, or null for a file that is not there

var tune := ""                    # what is asked for, also when its file is missing
var air := ""
var heart := {}                   # the faces of this event so far
var turned := 0                   # how often the music has turned in it
var played: Array = []            # the last effects, newest at the end (tests)
var _decks := {}                  # "Music" / "Ambience" -> [the player that is heard, the one that fades out]
var _voices: Array[AudioStreamPlayer] = []
var _last := {}                   # effect -> ms
var _at := {}                     # piece -> second where it stopped
var _frame := -1                  # frame of the last effect
var _loc := ""
var _purse := -1
var _life: Life
var _beat := 0.0
var _away := false

# ---------------------------------------------------------------- the node
## Every screen calls this through Controls.ensure().
static func ensure() -> void:
	if is_instance_valid(me) or (DisplayServer.get_name() == "headless" and not testing):
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	me = Sound.new()
	me.name = "Sound"
	me.process_mode = Node.PROCESS_MODE_ALWAYS
	for b in BUSES:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for b in ["Music", "Ambience"]:
		me._decks[b] = [me._player(b), me._player(b)]
	for i in VOICES:
		me._voices.append(me._player("Effects"))
	levels()
	tree.node_added.connect(me._new_node)
	tree.root.add_child.call_deferred(me)   # the root is busy while a scene starts
	me.ready.connect(me._start)

func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p

## Whatever was asked for before the node was in the tree.
func _start() -> void:
	var t := tune
	var a := air
	tune = ""
	air = ""
	music(t)
	ambience(a)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT: _away = true
		NOTIFICATION_APPLICATION_FOCUS_IN: _away = false
		NOTIFICATION_PREDELETE:
			if me == self:
				me = null
				bank.clear()
			return
		_: return
	levels()

## The sliders and the mute switch of the settings; also silent while another window is in front.
static func levels() -> void:
	if not is_instance_valid(me):
		return
	GameSettings.load_once()
	for b in BUSES:
		var v := float(GameSettings.volume[BUSES[b]])
		var bus := AudioServer.get_bus_index(b)
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(v * v, 0.0001)))   # squared: the slider follows the ear
		AudioServer.set_bus_mute(bus, v <= 0.0)
	AudioServer.set_bus_mute(0, GameSettings.muted or me._away)

static func path(kind: String, id: String, take := 0) -> String:
	return "res://audio/%s/%s%s.ogg" % [kind, id, "_%d" % take if take > 0 else ""]

## Every file the game asks for.
static func files() -> Array:
	var out := []
	for m in MUSIC:
		out.append(path("music", m))
	for a in AMBIENCE:
		out.append(path("ambience", a))
	for e in EFFECTS:
		for i in int(EFFECTS[e]):
			out.append(path("effects", e, i + 1 if int(EFFECTS[e]) > 1 else 0))
	return out

static func stream(p: String) -> AudioStream:
	if not bank.has(p):
		bank[p] = load(p) if ResourceLoader.exists(p) else null
		if bank[p] is AudioStreamOggVorbis:
			(bank[p] as AudioStreamOggVorbis).loop = not p.contains("/effects/")
	return bank[p]

# ---------------------------------------------------------------- effects
static func play(id: String, db := 0.0, spread := PITCH) -> void:
	if is_instance_valid(me) and me.is_inside_tree():
		me._play(id, db, spread)

func _play(id: String, db: float, spread: float) -> void:
	var now := Time.get_ticks_msec()
	if not EFFECTS.has(id) or now - int(_last.get(id, -GAP)) < GAP:
		return
	var takes := int(EFFECTS[id])
	var s := stream(path("effects", id, randi_range(1, takes) if takes > 1 else 0))
	var free: AudioStreamPlayer = null
	for v in _voices:
		if not v.playing:
			free = v
			break
	if free == null:
		if id in CHATTER:
			return
		free = _voices[0]
		for v in _voices:   # the one that has sounded longest
			if v.get_playback_position() > free.get_playback_position():
				free = v
	_last[id] = now
	_frame = Engine.get_process_frames()
	played.append(id)
	if played.size() > 32:
		played.pop_front()
	if s == null:
		return
	free.stream = s
	free.volume_db = db
	free.pitch_scale = randf_range(1.0 - spread, 1.0 + spread)
	free.play()

## All buttons, wherever they are made.
func _new_node(n: Node) -> void:
	if n is BaseButton and not (n as BaseButton).pressed.is_connected(_pressed):
		(n as BaseButton).pressed.connect(_pressed.bind(n))

func _pressed(b: BaseButton) -> void:
	if _frame == Engine.get_process_frames():   # what the button did has made its own sound
		return
	var t: String = b.text if b is Button else ""
	for w in WORDS:
		if t.begins_with(w[0]):
			_play(w[1], 0.0, PITCH)
			return
	_play("button", 0.0, PITCH)

func _process(dt: float) -> void:
	_beat -= dt
	var l := Life.current   # spirit stones that come or go: every market, reward and theft in one place
	if l != _life:
		_life = l
		_purse = -1
	if l != null and l.c != null:
		if _purse >= 0 and l.c.spirit_stones != _purse and tune != "seclusion":
			_play("coin", 0.0, PITCH)
		_purse = l.c.spirit_stones

# ---------------------------------------------------------------- music and surroundings
static func music(id: String) -> void:
	if not is_instance_valid(me) or me.tune == id:
		return
	me.tune = id
	me._turn_to("Music", path("music", id) if id != "" else "")

static func ambience(id: String) -> void:
	if not is_instance_valid(me) or me.air == id:
		return
	me.air = id
	me._turn_to("Ambience", path("ambience", id) if id != "" else "")

## Cross-fade. A piece that was heard before goes on where it stopped (a village after a talk), a fight starts anew.
func _turn_to(bus: String, p: String) -> void:
	if not is_inside_tree():
		return
	var deck: Array = _decks[bus]
	var old: AudioStreamPlayer = deck[0]
	var new: AudioStreamPlayer = deck[1]
	if old.playing and old.has_meta("path"):
		_at[old.get_meta("path")] = old.get_playback_position()
	_decks[bus] = [new, old]
	var s := stream(p) if p != "" else null
	new.stop()
	new.stream = s
	new.set_meta("path", p)
	new.volume_linear = 0.0
	if s != null:
		new.play(float(_at.get(p, 0.0)) if not tune in ["fight", "king", "tribulation"] else 0.0)
	for q in deck:
		if q.has_meta("fade"):
			(q.get_meta("fade") as Tween).kill()
	var up := create_tween()
	up.tween_property(new, "volume_linear", 1.0, FADE)
	new.set_meta("fade", up)
	var down := create_tween()
	down.tween_property(old, "volume_linear", 0.0, FADE)
	down.tween_callback(old.stop)
	old.set_meta("fade", down)

## [music, surroundings] of the place where this life is now.
static func of_place(l: Life) -> Array:
	if not l.c.alive:
		return ["death", "wind"]
	var loc := l.c.location
	var L := l.here()
	var reg := String(L.get("region", ""))
	var out: Array = PLACES.get(loc, PLACES.get(reg, ["", ""])).duplicate()
	if World.burned(l, loc):
		return ["sad", "fire"]
	if String(L.get("kind", "")) == "realm":
		return ["tense", "wind"]
	if World.tide_active(l) and reg in ["qinghe", "baishou"] and String(L.get("kind", "")) != "sect":
		out[0] = "tense"
	return out

static func place(l: Life) -> void:
	if not is_instance_valid(me) or l == null or l.c == null:
		return
	me.heart.clear()
	var t := of_place(l)
	music(t[0])
	ambience(t[1])
	if l.c.location != me._loc:
		if me._loc != "" and String(l.here().get("kind", "")) == "sect" and l.c.alive:
			play("sect_bell")
		me._loc = l.c.location

## [music or "", surroundings or ""] of a picture put together from parts (data/places.json): its hour and its weather.
static func of_picture(pic: Dictionary, cg := "") -> Array:
	var parts: Array = (pic.get("layers", []) as Array).map(func(d): return String(d.p))
	var night := parts.any(func(p): return p in NIGHT)
	var a := ""
	for p in PARTS:
		if p[0] in parts:
			a = p[1]
			break
	if cg in TAVERN:
		return ["evening", "crowd"]
	if a == "" and night:
		a = "night"
	return ["evening" if night else "", a]

## An event opens: what it starts with, by its kind.
static func event(kind: String) -> void:
	if not is_instance_valid(me):
		return
	me.heart.clear()
	me.turned = 0
	play("open")
	if KINDS.has(kind):
		me.turned = 1
		music(KINDS[kind])

## The picture of an event: the surroundings always follow it, the music only while no feeling has taken over.
static func scene(pic: Dictionary, cg := "") -> void:
	if not is_instance_valid(me):
		return
	var t := of_picture(pic, cg)
	if t[1] != "":
		ambience(t[1])
	if t[0] != "" and me.turned == 0:
		music(t[0])

## The faces of a paragraph ("you=fear, 0=cold"). The music turns at most twice in one event.
static func feel(tag: String) -> void:
	if not is_instance_valid(me):
		return
	var to := weigh(me.heart, tag)
	if to != "" and to != me.tune and me.turned < 2:
		me.turned += 1
		music(to)

static func weigh(sum: Dictionary, tag: String) -> String:
	for pair in tag.split(","):
		var h: Array = HEART.get(pair.get_slice("=", 1).strip_edges(), [])
		if not h.is_empty():
			sum[h[0]] = float(sum.get(h[0], 0.0)) + float(h[1])
	var best := ""
	for k in sum:
		if float(sum[k]) >= 2.0 and (best == "" or float(sum[k]) > float(sum[best])):
			best = k
	if best != "":
		sum.clear()
	return best

## The pages of the opening.
static func page(id: String, pic: Dictionary) -> void:
	music({"fall": "sad", "tear": "sad", "later": "qinghe"}.get(id, "last_night"))
	ambience(String(of_picture(pic)[1]))
	play("sect_bell" if id == "army" else ("lightning" if id == "tear" else "page"))

## A breakthrough, or work in the workshop.
static func outcome(ok: bool) -> void:
	play("breakthrough" if ok else "failure", 0.0, 0.0)

# ---------------------------------------------------------------- fights
static func of_fight(o: Dictionary) -> String:
	if String(o.get("mode", "")) == "tribulation":
		return "tribulation"
	if String(o.get("fight", "")).begins_with("king") or String(o.get("mode", "")) == "duel_elder" or o.get("prologue", false):
		return "king"
	return "fight"

static func fight(o: Dictionary) -> void:
	music(of_fight(o))
	ambience("rain" if String(o.get("mode", "")) == "tribulation" else "")

static func fight_over(result: String) -> void:
	music("")
	play("victory" if result == "victory" else ("defeat" if result in ["defeat", "captured"] else "close"), 0.0, 0.0)

static func swing(a: Actor) -> void:
	play("qi_shot" if String(a.basic_spec.get("form", "")) in ["palm", "finger", "spell"] else "swing", -5.0 if a.hero else -12.0)

static func cast(a: Actor) -> void:
	play("growl" if a.kind != "human" and not a.hero and String(a.basic_spec.get("form", "")) == "" else "qi_burst", -2.0 if a.hero else -7.0)

static func hit(victim: Variant, src: Variant, dealt: float) -> void:
	if victim is Actor and (victim as Actor).hero:
		play("hurt", -3.0)
	var form := String((src as Actor).basic_spec.get("form", "")) if src is Actor else ""
	play("sword_hit" if form in ["sword", "saber", "spear"] else "blunt_hit", clampf(-12.0 + dealt * 0.2, -12.0, 0.0))

## The words that jump up in a fight ("Shield 12").
static func word(text: String) -> void:
	if text.get_slice(" ", 0) in ["Neutralize", "Shield", "Reflect", "Swallowed"]:
		play("block", -4.0)

## Asked a few times in a second: the heart of whoever is close to death.
static func danger(a: Actor, on: bool) -> void:
	if is_instance_valid(me) and on and is_instance_valid(a) and a.alive() and a.hp < a.max_hp * LOW and me._beat <= 0.0:
		me._beat = 1.0
		play("heartbeat", 0.0, 0.0)

# ---------------------------------------------------------------- thanks
## Who made what, for the title screen (data/credits.json, written by tools/sound/prepare.py). "" while there is nothing.
static func credits() -> String:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/credits.json"))
	var out := []
	for e in (d.get("sound", []) if d is Dictionary else []):
		out.append("\"%s\" by %s · %s\n%s%s" % [e.title, e.author, e.licence, e.page, "" if String(e.get("changes", "")) == "" else "\nChanged: " + String(e.changes)])
	return "\n\n".join(out)
