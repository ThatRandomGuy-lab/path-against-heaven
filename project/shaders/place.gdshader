shader_type canvas_item;
// The light of an event place or one of its pieces (DESIGN/27): turn the colours, take some out, multiply.
uniform float turn = 0.0;            // how far every hue moves (0..1 = once round)
uniform float sat = 1.0;             // 0 = grey, 1 = as painted
uniform vec3 tint = vec3(1.0);
uniform float light = 1.0;

vec3 turned(vec3 c, float a) {
	const vec3 k = vec3(0.57735);
	float t = a * 6.2831853;
	return c * cos(t) + cross(k, c) * sin(t) + k * dot(k, c) * (1.0 - cos(t));
}
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec3 c = clamp(turn == 0.0 ? t.rgb : turned(t.rgb, turn), 0.0, 1.0);
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, sat);
	COLOR = vec4(clamp(c * tint * light, 0.0, 1.0), t.a);
}
