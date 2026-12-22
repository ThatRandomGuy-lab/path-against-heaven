shader_type canvas_item;
// The key-coloured art (DESIGN/18): robes are painted teal and hair solid blue, so both take any colour in code.
// Looks.recolour() in scripts/core/looks.gd is the same rule for baked images: change both together.
uniform vec3 robe = vec3(0.0, 1.0, 1.0);   // target hue 0..1, saturation factor, value factor
uniform bool robe_on = false;
uniform vec3 hair = vec3(0.16, 0.15, 0.19);
uniform bool hair_on = false;
varying vec4 vc;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-6)), d / (q.x + 1e-6), q.x);
}
vec3 hsv2rgb(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), c.y);
}

void vertex() { vc = COLOR; }

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec3 h = rgb2hsv(t.rgb);
	if (robe_on) {
		float k = smoothstep(0.385, 0.415, h.x) * (1.0 - smoothstep(0.535, 0.555, h.x)) * smoothstep(0.12, 0.24, h.y);
		t.rgb = mix(t.rgb, hsv2rgb(vec3(robe.x, clamp(h.y * robe.y, 0.0, 1.0), clamp(h.z * robe.z, 0.0, 1.0))), k);
	}
	if (hair_on) {
		float k = smoothstep(0.535, 0.56, h.x) * (1.0 - smoothstep(0.72, 0.75, h.x)) * smoothstep(0.12, 0.24, h.y);
		t.rgb = mix(t.rgb, clamp(hair * (0.35 + 1.5 * h.z), 0.0, 1.0), k);
	}
	COLOR = vec4(t.rgb, t.a) * vc;
}
