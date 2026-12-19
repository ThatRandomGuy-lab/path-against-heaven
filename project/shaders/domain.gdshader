shader_type canvas_item;
// Ink Mountain Domain: swirling black/grey/white ink with crimson veins, soft round edge.
uniform vec4 tint : source_color = vec4(0.75, 0.15, 0.25, 1.0);
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; } return v; }
void fragment() {
	vec2 c = UV - 0.5;
	float d = length(c) * 2.0;
	float ang = atan(c.y, c.x);
	float swirl = TIME * 0.25;
	vec2 q = vec2(cos(ang + swirl * (1.5 - d)), sin(ang + swirl * (1.5 - d))) * d * 3.0;
	float n = fbm(q * 1.6 + vec2(TIME * 0.05, 0.0));
	float bands = smoothstep(0.35, 0.65, sin(n * 9.0 + d * 6.0) * 0.5 + 0.5);
	vec3 col = mix(vec3(0.16, 0.16, 0.17), vec3(0.82, 0.81, 0.77), bands);
	float vein = smoothstep(0.48, 0.5, fract(n * 5.0)) * smoothstep(0.55, 0.5, fract(n * 5.0));
	col = mix(col, tint.rgb, vein * 0.7);
	float edge = smoothstep(1.0, 0.82, d);
	float ring = smoothstep(0.86, 0.95, d) * smoothstep(1.0, 0.95, d);
	col = mix(col, vec3(0.05), ring);
	COLOR = vec4(col, (edge * 0.42 + ring * 0.5) * COLOR.a);
}
