shader_type canvas_item;
// V3 (DESIGN/43): the painted ground of an arena in the look of the story scenes. `tone` and `base` make a forest, a hill, a marsh of it.
uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D track_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_big : repeat_enable;
uniform sampler2D noise_small : repeat_enable;
uniform sampler2D path_mask : filter_linear;
uniform vec3 tone = vec3(1.0);
uniform vec3 base = vec3(0.30, 0.50, 0.25);
uniform float base_k = 0.28;
uniform vec2 tile = vec2(760.0, 620.0);   // world size of one painted floor
uniform float flat_k = 0.18;
uniform float patch_k = 1.0;   // how strong light and shadow lie on the ground
uniform vec3 dirt_a = vec3(0.47, 0.35, 0.24);
uniform vec3 dirt_b = vec3(0.56, 0.42, 0.29);
uniform vec2 map_size = vec2(4200.0, 2800.0);
void fragment() {
	vec2 wp = UV * map_size;
	float n1 = texture(noise_big, wp / 2100.0).r;
	float n2 = texture(noise_big, wp / 900.0 + vec2(0.31, 0.57)).r;
	float ns = texture(noise_small, wp / 260.0).r;
	vec3 g = texture(grass_tex, wp / tile).rgb;
	float lum = dot(g, vec3(0.3, 0.59, 0.11));
	g = mix(mix(g, vec3(lum) * base * 2.6, base_k), base, flat_k) * tone;
	// big painted patches: cool shadow and warm light
	g = mix(g, g * vec3(0.50, 0.68, 0.80), smoothstep(0.52, 0.60, n1 + (ns - 0.5) * 0.12) * 0.75 * patch_k);
	g = mix(g, g * vec3(1.28, 1.20, 0.82), smoothstep(0.55, 0.62, n2 + (ns - 0.5) * 0.12) * 0.7 * patch_k);
	float pm = texture(path_mask, UV).r + (texture(noise_small, wp / 900.0).r - 0.5) * 0.46 + (ns - 0.5) * 0.06;
	float p = smoothstep(0.34, 0.61, pm);
	float lip = smoothstep(0.19, 0.43, pm) * (1.0 - p);
	vec3 dirt = mix(dirt_a, dirt_b, smoothstep(0.44, 0.56, texture(noise_small, wp / vec2(1500.0, 700.0)).r));
	dirt = mix(dirt, dirt_a * 0.74, smoothstep(0.66, 0.69, texture(noise_small, wp / 480.0).r) * 0.14);
	dirt = mix(dirt, dirt * vec3(0.62, 0.66, 0.85), smoothstep(0.52, 0.60, n1) * 0.7);
	// Blend the painted gravel into the trail while retaining each arena's own earth colour.
	float stone = dot(texture(track_tex, wp / vec2(680.0, 540.0)).rgb, vec3(0.3, 0.59, 0.11));
	dirt *= mix(0.74, 1.18, stone);
	g = mix(g, g * vec3(0.77, 0.81, 0.73), lip);
	COLOR = vec4(mix(g, dirt, p), 1.0);
}
