shader_type spatial;
render_mode specular_disabled, cull_disabled;
// Hair: UV runs across and along each lock. Fine strands, darker at the root and between the locks, a soft band of
// light over the crown, and dye that follows the lock.
#include "res://shaders/soft.gdshaderinc"
uniform vec3 tone = vec3(0.35, 0.2, 0.12);
uniform vec3 dye = vec3(0.9, 0.4, 0.6);
uniform vec3 band = vec3(0.9, 0.35, 0.4);
// 0 none, 1 dipped ends, 2 dark roots, 3 highlights, 4 one half each, 5 the front, 6 underneath, 7 rainbow, 8 stripes, 9 crown
uniform int way = 0;
uniform vec3 skin = vec3(0.95, 0.78, 0.63);
varying flat float kind_;
varying vec3 at;
uniform vec3 sway = vec3(0.0); // long hair trails behind
// How much broader the cheeks are than on the face the hair was cut for. The locks beside them move out as much.
uniform float broad = 0.0;
void vertex() {
	at = VERTEX;
	if (broad > 0.0) {
		vec3 q = VERTEX - vec3(0.0, 1.3568, 0.008);
		float beside = smoothstep(0.075, -0.015, q.y) * smoothstep(-0.42, -0.22, q.y) * smoothstep(-0.10, 0.02, q.z) * smoothstep(0.04, 0.12, abs(q.x));
		VERTEX.x += sign(q.x) * broad * beside;
		VERTEX.z += broad * 0.45 * beside;
	}
	float low = smoothstep(0.32, 1.0, UV2.y);
	VERTEX += sway * low * low;
	kind_ = floor(COLOR.r * 8.0 + 0.3);
}
vec3 hue(float h) {
	return clamp(abs(fract(h + vec3(0.0, 0.6667, 0.3333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}
void fragment() {
	int kind = int(kind_ + 0.5);
	float across = UV.x;
	float along = clamp(UV.y, 0.0, 1.0);
	float seed = COLOR.b;
	float down = UV2.y;
	vec3 root = linear(tone);
	vec3 second = linear(dye);
	vec3 c = root;
	if (way == 1) c = mix(root, second, smoothstep(0.30, 0.78, down * 1.15 + 0.12 * (seed - 0.5)));
	else if (way == 2) c = mix(root, second, smoothstep(0.02, 0.24, down + 0.05 * (seed - 0.5)));
	else if (way == 3) c = mix(root, second, step(0.62, seed) * smoothstep(0.05, 0.35, along) * 0.9);
	else if (way == 4) c = mix(root, second, smoothstep(0.49, 0.51, UV2.x));
	else if (way == 5) c = mix(root, second, smoothstep(0.02, 0.06, at.z) * smoothstep(0.085, 0.11, abs(at.x)) * smoothstep(1.49, 1.42, at.y));
	else if (way == 6) c = mix(root, second, smoothstep(0.24, 0.30, down) * smoothstep(0.75, 0.25, COLOR.g));
	else if (way == 7) c = mix(root, hue(down * 1.1 + 0.02) * 0.72 + 0.10, smoothstep(0.02, 0.14, down));
	else if (way == 8) c = mix(root, second, smoothstep(0.45, 0.55, sin(down * 48.0) * 0.5 + 0.5));
	else if (way == 9) c = mix(root, second, smoothstep(1.50, 1.56, at.y + 0.02 * (seed - 0.5)));
	float light_ = dot(c, vec3(0.3, 0.59, 0.11));
	vec2 far = fwidth(UV);
	float fine = 1.0 - smoothstep(0.05, 0.35, far.x);
	float bump = 0.0;
	float glance = 1.0;
	if (kind == 3) {
		c = linear(band) * (0.92 + 0.08 * sin(UV.y * 260.0));
		glance = 0.4;
	} else if (kind == 4) {
		// Cut close: skin shows a little between the hairs.
		float g = grain(at.xz * 900.0 + at.y * 700.0);
		c *= 0.80 + 0.40 * mix(0.5, g, 1.0 - smoothstep(0.0006, 0.003, length(fwidth(at))));
		c = mix(c, linear(skin) * mix(vec3(0.72, 0.62, 0.58), c * 1.4 + 0.45, 0.5), COLOR.a * 0.80);
		glance = 0.25;
	} else if (kind == 1) {
		// Tight curls: small rings of light and shade.
		float s = sin(across * 9.0 + seed * 40.0) * 0.5 + 0.5;
		float g = grain(at.xy * 230.0 + at.z * 190.0);
		c *= mix(1.0, 0.80 + 0.20 * s + 0.24 * (g - 0.35), 1.0 - smoothstep(0.0012, 0.006, length(fwidth(at))));
		bump = (s - 0.5) * 0.4;
		glance = 0.55;
	} else if (kind == 2) {
		float s = sin(UV.y * 250.0 + across * 3.125) * 0.5 + 0.5;
		c *= 0.76 + 0.30 * smoothstep(0.05, 0.6, s);
		bump = (s - 0.5) * 0.5;
		glance = 0.7;
	} else {
		// Long fine strands. They are quiet: the shape of the lock says more than the lines do.
		float a = grain(vec2(across * 5.0 + seed * 91.0, along * 1.1 + seed * 13.0));
		float b = grain(vec2(across * 11.0 + seed * 37.0, along * 1.2));
		float s = a * 0.70 + b * 0.30;
		c *= mix(1.0, 0.94 + 0.12 * s, fine);
		bump = (s - 0.5) * fine * 0.30;
		// Long pointed strokes, lighter and darker, as if painted with a broad brush along the lock.
		float wide = 1.0 - smoothstep(0.35, 1.4, far.x);
		float n = grain(vec2(across * 0.80 + at.x * 9.0, along * 1.7 + at.y * 5.0)) * 0.72 + grain(vec2(across * 1.7 + 20.0, along * 2.2 + at.y * 6.0)) * 0.28;
		c = mix(c, c * vec3(1.62, 1.52, 1.36) + vec3(0.030, 0.024, 0.018), smoothstep(0.56, 0.72, n) * 0.50 * wide * mix(1.0, 0.18, smoothstep(0.35, 0.75, light_)));
		c = mix(c, c * vec3(0.58, 0.50, 0.50), smoothstep(0.42, 0.26, n) * 0.62 * wide);
	}
	// Darkest at the parting, fullest in the middle, and a little warmer and deeper again towards the ends.
	if (kind != 3 && kind != 4) c = mix(c * vec3(0.60, 0.55, 0.55), c, smoothstep(-0.02, 0.20, down + 0.04 * (seed - 0.5))) * mix(vec3(1.0), vec3(0.86, 0.74, 0.76), smoothstep(0.55, 1.0, down));
	if (kind != 4) c *= 0.95 + 0.10 * seed;
	// Between the locks it is deep and warm.
	float open = smoothstep(0.05, 0.85, COLOR.g);
	c = mix(c * c * 0.5 + c * vec3(0.22, 0.17, 0.17), c, open);
	NORMAL = normalize(NORMAL + vec3(bump * 0.10, bump * 0.03, 0.0));
	vec3 r = combed(c, NORMAL, VIEW, INV_VIEW_MATRIX);
	// The band of light lies across the locks, where the crown turns.
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float halo = exp(-pow((n.y - 0.50 - 0.10 * bump) / 0.20, 2.0)) * (0.75 + 0.7 * (bump + 0.3));
	r += (calm(c) * 0.42 + vec3(0.012)) * halo * glance * open * mix(0.75, 1.0, 1.0 - light_);
	// Fair hair keeps its drawing in full sun.
	ALBEDO = r / (1.0 + max(0.0, dot(r, vec3(0.3, 0.59, 0.11)) - 0.72) * 0.55);
	ROUGHNESS = 1.0;
	gloss = vec3(0.020 * glance * open, 16.0, kind == 3 ? 0.0 : 0.5);
}
