shader_type canvas_item;
// Top-down ground: painted moss texture (two rotated mirrored samples hide tiling), large-scale tint
// variation, dappled light, and a painted dirt texture along a noisy path mask.
uniform sampler2D moss : filter_linear_mipmap, repeat_enable;
uniform sampler2D dirt_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_big : repeat_enable;
uniform sampler2D noise_small : repeat_enable;
uniform sampler2D path_mask : filter_linear;
uniform vec2 map_size = vec2(4200.0, 2800.0);
uniform float moss_scale = 330.0;
uniform float dirt_scale = 420.0;
uniform vec4 dirt_tint : source_color = vec4(0.85, 0.78, 0.70, 1.0);

vec2 mirror(vec2 uv) { return abs(mod(uv, 2.0) - 1.0); }
vec3 tex_m(sampler2D t, vec2 uv) { return textureGrad(t, mirror(uv), dFdx(uv), dFdy(uv)).rgb; }

void fragment() {
	vec2 wp = UV * map_size;
	mat2 r = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	float nb = texture(noise_big, wp / 2400.0).r;
	float ns = texture(noise_small, wp / 240.0).r;
	vec3 m1 = tex_m(moss, wp / moss_scale);
	vec3 m2 = tex_m(moss, (r * wp) / (moss_scale * 1.31) + vec2(0.37, 0.71));
	vec3 col = mix(m1, m2, smoothstep(0.35, 0.65, texture(noise_big, wp / 700.0).r));
	col *= mix(0.78, 1.12, smoothstep(0.25, 0.75, nb));
	float sun = smoothstep(0.62, 0.86, texture(noise_big, wp / 900.0 + vec2(0.37, 0.11)).r);
	col = mix(col, col * 1.3 + vec3(0.06, 0.06, 0.02), sun * 0.6);
	// calm the ground so fighters and bullets read first: desaturate + lower contrast
	float l = dot(col, vec3(0.3, 0.59, 0.11));
	col = mix(vec3(l) * vec3(0.92, 1.0, 0.82), col, 0.6);
	col = mix(vec3(0.17, 0.21, 0.12), col, 0.72);
	vec3 d1 = tex_m(dirt_tex, wp / dirt_scale);
	vec3 d2 = tex_m(dirt_tex, (r * wp) / (dirt_scale * 1.27) + vec2(0.5, 0.2));
	vec3 dcol = mix(d1, d2, 0.5) * dirt_tint.rgb * (0.85 + 0.3 * ns);
	float pm = texture(path_mask, UV).r;
	pm = smoothstep(0.35, 0.65, pm + (ns - 0.5) * 0.45);
	col = mix(col, dcol, pm);
	COLOR = vec4(col, 1.0);
}
