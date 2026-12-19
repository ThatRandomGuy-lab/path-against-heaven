shader_type canvas_item;
// Trails on the pale ink ground: normal blend, tinted, bright inner core.
varying vec4 v_col;
void vertex() { v_col = COLOR; }
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	COLOR = vec4(mix(v_col.rgb, vec3(1.0, 0.95, 0.8), t.r * 0.45), t.a * v_col.a);
}
