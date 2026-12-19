shader_type canvas_item;
// Enemy bullets: white-hot core (texture R), coloured body, dark outline ring (texture G) for readability.
varying vec4 v_col;
void vertex() { v_col = COLOR; }
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec3 c = mix(v_col.rgb, vec3(1.0), t.r);
	c = mix(c, v_col.rgb * 0.25, t.g);
	COLOR = vec4(c, t.a * v_col.a);
}
