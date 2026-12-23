class_name Afar
extends RefCounted
## DESIGN/40 §6 (L6): what you can do for or against somebody who is not here. State: life.world.post = [{to, due, back}],
## sponsor = {soul: stones a month}, heads = [{id, pay, until}].

const LETTER_PAUSE := 60.0

static func known(l: Life) -> Array:
	var out := Souls.living(l).filter(func(p): return float(p.met) >= 0.0)
	out.sort_custom(func(a, b): return Bonds.opinion(l, a) > Bonds.opinion(l, b))
	return out

static func days(l: Life, p: Dictionary) -> int:
	return maxi(1, int(WorldMap.route(l.c.location, p.loc).get("days", 30)))

static func letter_block(l: Life, p: Dictionary) -> String:
	var w := ceili(float(p.get("letter_day", -1000.0)) + LETTER_PAUSE - l.c.day)
	return "in %d days" % w if w > 0 else ""

static func letter(l: Life, p: Dictionary) -> String:
	if letter_block(l, p) != "":
		return ""
	p["letter_day"] = l.c.day
	if not l.world.has("post"):
		l.world["post"] = []
	var d := days(l, p)
	l.world.post.append({"to": p.id, "due": l.c.day + d * 2.0 + 2.0})
	return "You write, and tear it up, and write again. In the end it is only half a page. The courier puts it into his bag. The road to %s takes %d day%s." % [WorldMap.loc(p.loc).get("name", ""), d, "" if d == 1 else "s"]

static func send(l: Life, p: Dictionary) -> String:
	var n := Bonds.gift_size(p) * 2
	if l.c.spirit_stones < n + 5:
		return ""
	l.c.spirit_stones -= n + 5
	p.stones = int(p.stones) + n
	var often := (p.get("mem", []) as Array).filter(func(m): return m[2] == "me" and m[1] == "favour" and l.c.day - float(m[0]) < 180.0).size()
	Bonds.remember(l, p, "favour", "me", "A courier brought %d spirit stones and your greetings." % n, maxf(0.15, 0.9 - 0.4 * often))
	return "The courier counts the stones twice, seals the box and bows. \"It will arrive, honoured cultivator. Our house has not lost a box in forty years.\""

# ---------------------------------------------------------------- a sponsored disciple
static func sponsor_size(p: Dictionary) -> int:
	return 10 * int(p.realm) * int(p.realm)

static func sponsored(l: Life, p: Dictionary) -> bool:
	return (l.world.get("sponsor", {}) as Dictionary).has(p.id)

static func sponsor(l: Life, p: Dictionary, on: bool) -> void:
	if not l.world.has("sponsor"):
		l.world["sponsor"] = {}
	if on:
		l.world.sponsor[p.id] = sponsor_size(p)
	else:
		l.world.sponsor.erase(p.id)

# ---------------------------------------------------------------- a price on a head
static func head_price(p: Dictionary) -> int:
	return roundi(120.0 * pow(int(p.realm), 2.4) / 10.0) * 10

static func has_price(l: Life, p: Dictionary) -> bool:
	return (l.world.get("heads", []) as Array).any(func(h): return h.id == p.id)

static func put_price(l: Life, p: Dictionary) -> bool:
	var n := head_price(p)
	if l.c.spirit_stones < n or has_price(l, p):
		return false
	l.c.spirit_stones -= n
	if not l.world.has("heads"):
		l.world["heads"] = []
	l.world.heads.append({"id": p.id, "pay": n, "until": l.c.day + 720.0})
	People.shift(l, "ruthless", 8.0)
	return true

# ---------------------------------------------------------------- a month
static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	for x in (l.world.get("post", []) as Array).duplicate():
		if day < float(x.due):
			continue
		l.world.post.erase(x)
		var p := Souls.get_soul(l, x.to)
		if p.is_empty() or p.has("died"):
			l.news.append("Your letter comes back unopened. On the cover somebody has written: \"Too late.\"")
			continue
		Bonds.remember(l, p, "respect", "me", "You wrote a letter.", 0.9)
		if Love.bond(p) != "":
			Love.warm(l, p, "me", 5.0)
		l.news.append(reply(l, p))
	for id in (l.world.get("sponsor", {}) as Dictionary).keys():
		var p := Souls.get_soul(l, id)
		var n := int(l.world.sponsor[id])
		if p.is_empty() or p.has("died") or l.c.spirit_stones < n:
			l.world.sponsor.erase(id)
			continue
		l.c.spirit_stones -= n
		p.stones = int(p.stones) + n
		p.prog = minf(1.0, float(p.prog) + 0.35 / Souls.months_for(p))
		if int(l.world.souls.m) % 12 == 0:
			Bonds.remember(l, p, "favour", "me", "Your stones came every month, for a whole year.", 1.2)
	for h in (l.world.get("heads", []) as Array).duplicate():
		var p := Souls.get_soul(l, h.id)
		if p.is_empty() or p.has("died") or day > float(h.until):
			l.world.heads.erase(h)
			continue
		var able := Souls.living(l).filter(func(q): return q.id != p.id and Souls.power(q) > Souls.power(p) - 1.0 and int(q.nat[2]) < 10 and int(q.nat[0]) < 20 and int(q.bonds.get(p.id, 0)) < 20)
		if able.is_empty() or r.randf() > 0.14:
			continue
		_hunt(l, h, p, able[r.randi() % able.size()], day, r)

static func _hunt(l: Life, h: Dictionary, p: Dictionary, q: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	l.world.heads.erase(h)
	var a := Souls.power(q) + r.randf_range(-3.0, 3.0)
	var b := Souls.power(p) + r.randf_range(-3.0, 3.0)
	var known: bool = r.randf() < 0.4
	if a > b:
		q.stones = int(q.stones) + int(h.pay)
		Souls._note(q, day, "earned the price on the head of %s" % p.name)
		Souls._die(l, p, day, "a hunter named %s" % q.name)
		l.news.append("A small box from Wanbao: a lock of hair, and a receipt. %s is dead." % p.name)
	else:
		q.inj = 160.0
		Souls._note(p, day, "survived an attack by a paid hunter, %s" % q.name)
		l.news.append("The hunter you paid for has failed. %s lives, and is asking questions." % p.name)
		known = known or r.randf() < 0.5
		if known:
			Bonds.remember(l, p, "harm", "me", "You put a price on %s head." % ("her" if p.g == "female" else "his"), 2.6, day)
	if known:
		Deeds.add(l, "price", "me", p.id, -20.0, 4.0, "wanbao_city", day)
		for s in Souls.living(l):
			if p.has("died") and int(s.bonds.get(p.id, 0)) >= 45:
				Bonds.remember(l, s, "murder", "me", "You paid for the death of %s." % p.name, 1.0, day)

## An answer in their own tone.
static func reply(l: Life, p: Dictionary) -> String:
	var line: String = {"proud": "I have better things to do than to write letters. But yours was not badly written.", "humble": "I have read your letter to everybody here, and then once more alone.", "calm": "The tea is good this year. Come when you can.",
		"hot": "Why do you write? Come here! We will drink until the innkeeper cries!", "cunning": "I knew that you would write today. No, I will not say how.", "ruthless": "I am alive. I hope you are, too.", "loyal": "Say one word, and I will be there.",
		"honest": "I was worried about you. Now I am less worried."}.get(Souls.leaning(p), "It was good to read your hand again.")
	var how: String = {"heal": " I am still in bed, but it is getting better.", "break": " Soon I will go behind the door. Think of me.", "travel": " I am on the road, as always.", "earn": " If only everything were not so expensive!"}.get(String(p.goal.id), "")
	return "A letter from %s: \"%s%s\"" % [p.name, line, how]
