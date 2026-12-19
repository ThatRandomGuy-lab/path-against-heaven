shader_type canvas_item;
// Top-down forest ground: palette colour from large noise, fine shading from the painted detail's
// luminance (two rotated samples hide mirroring), dappled light patches, noisy dirt-path mask.
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_big : repeat_enable;
uniform sampler2D noise_small : repeat_enable;
uniform sampler2D path_mask : filter_linear;
uniform vec2 map_size = vec2(4200.0, 2800.0);
uniform float detail_scale = 190.0;
uniform vec4 c_deep : source_color = vec4(0.10, 0.17, 0.09, 1.0);
uniform vec4 c_moss : source_color = vec4(0.22, 0.33, 0.14, 1.0);
uniform vec4 c_light : source_color = vec4(0.55, 0.58, 0.28, 1.0);
uniform vec4 dirt : source_color = vec4(0.40, 0.31, 0.20, 1.0);

vec2 mirror(vec2 uv) { return abs(mod(uv, 2.0) - 1.0); }
float lum(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }
float sample_l(vec2 uv) { return lum(textureGrad(detail, mirror(uv), dFdx(uv), dFdy(uv)).rgb); }

void fragment() {
	vec2 wp = UV * map_size;
	vec2 u1 = wp / detail_scale;
	mat2 r = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	vec2 u2 = (r * wp) / (detail_scale * 1.37) + vec2(0.31, 0.77);
	float nb = texture(noise_big, wp / 2400.0).r;
	float ns = texture(noise_small, wp / 240.0).r;
	float l = mix(sample_l(u1), sample_l(u2), 0.5);
	vec3 col = mix(c_deep.rgb, c_moss.rgb, smoothstep(0.25, 0.75, nb));
	col *= 0.55 + 1.1 * l;
	float sun = smoothstep(0.6, 0.85, texture(noise_big, wp / 900.0 + vec2(0.37, 0.11)).r);
	col = mix(col, col * 1.35 + c_light.rgb * 0.18, sun * 0.7);
	float pm = texture(path_mask, UV).r;
	pm = smoothstep(0.35, 0.65, pm + (ns - 0.5) * 0.45);
	vec3 dirt_col = dirt.rgb * (0.7 + 0.5 * ns) * (0.8 + 0.5 * l);
	col = mix(col, dirt_col, pm);
	COLOR = vec4(col, 1.0);
}
