class_name ArenaLight
extends CanvasLayer
## V3 (DESIGN/43): the light over a fight: sun rays, drifting leaves (or ash, or rain), dark corners. Never touches the rules.
var t := 0.0
var ray := Color(1.0, 0.9, 0.6, 0.75)        # alpha 0 = no sun
var warm := Color(1.0, 0.82, 0.45, 0.24)
var edge := Color(0.02, 0.07, 0.10, 0.72)
var leaf := [Color("b7d75a"), Color("e8b04a"), Color("7fbf5a")]
var storm := false                          # rain, and lightning far away
var _flash: ColorRect
var rays: Array = []
var leaves: Array = []
var pic: Control
func _ready() -> void:
	layer = 0
	var v := ColorRect.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type canvas_item;\nvoid fragment(){ vec2 c=UV-vec2(0.5,0.5); float d=length(c*vec2(1.0,1.05)); float k=smoothstep(0.36,0.85,d); COLOR=vec4(%f,%f,%f,k*%f);}" % [edge.r, edge.g, edge.b, edge.a]
	v.material = m
	add_child(v)
	for i in (3 if ray.a > 0.0 else 0):
		var s := Sprite2D.new()
		s.texture = load("res://art/scene/fx_rays.png")
		var a := CanvasItemMaterial.new(); a.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		s.material = a; s.centered = false
		s.position = Vector2(-420 + i * 620, -260); s.rotation = -0.28; s.scale = Vector2(1.3, 1.6)
		s.modulate = ray
		add_child(s); rays.append(s)
	var w := TextureRect.new()   # warm light from the upper left
	var gt := GradientTexture2D.new(); gt.gradient = Gradient.new()
	gt.gradient.colors = PackedColorArray([warm, Color(warm, 0.0)])
	gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.1, 0.0); gt.fill_to = Vector2(0.95, 0.75)
	w.texture = gt; w.set_anchors_preset(Control.PRESET_FULL_RECT); w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wm := CanvasItemMaterial.new(); wm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; w.material = wm
	add_child(w)
	for i in 26:
		leaves.append([Vector2(randf() * 1920, randf() * 1080), randf_range(20, 60), randf() * TAU, randf_range(4, 8), leaf.pick_random()])
	if storm:
		_flash = ColorRect.new(); _flash.color = Color(0.75, 0.8, 1.0, 0.0); _flash.set_anchors_preset(Control.PRESET_FULL_RECT); _flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_flash)
	pic = Control.new(); pic.set_anchors_preset(Control.PRESET_FULL_RECT); pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.draw.connect(_leaves); add_child(pic)
func _process(dt: float) -> void:
	t += dt
	for i in rays.size(): rays[i].modulate.a = ray.a * (0.55 + 0.19 * sin(t * 0.5 + i * 2.0))
	if storm:
		_flash.color.a = maxf(0.0, _flash.color.a - dt * 1.6)
		if randf() < dt * 0.22: _flash.color.a = 0.32
		pic.queue_redraw()
		return
	for l in leaves:
		l[0] += Vector2(l[1] * 0.8, l[1]) * dt
		if l[0].y > 1100 or l[0].x > 1950: l[0] = Vector2(randf() * 1920 - 200, -20)
	pic.queue_redraw()
func _leaves() -> void:
	if storm:   # rain
		for i in 90:
			var x := fposmod(i * 137.7 - t * 420.0, 2100.0) - 60.0
			var y := fposmod(i * 311.3 + t * (1500.0 + (i % 5) * 160.0), 1180.0) - 60.0
			pic.draw_line(Vector2(x, y), Vector2(x - 9, y + 34), Color(0.75, 0.82, 1.0, 0.28), 1.6)
		return
	for l in leaves:
		pic.draw_set_transform(l[0], l[2] + sin(t * 1.5 + l[2]) * 0.9, Vector2(1, 0.35 + 0.3 * absf(sin(t * 2.0 + l[2]))))
		pic.draw_colored_polygon(PackedVector2Array([Vector2(-l[3], 0), Vector2(0, -l[3] * 0.7), Vector2(l[3], 0), Vector2(0, l[3] * 0.7)]), l[4])
