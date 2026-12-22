class_name PersonPortrait
extends Control
## A portrait built from kit parts (DESIGN/22, L1.4). close = head only, for lists.

const SHADER := preload("res://shaders/kit_portrait.gdshader")
const CLOSE := Rect2(100, 0, 440, 640)   # of the 624x912 frame

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_person(p: Dictionary, age: float, lifespan: float, robe_col: Array = [], close := false) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	for l in PersonLook.portrait(p, age, lifespan, robe_col):
		var r := TextureRect.new()
		var tex: Texture2D = load(l.tex)
		if close:
			var a := AtlasTexture.new()
			a.atlas = tex
			a.region = CLOSE
			tex = a
		r.texture = tex
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		var m := ShaderMaterial.new()
		m.shader = SHADER
		m.set_shader_parameter("mode", {"mul": 0, "hair": 1, "robe": 2}[l.mode])
		m.set_shader_parameter("col", Vector3(l.col[0], l.col[1], l.col[2]) if l.col is Array else Vector3(l.col.r, l.col.g, l.col.b))
		r.material = m
		add_child(r)
