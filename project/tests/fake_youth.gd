extends RefCounted
## Stand-in youth faces for tests and pictures while the real ones (DESIGN/25) are not painted: a plain drawn oval with
## eyes, put into the resource cache under the real file names. Real art is never replaced. off() takes them away.
const IDS := {"male": ["calm", "rough"], "female": ["calm", "proud"]}
static var _held := []

static func on(only := "") -> void:
	for g in IDS:
		for id in IDS[g]:
			if only == "" or only == id:
				_put(PersonLook.ART % [g, "face_%s_youth" % id], _face(id))
				_put(PersonLook.ART % [g, "face_%s_youth_iris" % id], _iris())

static func off() -> void:
	for t in _held:
		t.take_over_path("")
	_held.clear()

static func real() -> bool:
	return _held.is_empty() and PersonLook.youth_face("male", "calm")

static func _put(path: String, im: Image) -> void:
	if ResourceLoader.exists(path):
		return
	var t := ImageTexture.create_from_image(im)
	t.take_over_path(path)
	_held.append(t)

static func _oval(im: Image, c: Vector2, r: Vector2, col: Color) -> void:
	for y in range(int(c.y - r.y), int(c.y + r.y)):
		var w := r.x * sqrt(maxf(0.0, 1.0 - pow((y - c.y) / r.y, 2)))
		im.fill_rect(Rect2i(int(c.x - w), y, int(w * 2), 1), col)

static func _face(id: String) -> Image:
	var im := Image.create(624, 912, false, Image.FORMAT_RGBA8)
	im.fill_rect(Rect2i(252, 500, 124, 190), Color(0.86, 0.68, 0.56))
	_oval(im, Vector2(314, 380), Vector2(150, 200), Color(0.97, 0.84, 0.74))
	for x in [252, 372]:
		_oval(im, Vector2(x, 395), Vector2(28, 14), Color.WHITE)
		im.fill_rect(Rect2i(x - 30, 352 if id == "calm" else 346, 60, 8 if id == "calm" else 14), Color(0.15, 0.1, 0.1))
	im.fill_rect(Rect2i(284, 505, 56, 5), Color(0.6, 0.35, 0.3))
	return im

static func _iris() -> Image:
	var im := Image.create(624, 912, false, Image.FORMAT_RGBA8)
	for x in [252, 372]:
		_oval(im, Vector2(x, 395), Vector2(13, 13), Color(0.9, 0.9, 0.9))
	return im
