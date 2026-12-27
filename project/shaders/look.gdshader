shader_type canvas_item;
// The key-coloured art (DESIGN/18): robes are painted teal and hair solid blue, so both take any colour in code.
// Looks.recolour() in scripts/core/looks.gd is the same rule for baked images: change both together.
uniform vec3 robe = vec3(0.0, 1.0, 1.0);   // target hue 0..1, saturation factor, value factor
uniform bool robe_on = false;
uniform vec3 hair = vec3(0.16, 0.15, 0.19);
uniform bool hair_on = false;
uniform bool soften_minification = false;           // cutout pieces are painted much larger than their combat sprites
varying vec4 vc;
// body shapes (BodyShape): every row of the painting is stretched around an axis; same rule as BodyShape.at()
uniform bool shape_on = false;
uniform float k_row[7];
uniform float k_width[7];
uniform float k_axis[7];
uniform vec4 src_rect = vec4(0.0, 0.0, 1.0, 1.0);   // the part's place in the painting: x, y, width, height
uniform float pad = 0.0;                            // extra room left and right, in painting px
varying vec2 src;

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

void vertex() {
	vc = COLOR;
	src = src_rect.xy + UV * src_rect.zw;
	if (shape_on) {
		float d = UV.x < 0.5 ? -pad : pad;
		VERTEX.x += d;
		src.x += d;
	}
}

void fragment() {
	vec2 uv = UV;
	float inside = 1.0;
	if (shape_on) {
		float w = k_width[0];
		float a = k_axis[0];
		for (int i = 1; i < 7; i++) {
			if (src.y > k_row[i - 1]) {
				float k = smoothstep(k_row[i - 1], k_row[i], src.y);
				w = mix(k_width[i - 1], k_width[i], k);
				a = mix(k_axis[i - 1], k_axis[i], k);
			}
		}
		uv.x = (a + (src.x - a) / w - src_rect.x) / src_rect.z;
		inside = step(0.0, uv.x) * step(uv.x, 1.0);
	}
	vec4 t = texture(TEXTURE, uv);
	if (soften_minification) {
		vec2 dx = dFdx(uv);
		vec2 dy = dFdy(uv);
		if (max(length(dx / TEXTURE_PIXEL_SIZE), length(dy / TEXTURE_PIXEL_SIZE)) > 1.6) {
			vec4 a = texture(TEXTURE, uv - dx * 0.28 - dy * 0.28);
			vec4 b = texture(TEXTURE, uv + dx * 0.28 - dy * 0.28);
			vec4 c = texture(TEXTURE, uv - dx * 0.28 + dy * 0.28);
			vec4 d = texture(TEXTURE, uv + dx * 0.28 + dy * 0.28);
			float alpha = a.a + b.a + c.a + d.a;
			vec3 rgb = a.rgb * a.a + b.rgb * b.a + c.rgb * c.a + d.rgb * d.a;
			t = vec4(rgb / max(alpha, 0.0001), alpha * 0.25);
		}
	}
	t.a *= inside;
	vec3 h = rgb2hsv(t.rgb);
	if (robe_on) {
		float k = smoothstep(0.385, 0.415, h.x) * (1.0 - smoothstep(0.535, 0.555, h.x)) * smoothstep(0.12, 0.24, h.y);
		t.rgb = mix(t.rgb, hsv2rgb(vec3(robe.x, clamp(h.y * robe.y, 0.0, 1.0), clamp(h.z * robe.z, 0.0, 1.0))), k);
	}
	if (hair_on) {
		float k = smoothstep(0.535, 0.56, h.x) * (1.0 - smoothstep(0.72, 0.75, h.x)) * smoothstep(0.12, 0.24, h.y);
		float light = smoothstep(0.4, 0.75, max(hair.r, max(hair.g, hair.b)));   // light hair keeps its strands, as in the portraits
		t.rgb = mix(t.rgb, clamp(hair * mix(0.35 + 1.5 * h.z, 0.3 + 0.95 * h.z, light), 0.0, 1.0), k);
	}
	COLOR = vec4(t.rgb, t.a) * vc;
}
