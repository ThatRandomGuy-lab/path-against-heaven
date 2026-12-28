shader_type canvas_item;
// Somebody who stands in a scene (PersonPortrait.stand, DESIGN/62): the whole portrait as one picture, the head turned a little
// to one side, lit from that side, with a soft shadow on what is behind. Lengths are pixels of the 624x912 portrait.
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 origin;            // where the portrait lies in the group, and its scale
uniform float size = 1.0;
uniform float side = 1.0;       // 1: turned to the right and lit from there, -1: to the left
uniform vec3 glow = vec3(1.0);  // colour of the light behind
const vec2 HEAD = vec2(322.0, 420.0);
const vec2 REACH = vec2(205.0, 330.0);
varying vec2 at;
void vertex() { at = VERTEX; }
void fragment() {
	vec2 p = (at - origin) / size;
	vec2 px = SCREEN_PIXEL_SIZE * size / max(vec2(abs(dFdx(at.x)), abs(dFdy(at.y))), vec2(0.0001));   // one portrait pixel on the screen
	vec2 u = clamp((p - HEAD) / REACH, -1.0, 1.0);
	float bend = (1.0 - u.x * u.x) * (1.0 - u.x * u.x) * (1.0 - u.y * u.y);
	vec2 uv = SCREEN_UV - vec2(side * 20.0 * bend, 0.0) * px;
	vec4 c = textureLod(screen_texture, uv, 0.0);
	vec3 rgb = c.a > 0.001 ? c.rgb / c.a : vec3(0.0);
	float lit = smoothstep(-210.0, 190.0, (p.x - HEAD.x) * side - (p.y - 420.0) * 0.12);
	rgb *= mix(vec3(0.70, 0.68, 0.80), vec3(1.07, 1.05, 1.02), lit);
	rgb *= 1.0 - 0.22 * smoothstep(620.0, 912.0, p.y);
	float edge = c.a - textureLod(screen_texture, uv + vec2(side * 6.0, -4.0) * px, 0.0).a;   // light along the outline
	rgb += glow * clamp(edge, 0.0, 1.0) * 0.42;
	float dark = 0.0;
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 2.399;
		dark += textureLod(screen_texture, uv + (vec2(side * 15.0, -10.0) + vec2(cos(a), sin(a)) * (4.0 + 2.0 * float(i))) * px, 0.0).a;
	}
	dark *= 0.36 / 12.0;
	float all = c.a + dark * (1.0 - c.a);
	COLOR = vec4(all > 0.001 ? rgb * c.a / all : vec3(0.0), all) * COLOR;
}
