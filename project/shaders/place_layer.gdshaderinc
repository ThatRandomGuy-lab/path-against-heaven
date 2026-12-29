// One part of a scene (DESIGN/33): its colours (as in place.gdshader) and its small movement.
uniform float turn = 0.0;            // how far every hue moves (0..1 = once round)
uniform float sat = 1.0;             // 0 = grey, 1 = as painted
uniform vec3 tint = vec3(1.0);
uniform float light = 1.0;
uniform float alpha = 1.0;
uniform int move = 0;                // 0 still, 1 drift, 2 flicker, 3 sway, 4 pulse, 5 rise, 6 fall, 7 twinkle
uniform float speed = 1.0;
uniform float amount = 1.0;
uniform float phase = 0.0;           // so that two lanterns do not swing together
uniform vec2 area = vec2(100.0);     // of the part on the screen, in its own pixels
uniform bool hangs = false;          // sways below its upper edge instead of above its foot

vec3 turned(vec3 c, float a) {
	const vec3 k = vec3(0.57735);
	float t = a * 6.2831853;
	return c * cos(t) + cross(k, c) * sin(t) + k * dot(k, c) * (1.0 - cos(t));
}

float beat(float t) {                // restless, between 0 and 1
	return 0.5 + 0.25 * sin(t * 7.1) + 0.15 * sin(t * 12.7 + 1.3) + 0.1 * sin(t * 23.9 + 4.0);
}

void vertex() {
	float t = TIME * speed + phase;
	if (move == 1) {
		VERTEX.x += sin(t * 0.11) * 0.03 * area.x * amount;
	} else if (move == 2) {
		float b = beat(t) - 0.5;
		float up = 1.0 - UV.y;
		VERTEX.y -= up * area.y * 0.05 * b * amount;
		VERTEX.x += up * area.x * 0.025 * sin(t * 5.3) * amount;
	} else if (move == 3) {
		float far = hangs ? UV.y : 1.0 - UV.y;
		VERTEX.x += far * far * (sin(t * 0.9) + 0.4 * sin(t * 2.3)) * 0.018 * area.y * amount;
	} else if (move == 4) {
		VERTEX += (UV - 0.5) * area * 0.03 * sin(t * 1.6) * amount;
	}
}

vec2 moved(vec2 uv) {                // where the part is read. The shader reads it itself: TEXTURE as an argument is an error headless
	float t = TIME * speed + phase;
	if (move == 5) {
		uv += vec2(sin(t * 0.5 + uv.y * 6.0) * 0.01, t * 0.045);   // the picture repeats (PlaceView)
	} else if (move == 6) {
		uv += vec2(sin(t * 0.4 + uv.y * 5.0) * 0.012 - t * 0.008, -t * 0.03);
	}
	return uv;
}

vec4 layer(vec4 c4, vec2 uv) {
	float t = TIME * speed + phase;
	float glow = 1.0;
	if (move == 2) {
		glow = 0.86 + 0.24 * beat(t) * amount;
	} else if (move == 4) {
		glow = 1.0 + 0.16 * sin(t * 1.6) * amount;
	} else if (move == 7) {
		vec2 cell = floor(uv * vec2(46.0, 34.0));
		float h = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
		glow = 0.72 + 0.4 * sin(t * (0.6 + h * 1.6) + h * 40.0) * amount;
	}
	vec3 c = clamp(turn == 0.0 ? c4.rgb : turned(c4.rgb, turn), 0.0, 1.0);
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, sat);
	bool air = move == 2 || move == 4 || move == 7;
	return vec4(clamp(c * tint * light * (air ? max(glow, 0.0) : 1.0), 0.0, 1.0), c4.a * alpha);
}
