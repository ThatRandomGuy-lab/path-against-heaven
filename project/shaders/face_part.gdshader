shader_type canvas_item;
// One part of a face (DESIGN/33 §3, tools/portrait_parts/face_split.py), moved by the mood. All lengths are pixels of the
// 624x912 portrait. part: 0 as it is, 1 white of the eye, 2 iris, 3 lids and lashes, 4 brows, 5 closed mouth, 6 open mouth.
uniform int part = 0;
uniform vec3 col = vec3(1.0);
uniform vec4 rect;              // this part's place in the portrait
uniform vec4 lids_l[16];        // left eye: x, top, bottom, 0 in 16 columns
uniform vec4 lids_r[16];
uniform vec2 lid = vec2(0.0);   // how far the upper lid is down, left and right: 0 as painted, 1 closed, below 0 wide open
uniform vec2 low = vec2(0.0);   // how far the lower lid is up
uniform vec2 gaze = vec2(0.0);
uniform float iris_size = 1.0;
uniform vec4 brow_l = vec4(0.0);   // angle, right, down, bend
uniform vec4 brow_r = vec4(0.0);
uniform vec4 mouth = vec4(0.0);    // left corner up, right corner up, wider, down
uniform float glow = 0.0;          // eyes that burn
uniform vec3 pale = vec3(1.0);
uniform sampler2D shade_tex : filter_linear_mipmap;   // the hair in front: it throws a shadow on the skin (DESIGN/62)
uniform float shade = 0.0;
uniform float jaw = 1.0;           // an older skin that is fading in: how much of its jaw shows, so that there are never two outlines

varying vec4 vc;
void vertex() { vc = COLOR; }

vec3 eye_at(float x, bool right) {   // top, bottom, inside?
	vec4 a = right ? lids_r[0] : lids_l[0];
	vec4 b = right ? lids_r[15] : lids_l[15];
	float t = clamp((x - a.x) / max(b.x - a.x, 1.0), 0.0, 1.0) * 15.0;
	int i = int(min(floor(t), 14.0));
	vec4 p = right ? lids_r[i] : lids_l[i];
	vec4 q = right ? lids_r[i + 1] : lids_l[i + 1];
	return vec3(mix(p.yz, q.yz, t - float(i)), step(a.x - 1.0, x) * step(x, b.x + 1.0));
}

vec2 spot(vec2 p) { return (p - rect.xy) / rect.zw; }
vec4 within(vec4 t, vec2 uv) {
	return (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) ? vec4(0.0) : t;
}
// A macro, because TEXTURE as a function's argument makes headless Godot print an error for every run of the tests.
#define pick(p) within(texture(TEXTURE, spot(p)), spot(p))

void fragment() {
	vec2 p = rect.xy + UV * rect.zw;
	vec4 t = vec4(0.0);
	if (part >= 1 && part <= 3) {
		bool right = p.x > 0.5 * (lids_l[15].x + lids_r[0].x);
		vec3 e = eye_at(p.x, right);
		float h = e.y - e.x;
		float up = right ? lid.y : lid.x;
		float lo = right ? low.y : low.x;
		float bot = e.y - lo * h;
		float top = min(e.x + up * h, bot);
		if (part == 3) {
			vec4 a = pick(vec2(p.x, p.y - (top - e.x)));   // the upper lid and its lashes
			a.a *= 1.0 - smoothstep(-0.5, 0.5, p.y - (top - e.x) - 0.5 * (e.x + e.y));
			vec4 b = pick(vec2(p.x, p.y + (e.y - bot)));   // the lower lid
			b.a *= smoothstep(-0.5, 0.5, p.y + (e.y - bot) - 0.5 * (e.x + e.y));
			t = mix(b, a, a.a);
			t.a = max(a.a, b.a);
		} else {
			float open = e.z * smoothstep(-0.7, 0.7, p.y - top) * (1.0 - smoothstep(-0.7, 0.7, p.y - bot));
			if (part == 1) {
				float s = clamp((p.y - top) / max(bot - top, 1.0), 0.0, 1.0);
				t = pick(vec2(p.x, mix(e.x, e.y, up < 0.0 ? s : (p.y - e.x) / max(h, 1.0))));
				t.rgb = mix(t.rgb, vec3(0.62, 0.64, 0.74), 0.5 * (1.0 - smoothstep(0.0, 6.0, p.y - top)));   // the lid's shadow
			} else {
				vec4 m = right ? mix(lids_r[7], lids_r[8], 0.5) : mix(lids_l[7], lids_l[8], 0.5);
				vec2 c = vec2(m.x, 0.5 * (m.y + m.z));
				t = pick(c + (p - c - gaze - vec2(0.0, up < 0.0 ? up * 5.0 : 0.0)) / iris_size);
				t.rgb = mix(t.rgb * col, col * 1.6 + 0.25, glow);
			}
			t.a *= open;
		}
	} else if (part == 4) {
		float midx = rect.x + rect.z * 0.5;
		bool right = p.x > midx;
		vec4 b = right ? brow_r : brow_l;
		vec2 c = vec2(right ? rect.x + rect.z * 0.8 : rect.x + rect.z * 0.2, rect.y + rect.w * 0.55);
		vec2 d = p - c - b.yz;
		float a = right ? -b.x : b.x;   // plus: the inner end goes down (anger)
		d = vec2(cos(a) * d.x + sin(a) * d.y, -sin(a) * d.x + cos(a) * d.y);
		d.y += b.w * (1.0 - d.x * d.x / 1100.0);   // bend: the middle goes up
		vec2 q = c + d;
		t = (right == (q.x > midx)) ? pick(q) : vec4(0.0);
	} else if (part == 5 || part == 6) {
		vec2 c = rect.xy + rect.zw * vec2(0.5, 0.35);
		float u = (p.x - c.x) / (rect.z * 0.5);
		float k = u < 0.0 ? mouth.x : mouth.y;
		vec2 q = vec2(c.x + (p.x - c.x) / (1.0 + mouth.z), p.y - mouth.w);
		q.y += k * (u * u * 1.35 - 0.35) * 1.0;
		if (part == 6) {
			q.y = c.y + (p.y - c.y - mouth.w) / max(1.0 + mouth.z * 1.5, 0.2);
		}
		t = pick(q);
	} else {
		t = texture(TEXTURE, UV);
		if (shade > 0.0) {
			float s = texture(shade_tex, (p - vec2(3.0, 13.0)) / vec2(624.0, 912.0)).a;
			t.rgb *= mix(vec3(1.0), vec3(0.80, 0.70, 0.66), s * shade * 0.8);
		}
		t.a *= mix(1.0, jaw, smoothstep(425.0, 465.0, p.y));
	}
	if (part != 2) {
		t.rgb *= col;
	}
	t.rgb *= pale;
	COLOR = t * vc;
}
