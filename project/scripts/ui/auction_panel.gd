class_name AuctionPanel
extends Control
## DESIGN/28 c: the hall of the Jade Hammer Auction House. Before the sale: the list of goods, who comes, your own finds.
## On the day: the thing on the stage, the bidders in a row, the price, and your three buttons.

signal closed

const DARK := Color(0.15, 0.1, 0.08)
const RED := Color(0.4, 0.12, 0.07)
const PALE := Color(0.33, 0.27, 0.21)
const GREEN := Color(0.12, 0.33, 0.16)
const LEFT_W := 470.0
const RIGHT_W := 1300.0

var life: Life
var left: VBoxContainer
var crowd: HBoxContainer
var box: VBoxContainer
var bar: HBoxContainer
var head: VBoxContainer   # the price, always in view
var scroll: ScrollContainer
var last_holder := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.parchment())
	panel.position = Vector2(24, 36)
	panel.custom_minimum_size = Vector2(1872, 1008)
	panel.size = Vector2(1872, 1008)
	add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 26)
	panel.add_child(hb)
	var ls := ScrollContainer.new()
	ls.custom_minimum_size = Vector2(LEFT_W + 10, 940)
	ls.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hb.add_child(ls)
	left = _column(LEFT_W)
	ls.add_child(left)
	var right := _column(RIGHT_W)
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.add_child(right)
	crowd = HBoxContainer.new()
	crowd.add_theme_constant_override("separation", 12)
	right.add_child(crowd)
	head = _column(RIGHT_W)
	right.add_child(head)
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(RIGHT_W, 200)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	box = _column(RIGHT_W - 20)
	scroll.add_child(box)
	bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	right.add_child(bar)

func _column(w: float) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(w, 0)
	v.add_theme_constant_override("separation", 9)
	return v

func open(l: Life) -> void:
	life = l
	last_holder = ""
	Auction.sale(l)
	visible = true
	_refresh()

func close_panel() -> void:
	visible = false
	life.autosave()
	closed.emit()

func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if int(Auction.sale(life).at) < 0:   # once the sale runs, only the button leaves
			close_panel()

func _btn(t: String, cb: Callable, parent: Node, off := false) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 62)
	b.add_theme_font_size_override("font_size", Ui.fs(20))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = off
	parent.add_child(b)
	return b

func _t(t: String, parent: Node, size := 20, col := DARK) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l

func _clear(n: Node) -> void:
	for ch in n.get_children():
		n.remove_child(ch)
		ch.queue_free()

func _refresh() -> void:
	for n in [left, crowd, head, box, bar]:
		_clear(n)
	var d := Auction.sale(life)
	_t("Jade Hammer Auction House", left, 30, RED)
	if int(d.at) < 0:
		_before(d)
	else:
		_stage(d)
	await get_tree().process_frame
	await get_tree().process_frame
	scroll.scroll_vertical = 0 if int(d.at) < 0 else 9999   # in the sale: the last words

# ---------------------------------------------------------------- before the sale
func _before(d: Dictionary) -> void:
	var days := Auction.days_left(life)
	_t("The sale is today. The hall fills up." if days <= 0 else "The next sale is in %d day%s." % [days, "" if days == 1 else "s"], left, 22)
	_t("You have %d spirit stones." % life.c.spirit_stones, left)
	_t("Your own finds", left, 28, RED)
	_t("Hand in up to %d. The house keeps a tenth. Second-hand things bring about two thirds of their worth." % Auction.MINE, left, 18, PALE)
	var n := int(d.mine)
	for i in n:
		_t("Handed in: %s" % Auction.lot_name(life, d.lots[i]), left, 20, GREEN)
	if n < Auction.MINE:
		var fs := Auction.finds(life)
		if fs.is_empty():
			_t("You have nothing to spare that anybody would raise a hand for.", left, 18, PALE)
		for f in fs:
			Ui.with_icon(_btn("%s (worth %d)" % [Auction.lot_name(life, f), Auction.worth(f)], func():
				Auction.hand_in(life, f)
				_refresh(), left), Auction.icon(f))
	for k in (d.crowd as Array).size():
		_card(d, k)
	_t("The list of goods", box, 28, RED)
	for it in (d.lots as Array).slice(n):
		_goods(it)
	if days <= 0:
		_btn("Take a seat: the sale begins", _next, bar)
	else:
		_btn("Stay at the inn until the sale (%d day%s)" % [days, "" if days == 1 else "s"], func():
			if life.pass_time(float(days)):
				_refresh()
			else:
				close_panel(), bar)
	_btn("Close", close_panel, bar)

func _goods(it: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	row.add_child(_picture(it, 64.0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)
	_t("%s, worth about %d" % [Auction.lot_name(life, it), Auction.worth(it)], v, 22)
	_t(Auction.lot_text(it), v, 18, PALE)

func _picture(it: Dictionary, sz: float) -> Control:
	var tr := TextureRect.new()
	tr.texture = Ui.item_icon(Auction.icon(it))
	if tr.texture == null and it.kind == "manual":
		tr.texture = load("res://art/icons/forms/%s.png" % it.art.form) if ResourceLoader.exists("res://art/icons/forms/%s.png" % it.art.form) else null
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(sz, sz)
	return tr

# ---------------------------------------------------------------- the sale
func _next() -> void:
	last_holder = ""
	if Auction.next_lot(life):
		_refresh()
	else:
		life.c.add_log("The sale at the Jade Hammer Auction House is over.")
		close_panel()

func _stage(d: Dictionary) -> void:
	var it := Auction.lot(life)
	var b: Dictionary = d.bid
	var many := (d.lots as Array).size()
	_t("Lot %d of %d" % [int(d.at) + 1, many], left, 22, PALE)
	left.add_child(_on_stage(it))
	_t(Auction.lot_name(life, it), left, 28)
	_t(Auction.lot_text(it), left, 20, PALE)
	_t("Worth about %d spirit stones" % Auction.worth(it) + (" (yours)" if it.has("yours") else ""), left, 20)
	_you(b)
	for k in (d.crowd as Array).size():
		_card(d, k)
	var who := String(b.holder)
	var by := "You hold it" if who == "me" else ("Nobody has bid yet" if who == "" else "%s holds it" % String(Auction.bidders(life)[int(d.crowd[int(who)].i)].name))
	if bool(b.over):
		by = "Not sold" if who == "" else ("It is yours" if who == "me" else "Sold to %s" % String(Auction.bidders(life)[int(d.crowd[int(who)].i)].name))
	_t("%d spirit stones · %s" % [int(b.price), by], head, 38, GREEN if who == "me" else RED)
	for ln in (b.log as Array).slice(-6):
		_t(String(ln), box, 22)
	if not bool(b.over):
		_btn("Raise: %d" % Auction.price_next(life), _bid.bind(false), bar, not Auction.can_bid(life))
		_btn("Raise by a lot: %d" % Auction.price_next(life, true), _bid.bind(true), bar, not Auction.can_bid(life, true))
		_btn("Sit back", func():
			Auction.stop(life)
			_done(), bar)
	else:
		_btn("Next: %s" % Auction.lot_name(life, d.lots[int(d.at) + 1]) if int(d.at) + 1 < many else "The sale is over", _next, bar)
		if int(d.at) + 1 < many:
			_btn("Leave the hall", func():
				Auction.close(life)
				close_panel(), bar)

func _bid(big: bool) -> void:
	Auction.bid(life, big)
	_done()

func _done() -> void:
	if bool(Auction.sale(life).bid.over):
		life.autosave()
	_refresh()

## One bidder: face, trade, temper, and what they are doing.
func _card(d: Dictionary, k: int) -> void:
	var p: Dictionary = Auction.bidders(life)[int(d.crowd[k].i)]
	var b: Dictionary = d.bid
	var on := not b.is_empty() and String(b.holder) == str(k)
	var out := not b.is_empty() and not (b.in as Array).has(k)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.custom_minimum_size = Vector2(_card_w(d), 0)
	crowd.add_child(v)
	var face := PersonPortrait.new()
	face.cover = true
	face.show_person(p.look, Town.age(life, p), Town.LIFESPAN, p.dress, true)
	face.feel("calm" if b.is_empty() else ("proud" if bool(b.over) else "greedy") if on else "bitter" if out else "think", true)
	var f := _frame(face, on)
	if out:
		face.modulate = Color(0.55, 0.52, 0.5)
	v.add_child(f)
	_mid(p.name, v, 20, DARK)
	_mid(p.title, v, 16, PALE)
	var note := ""
	if b.is_empty():
		note = String(Auction.TEMPER[p.temper])
	else:
		note = "Holds it" if on else ("Out" if out else Auction.read(life, k))
		if note == "":
			note = String(Auction.TEMPER[p.temper]).get_slice(".", 0)
	_mid(note, v, 16, RED if on else DARK)
	if on:
		_pulse(f, str(k))

## You sit in the first chair.
func _you(b: Dictionary) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.custom_minimum_size = Vector2(_card_w(Auction.sale(life)), 0)
	crowd.add_child(v)
	var face := PersonPortrait.new()
	face.show_hero(life.c, true)
	var on := String(b.holder) == "me"
	face.feel(("joy" if bool(b.over) else "resolve") if on else ("sad" if bool(b.over) else "think"), true)
	var f := _frame(face, on)
	v.add_child(f)
	_mid("You", v, 20, DARK)
	_mid("%d spirit stones" % life.c.spirit_stones, v, 16, PALE)
	_mid("You hold it" if on else " ", v, 16, GREEN)
	if on:
		_pulse(f, "me")

func _card_w(d: Dictionary) -> float:
	var n := (d.crowd as Array).size() + (0 if (d.bid as Dictionary).is_empty() else 1)
	return minf(250.0, (RIGHT_W - 12.0 * (n - 1)) / n)

func _frame(face: PersonPortrait, on: bool) -> PanelContainer:
	var f := PersonPortrait.framed(face, Vector2(0, 236), 6)
	if on:
		(f.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color(0.9, 0.66, 0.16)
	return f

## Whoever has just bid moves for a moment.
func _pulse(f: Control, who: String) -> void:
	if last_holder == who:
		return
	last_holder = who
	f.pivot_offset = Vector2(110, 236)
	var tw := create_tween()
	tw.tween_property(f, "scale", Vector2(1.05, 1.05), 0.1)
	tw.tween_property(f, "scale", Vector2.ONE, 0.18)

## The thing for sale, on its cushion in the painted hall.
func _on_stage(it: Dictionary) -> Control:
	var f := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.2, 0.12, 0.1)
	sb.border_color = Color(0.3, 0.16, 0.1)
	sb.set_border_width_all(4)
	sb.set_content_margin_all(4)
	f.add_theme_stylebox_override("panel", sb)
	var hall := TextureRect.new()
	hall.texture = load("res://art/events/ev_auction.jpg")
	hall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hall.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hall.custom_minimum_size = Vector2(LEFT_W - 8, 330)
	hall.clip_contents = true
	f.add_child(hall)
	var mid := CenterContainer.new()
	f.add_child(mid)
	mid.add_child(_picture(it, 200.0))
	return f

func _mid(t: String, parent: Node, size: float, col: Color) -> void:
	_t(t, parent, size, col).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
