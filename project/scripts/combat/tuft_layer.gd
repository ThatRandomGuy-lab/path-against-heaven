class_name TuftLayer
extends Node2D
## Sparse ink-brush grass tufts drawn in code (static; redrawn only when built).
## Each tuft = 5–9 tapered curved blades in grey-green ink, like a brush flick.

var tufts: Array = []   # {pos, size, blades:[{ang, len, bend, w}], col}

var tint := Color.WHITE   # the arena's own grass
func build(points: Array, rng: RandomNumberGenerator) -> void:
	tufts.clear()
	for p in points:
		var n := rng.randi_range(5, 9)
		var size := rng.randf_range(0.7, 1.3)
		var blades: Array = []
		for i in n:
			var spread := (i - (n - 1) / 2.0) / maxf(1.0, (n - 1) / 2.0)
			blades.append({"ang": -PI / 2 + spread * 0.75 + rng.randf_range(-0.12, 0.12),
				"len": rng.randf_range(26, 46) * size * (1.0 - absf(spread) * 0.35),
				"bend": rng.randf_range(-0.5, 0.5), "w": rng.randf_range(2.2, 3.6) * size})
		var g := rng.randf_range(0.0, 1.0)
		tufts.append({"pos": p, "blades": blades,
			"col": Color(0.34 + 0.2 * g, 0.56 + 0.18 * g, 0.24 + 0.08 * g) * tint})
	queue_redraw()

func _draw() -> void:
	for t in tufts:
		var base: Vector2 = t.pos
		draw_set_transform(base + Vector2(0, 2), 0, Vector2(1, 0.3))
		draw_circle(Vector2.ZERO, 16, Color(0.25, 0.27, 0.22, 0.12))
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		for b in t.blades:
			var pts := PackedVector2Array()
			var left := PackedVector2Array()
			var right := PackedVector2Array()
			var segs := 6
			for s in segs + 1:
				var k := float(s) / segs
				var ang: float = b.ang + b.bend * k * k
				var p: Vector2 = base + Vector2(cos(ang), sin(ang)) * b.len * k
				var w: float = b.w * (1.0 - k)
				var nrm := Vector2(-sin(ang), cos(ang))
				left.append(p + nrm * w * 0.5)
				right.append(p - nrm * w * 0.5)
			right.reverse()
			pts.append_array(left)
			pts.append_array(right)
			draw_colored_polygon(pts, t.col)
