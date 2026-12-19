shader_type canvas_item;
render_mode blend_add;
// Player/ally projectiles and trails: additive glow; white-hot core from texture R.
varying vec4 v_col;
void vertex() { v_col = COLOR; }
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec3 c = mix(v_col.rgb, vec3(1.0), t.r * 0.8);
	COLOR = vec4(c, t.a * v_col.a);
}
