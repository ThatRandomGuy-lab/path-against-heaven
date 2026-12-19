shader_type canvas_item;
// Props: pull colours toward an ink-wash palette and darken silhouette edges like a brush outline.
uniform float ink = 0.55;
uniform float outline = 0.85;
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float l = dot(t.rgb, vec3(0.3, 0.59, 0.11));
	vec3 inkc = mix(vec3(0.13, 0.14, 0.13), vec3(0.90, 0.89, 0.83), smoothstep(0.05, 0.9, l));
	vec3 c = mix(t.rgb, inkc * mix(vec3(1.0), t.rgb / max(l, 0.05), 0.25), ink);
	vec2 px = TEXTURE_PIXEL_SIZE * 2.0;
	float amin = min(min(texture(TEXTURE, UV + vec2(px.x, 0)).a, texture(TEXTURE, UV - vec2(px.x, 0)).a),
		min(texture(TEXTURE, UV + vec2(0, px.y)).a, texture(TEXTURE, UV - vec2(0, px.y)).a));
	float edge = clamp((t.a - amin) * 2.0, 0.0, 1.0);
	c = mix(c, vec3(0.08, 0.08, 0.08), edge * outline);
	COLOR = vec4(c, t.a);
}
