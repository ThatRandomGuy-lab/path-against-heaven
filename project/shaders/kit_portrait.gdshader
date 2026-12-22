shader_type canvas_item;
// One layer of a kit portrait (PersonLook.portrait). mode 0: multiply by col, 1: hair (painted blue), 2: robe (painted teal).
uniform int mode = 0;
uniform vec3 col = vec3(1.0);   // colour, or for mode 2: hue, saturation factor, value factor
uniform float side = 0.0;   // -1 or 1: the strip beside the frame where the shoulder runs on (PersonPortrait.widen)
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
	vec2 uv = UV;
	if (side != 0.0) {
		float d = side < 0.0 ? 1.0 - UV.x : UV.x;   // 0 at the frame, 1 at the end of the shoulder
		uv = vec2(side < 0.0 ? 0.003 : 0.997, UV.y - 0.045 * d - 0.6 * (1.0 - sqrt(max(1.0 - 0.85 * d * d, 0.0))));
	}
	vec4 t = texture(TEXTURE, uv);
	if (uv.y < 0.0) {
		t.a = 0.0;
	}
	vec3 h = rgb2hsv(t.rgb);
	if (mode == 0) {
		t.rgb *= col;
	} else if (mode == 1) {
		float k = smoothstep(0.5, 0.53, h.x) * (1.0 - smoothstep(0.74, 0.77, h.x)) * smoothstep(0.06, 0.14, h.y);
		t.rgb = mix(t.rgb, clamp(col * (0.25 + 1.15 * h.z), 0.0, 1.0), k);
	} else {
		float k = smoothstep(0.385, 0.415, h.x) * (1.0 - smoothstep(0.535, 0.555, h.x)) * smoothstep(0.12, 0.24, h.y);
		t.rgb = mix(t.rgb, hsv2rgb(vec3(col.x, clamp(h.y * col.y, 0.0, 1.0), clamp(h.z * col.z, 0.0, 1.0))), k);
	}
	COLOR = t * vc;
}
