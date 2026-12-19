shader_type canvas_item;
// Ink-wash ground: painted base texture (two rotated mirrored samples hide tiling), soft tint drift,
// paper grain, and a second painted texture along a noisy path / arena mask.
uniform sampler2D base_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D path_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_big : repeat_enable;
uniform sampler2D noise_small : repeat_enable;
uniform sampler2D path_mask : filter_linear;
uniform vec2 map_size = vec2(4200.0, 2800.0);
uniform float base_scale = 380.0;
uniform float path_scale = 520.0;
uniform float ink = 0.35;           // extra push toward the ink palette

vec2 mirror(vec2 uv) { return abs(mod(uv, 2.0) - 1.0); }
vec3 tex_m(sampler2D t, vec2 uv) { return textureGrad(t, mirror(uv), dFdx(uv), dFdy(uv)).rgb; }

void fragment() {
	vec2 wp = UV * map_size;
	mat2 r = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	float nb = texture(noise_big, wp / 2400.0).r;
	float ns = texture(noise_small, wp / 240.0).r;
	vec3 b1 = tex_m(base_tex, wp / base_scale);
	vec3 b2 = tex_m(base_tex, (r * wp) / (base_scale * 1.31) + vec2(0.37, 0.71));
	vec3 col = mix(b1, b2, smoothstep(0.35, 0.65, texture(noise_big, wp / 800.0).r));
	vec3 p1 = tex_m(path_tex, wp / path_scale);
	vec3 p2 = tex_m(path_tex, (r * wp) / (path_scale * 1.27) + vec2(0.5, 0.2));
	vec3 pcol = mix(p1, p2, 0.5);
	float pm = texture(path_mask, UV).r;
	pm = smoothstep(0.35, 0.65, pm + (ns - 0.5) * 0.45);
	col = mix(col, pcol, pm);
	// ink palette: paper white to ink grey-green, by luminance
	float l = dot(col, vec3(0.3, 0.59, 0.11));
	vec3 inkc = mix(vec3(0.20, 0.22, 0.20), vec3(0.86, 0.85, 0.79), smoothstep(0.1, 0.85, l));
	col = mix(col, inkc, ink);
	col *= mix(0.86, 1.04, smoothstep(0.2, 0.8, nb));    // soft wash variation
	col *= 0.96 + 0.06 * ns;                              // paper grain
	COLOR = vec4(col, 1.0);
}
