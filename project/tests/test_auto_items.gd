extends SceneTree
## M1b.2c 1.1 (user note 6): quick items 1-5 work while auto-battle is on without turning it off,
## and auto-battle's low-HP pill rule uses the first slot holding a usable healing item, not a fixed slot 0.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func world(mode: String, sd: int) -> CombatWorld:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup(mode, {"headless": true, "seed": sd, "element": "fire", "form": "sword", "companions": 0, "realm": "fe"})
	return w

func steps(w: CombatWorld, secs: float) -> void:
	var t := 0.0
	while t < secs and w.running:
		w.step(1.0 / 60.0)
		t += 1.0 / 60.0

func make_item(id: String, title: String, short: String, count: int) -> Dictionary:
	return {"id": id, "name": title, "short": short, "count": count}

func _initialize() -> void:
	_test_auto_key()
	_test_manual_key()
	_test_low_hp_picks_healing_slot()
	_test_low_hp_no_healing_item()
	_test_low_hp_slot_zero_regression()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)

# (a) auto-battle on: request_item uses that slot's item, auto stays on, and no repeat without a new press
func _test_auto_key() -> void:
	var wa := world("duel_rival", 101)
	wa.player_auto = true
	var ha: Actor = wa.hero
	var ca0: int = int(ha.items[2].count)
	var ia0: int = int(ha.stats.items)
	wa.request_item(2)
	steps(wa, 1.0 / 60.0)
	check(wa.player_auto, "auto-battle stays on after pressing quick item 3")
	check(int(ha.items[2].count) == ca0 - 1 and int(ha.stats.items) == ia0 + 1, "auto-battle: request_item(2) uses slot 3 (Sharp Edge count %d -> %d)" % [ca0, int(ha.items[2].count)])
	check(ha.buff_t > 0.0, "auto-battle: Sharp Edge Talisman effect applies (buff_t %.1f)" % ha.buff_t)
	check(ha.want_item == -1, "queued item is cleared after use (want_item %d)" % ha.want_item)
	steps(wa, 1.5)
	check(int(ha.items[2].count) == ca0 - 1 and int(ha.stats.items) == ia0 + 1, "auto-battle: no repeat use after the item cooldown without a new press")
	wa.queue_free()

# (b) manual mode: the same request path uses the item and leaves auto off
func _test_manual_key() -> void:
	var wb := world("duel_rival", 102)
	var hb: Actor = wb.hero
	var cb0: int = int(hb.items[2].count)
	wb.request_item(2)
	steps(wb, 1.0 / 60.0)
	check(not wb.player_auto, "manual mode stays manual after request_item")
	check(int(hb.items[2].count) == cb0 - 1 and hb.buff_t > 0.0, "manual mode: request_item(2) uses slot 3 (count %d -> %d)" % [cb0, int(hb.items[2].count)])
	check(hb.want_item == -1, "manual mode: queued item is cleared after use (want_item %d)" % hb.want_item)
	steps(wb, 1.5)
	check(int(hb.items[2].count) == cb0 - 1, "manual mode: no repeat use without a new press")
	wb.queue_free()

# (c) low-HP auto-battle uses a healing item in a non-zero slot, skipping a non-healing item in slot 0
func _test_low_hp_picks_healing_slot() -> void:
	var wc := world("duel_rival", 103)
	wc.player_auto = true
	var hc: Actor = wc.hero
	hc.items = [
		make_item("pill_qi", "Qi Restoring Pill", "Qi Pill", 3),
		make_item("tal_edge", "Sharp Edge Talisman", "Edge", 2),
		make_item("pill_vitality", "Vitality Pill", "Vitality", 2),
		make_item("tal_bind", "Binding Talisman", "Binding", 2),
		make_item("tal_meteor", "Meteor Talisman", "Meteor", 2),
	]
	hc.hp = hc.max_hp * 0.2
	hc.heal_left = 0.0
	hc.item_cd = 0.0
	steps(wc, 1.0 / 60.0)
	check(int(hc.items[2].count) == 1 and hc.heal_left > 0.0, "low HP auto-battle drinks the healing pill in slot 3 (count %d, heal_left %.0f)" % [int(hc.items[2].count), hc.heal_left])
	check(int(hc.items[0].count) == 3 and int(hc.items[1].count) == 2 and int(hc.items[3].count) == 2 and int(hc.items[4].count) == 2, "low HP auto-battle leaves the non-healing items in other slots alone")
	check(int(hc.stats.items) == 1 and wc.player_auto, "low HP auto-battle used one item and auto stays on")
	wc.queue_free()

# (d) low HP with no healing item in any slot: auto-battle does nothing
func _test_low_hp_no_healing_item() -> void:
	var wd := world("duel_rival", 104)
	wd.player_auto = true
	var hd: Actor = wd.hero
	hd.items = [
		make_item("pill_qi", "Qi Restoring Pill", "Qi Pill", 3),
		make_item("tal_edge", "Sharp Edge Talisman", "Edge", 2),
		make_item("tal_bind", "Binding Talisman", "Binding", 2),
		make_item("tal_meteor", "Meteor Talisman", "Meteor", 2),
		make_item("pill_qi", "Qi Restoring Pill", "Qi Pill", 1),
	]
	hd.hp = hd.max_hp * 0.2
	hd.heal_left = 0.0
	hd.item_cd = 0.0
	steps(wd, 0.1)
	var used := int(hd.stats.items)
	var untouched: bool = int(hd.items[0].count) == 3 and int(hd.items[1].count) == 2 and int(hd.items[2].count) == 2 and int(hd.items[3].count) == 2 and int(hd.items[4].count) == 1
	check(used == 0 and untouched and hd.heal_left == 0.0, "low HP with no healing item: auto-battle uses nothing (items used %d)" % used)
	check(wd.player_auto, "auto-battle still on after low HP with no healing item")
	wd.queue_free()

# (e) regression: a healing pill in slot 0 is still drunk when HP is low
func _test_low_hp_slot_zero_regression() -> void:
	var we := world("duel_rival", 105)
	we.player_auto = true
	var he: Actor = we.hero
	he.hp = he.max_hp * 0.2
	he.heal_left = 0.0
	he.item_cd = 0.0
	steps(we, 1.0 / 60.0)
	check(int(he.items[0].count) == 2 and he.heal_left > 0.0, "low HP auto-battle still drinks the pill in slot 1 when it is the only healing item")
	we.queue_free()
