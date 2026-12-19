shader_type canvas_item;
// Painted effect sprites (Civitai): drawn as-is, tinted/faded by the instance colour.
varying vec4 v_col;
void vertex() { v_col = COLOR; }
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	COLOR = vec4(t.rgb * v_col.rgb, t.a * v_col.a);
}
