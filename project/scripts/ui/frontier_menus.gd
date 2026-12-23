class_name FrontierMenus
extends RefCounted
## DESIGN/41 §1 (L7): the menus of Hunters' Camp, Cloudmist Town and Puppet Village that no other town has. The rules are in
## Frontier; `h` is the residence, whose dialog, buttons and older menus are used.

const PALE := Color(0.24, 0.18, 0.13)
const RED := Color(0.4, 0.12, 0.07)
## Places that are simply this market.
const STALLS := {"furs": "camp"}

## Opens the menu of a building, or returns false if it is one that every town has.
static func open(h: Control, id: String) -> bool:
	if STALLS.has(id):
		h._open_store(STALLS[id])
		return true
	match id:
		"tower": _tower(h)
		"shrine": _shrine(h)
		_: return false
	return true

## The head of a menu: its name and what you see.
static func _enter(h: Control, id: String, art := "") -> void:
	h._open_dialog(Town.place_name(h.c.location, id))
	if art != "":
		h._art(art, 200)
	h._text(TownVoices.room(h.c.location, id), 21, PALE)

## Something that is done once a month: its text, then back to the menu. The old page is brought up to date behind it.
static func _do(h: Control, id: String, act: Callable) -> void:
	var said: String = act.call()
	h.life.autosave()
	h._refresh()
	if not h.c.alive:
		h._close_dialog()
		h._death_screen()
		return
	h.at_place = id
	h._open_dialog(Town.place_name(h.c.location, id))
	h._text(said, 23)
	h._btn("Go on", func(): h._town_spot(id))
	h._btn("Leave", func():
		h._close_dialog()
		h._news())

static func _deed(h: Control, id: String, text: String, why: String, act: Callable) -> Button:
	var b: Button = h._btn(text + ("" if why == "" else "  (%s)" % why), func(): _do(h, id, act))
	b.disabled = why != ""
	return b

static func _days(l: Life, what: String) -> String:
	var n := Frontier.wait(l, what)
	return "" if n == 0 else "again in %d day%s" % [n, "" if n == 1 else "s"]

# ---------------------------------------------------------------- Hunters' Camp
static func _tower(h: Control) -> void:
	var l: Life = h.life
	_enter(h, "tower")
	h._text(Frontier.tide_text(l), 23, RED)
	for g in Frontier.grounds(l):
		h._text("%s: %s" % g, 20)
	_deed(h, "tower", "Stand watch for three nights — the camp pays %d spirit stones" % Frontier.WATCH_PAY, _days(l, "watch"), func(): return Frontier.watch(l)).name = "watch"
	h._btn("Leave", h._close_dialog)

static func _shrine(h: Control) -> void:
	var l: Life = h.life
	_enter(h, "shrine")
	_deed(h, "shrine", "Lay a Beast Bone on the pile and say thank you", Frontier.bone_block(l), func(): return Frontier.give_bone(l)).name = "bone"
	h._btn("Leave", h._close_dialog)
