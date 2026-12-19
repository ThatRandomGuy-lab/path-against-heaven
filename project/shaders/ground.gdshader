shader_type canvas_item;
// Clean ink-wash battleground: pale paper base, very soft large washes (grey-green / ochre),
// a faint painted detail texture at low weight, paper grain, and a noisy path / arena mask.
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_big : repeat_enable;
uniform sampler2D noise_small : repeat_enable;
uniform sampler2D path_mask : filter_linear;
uniform vec2 map_size = vec2(4200.0, 2800.0);
uniform vec4 paper : source_color = vec4(0.86, 0.85, 0.80, 1.0);
uniform vec4 wash_green : source_color = vec4(0.74, 0.78, 0.70, 1.0);
uniform vec4 wash_dark : source_color = vec4(0.70, 0.70, 0.66, 1.0);
uniform vec4 path_col : source_color = vec4(0.76, 0.72, 0.62, 1.0);
uniform float detail = 0.14;

vec2 mirror(vec2 uv) { return abs(mod(uv, 2.0) - 1.0); }

void fragment() {
	vec2 wp = UV * map_size;
	float n1 = texture(noise_big, wp / 2600.0).r;
	float n2 = texture(noise_big, wp / 1300.0 + vec2(0.31, 0.57)).r;
	float ns = texture(noise_small, wp / 260.0).r;
	vec3 col = paper.rgb;
	col = mix(col, wash_green.rgb, smoothstep(0.45, 0.8, n1) * 0.8);
	col = mix(col, wash_dark.rgb, smoothstep(0.62, 0.9, n2) * 0.5);
	vec2 u = wp / 700.0;
	float l = dot(textureGrad(detail_tex, mirror(u), dFdx(u), dFdy(u)).rgb, vec3(0.3, 0.59, 0.11));
	col *= mix(1.0, 0.75 + 0.45 * l, detail);
	float pm = texture(path_mask, UV).r;
	pm = smoothstep(0.35, 0.65, pm + (ns - 0.5) * 0.5);
	col = mix(col, path_col.rgb * (0.94 + 0.12 * ns), pm * 0.85);
	col *= 0.97 + 0.05 * ns;
	COLOR = vec4(col, 1.0);
}
