shader_type canvas_item;
uniform vec3 tone = vec3(1.0);
// Trees and rocks keep their own colours; a little cool shade towards the foot, warm light at the crown.
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	t.rgb *= mix(vec3(1.08, 1.05, 0.92), vec3(0.66, 0.74, 0.86), smoothstep(0.35, 1.0, UV.y));
	t.rgb *= tone;
	COLOR = t;
}
