class_name Story
extends RefCounted
## DESIGN/32: the main story "Three Disciples". It never forces the player: a scene comes at a quiet moment at home,
## some days after the last one, and nothing in the world waits for it. State in life.world.story:
## {"last": day of the last scene, "seen": [ids], "night": answers of the opening, "over": ending or ""}.
## The scenes are Ink events with `# trigger: story`; when they may come is written here.

## id · chapter · days since the last scene · condition (Director.cond_ok) · the memory shown on the Gem page
const BEATS := [
	["gem_awakening", 0, 0, "", "A dream of nine burning mountains. In the morning you held the Heaven-Mending Gem in your hand."],
	["gem_burning_night", 1, 10, "month() >= 11", "On the longest night the world burns a doll of straw, and the doll is you."],
	["gem_statue", 1, 6, "sect != \"\" and rank != \"guest\"", "The saint on the altar has the face of your disciple."],
	["gem_first_form", 1, 30, "ladder >= 5", "A woodcutter's son, a wooden sword, and the first form."],
	["gem_hunger", 1, 40, "ladder >= 8", "The gem is hungry. It drank a whole herb garden in one night."],
	["gem_grey_robe", 1, 40, "ladder >= 10", "A man in a grey robe looked straight at you, and the gem turned cold."],
	["gem_four_cups", 2, 20, "realm >= 2", "There were four cups on the tray. Three disciples, and one more."],
	["keep_sword", 2, 0, "realm >= 2 and realm_done(\"ancient_shrine\")", "Gu Yunshan kept the wooden sword you cut for him."],
	["keep_mirror", 2, 0, "realm >= 2 and realm_done(\"fallen_abode\")", "Luo Xuanyin left a shard of a mirror. Somebody moves in it."],
	["keep_lamp", 2, 0, "realm >= 2 and realm_done(\"blood_altar\")", "Han Lie lit a lamp to call your soul home. It still burns."],
	["gem_grey_talk", 2, 30, "keepsakes() >= 2", "The man in grey called you Master."],
	["gem_scratched_name", 2, 30, "keepsakes() >= 3", "The fourth name on the tablet is Ning Yu."],
	["mirror_speaks", 3, 20, "realm >= 3 and saw(\"gem_scratched_name\")", "They came to beg you, and one voice stood between you and them."],
	["settle_choice", 3, 30, "saw(\"mirror_speaks\")", "The man who sells people to the grey robe sits in the hall of a great sect."],
	["grey_face", 3, 40, "saw(\"settle_choice\")", "Ning Yu wears the faces of the lost."],
	["gem_remembers", 3, 20, "saw(\"grey_face\")", "He asked you for a cure, and you lied to him."],
	["road_to_tianhen", 4, 20, "realm >= 4 and saw(\"gem_remembers\")", "Gu Yunshan holds up the sky. The last night ends where it began."],
]
const CHAPTERS := ["The Last Night of Jiuchong", "The Statue", "The Fourth Name", "What the Mirror Saw", "The Man Who Holds Up the Sky"]
const KEEPSAKES := {"keep_sword": "The wooden sword 木剑", "keep_mirror": "The mirror shard 镜片", "keep_lamp": "The soul lamp 魂灯"}
const STAGES := [
	["Warm 温", "It draws the Qi of the world and gives it to you pure. The weaker your root, the more it gives."],
	["Mending 补", "It mends what is broken: your injuries heal a quarter faster."],
	["Remembering 忆", "Once a year it gives back an insight of the Jiuchong Sovereign."],
	["Opening 开", "Something inside the gem begins to open. (Later)"],
]

static func state(l: Life) -> Dictionary:
	if not l.world.has("story"):
		l.world["story"] = {"last": -1000.0, "seen": [], "night": {}, "over": ""}
	return l.world.story

static func begin(l: Life, night: Dictionary) -> void:
	state(l)["night"] = night.duplicate()
	l.autosave()

## A life from before the main story: the gem has been in it all along.
static func adopt(l: Life) -> void:
	if not l.world.has("story"):
		(state(l).seen as Array).append("gem_awakening")
		state(l)["last"] = l.c.day

static func saw(l: Life, id: String) -> bool:
	return l.world.has("story") and (state(l).seen as Array).has(id)

static func keepsakes(l: Life) -> int:
	return KEEPSAKES.keys().filter(func(k): return saw(l, k)).size()

## The next scene that may come now ("" if none): the first unseen one whose time and condition fit.
static func next(l: Life) -> String:
	var s := state(l)
	for b in BEATS:
		if (s.seen as Array).has(b[0]) or not Director.index().has(b[0]):
			continue
		if b[0] != "gem_awakening" and not saw(l, "gem_awakening"):
			return ""
		if l.c.day - float(s.last) >= float(b[2]) and Director.cond_ok(l, String(b[3])):
			return String(b[0])
	return ""

## The same, and it counts as played.
static func take(l: Life) -> String:
	if not l.c.alive or not l.world.has("story") or l.cave_here().is_empty():
		return ""
	var id := next(l)
	if id != "":
		var s := state(l)
		(s.seen as Array).append(id)
		s["last"] = l.c.day
	return id

## The chapter you are in: the highest one with a scene you have seen.
static func chapter(l: Life) -> int:
	var c := 0
	for b in BEATS:
		if saw(l, b[0]):
			c = maxi(c, int(b[1]))
	return c

## [[chapter title, [memory, ...]], ...] for the Gem page.
static func memories(l: Life) -> Array:
	var out := []
	for i in CHAPTERS.size():
		var m := []
		for b in BEATS:
			if int(b[1]) == i and saw(l, b[0]):
				m.append(b[4])
		if not m.is_empty():
			out.append([CHAPTERS[i], m])
	return out

## Where the gem pulls: one line for the Gem page.
static func pull(l: Life) -> String:
	if not saw(l, "gem_awakening"):
		return "The gem has not called you yet."
	if String(state(l).over) != "":
		return "The gem is quiet. The story of the last night is over."
	if l.c.realm < 2:
		return "The gem is quiet and drinks Qi. More of your memory will return when you are stronger."
	if not saw(l, "gem_scratched_name"):
		var left := []
		for k in [["keep_sword", "the Ancient Shrine in Qinghe"], ["keep_mirror", "the Fallen Immortal's Cave Abode in the Yunmu Mountains"], ["keep_lamp", "the Blood Altar in the Xuezhao Marsh"]]:
			if not saw(l, k[0]):
				left.append(k[1])
		if not left.is_empty():
			return "The gem pulls you towards %s." % (left[0] if left.size() == 1 else ", ".join(left.slice(0, -1)) + " and " + left[-1])
	if l.c.realm < 3:
		return "Sword, mirror and lamp are together. The shard will speak when your core has formed."
	if l.c.realm < 4:
		return "The gem remembers. The road to the Tianhen opens to a Nascent Soul."
	return "The gem pulls you upwards, towards the scar in the sky."

## How it ended: "mend" (the gem closed the sky), "keep", "ning" (Ning Yu holds it with the gem).
static func finish(l: Life, how: String) -> void:
	state(l)["over"] = how
	var k: float = {"mend": 0.6, "ning": 0.6, "keep": 1.25}.get(how, 1.0)   # the gem is gone, or it grows on
	l.c.seed_base *= k
	l.c.seed_mult *= k

## The Qi of the whole world: richer once the sky is mended, slowly running out while it is not.
static func world_qi(l: Life) -> float:
	return {"mend": 1.5, "ning": 1.3, "keep": 0.95}.get(String((l.world.get("story", {}) as Dictionary).get("over", "")), 1.0)

## Remembering: from Core Formation the gem gives back one insight of the Sovereign a year.
static func month(l: Life) -> void:
	if not l.world.has("story") or l.c.realm < 3 or not saw(l, "gem_awakening") or not has_gem(l):
		return
	var s := state(l)
	if l.c.day - float(s.get("insight", -1000.0)) < Cultivation.DAYS_PER_YEAR:
		return
	s["insight"] = l.c.day
	var b: float = GoldenCore.lesson_bar(l.c) * 0.1
	l.c.base += b
	l.news.append("The gem gives back an insight of the Jiuchong Sovereign (+%d cultivation base)." % roundi(b))

## Do you still carry the gem?
static func has_gem(l: Life) -> bool:
	return String(state(l).over) in ["", "keep"]

static func stage(l: Life) -> int:
	return clampi(l.c.realm, 1, 4)

## Mending: injuries heal faster from Foundation Establishment.
static func heal_rate(l: Life) -> float:
	return 1.25 if l.c.realm >= 2 and saw(l, "gem_awakening") else 1.0
