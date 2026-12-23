shader_type spatial;
render_mode specular_disabled;
// r road, g trodden earth, b deep forest, a shore sand
uniform sampler2D mask : filter_linear, repeat_disable, hint_default_transparent;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D coast : filter_linear, repeat_disable, hint_default_white;
uniform sampler2D shade : filter_linear, repeat_disable, hint_default_transparent;
uniform vec4 area = vec4(-60.0, -66.0, 100.0, 100.0);
uniform vec3 grass_a : source_color = vec3(0.51, 0.68, 0.26);
uniform vec3 grass_b : source_color = vec3(0.66, 0.77, 0.33);
uniform vec3 grass_c : source_color = vec3(0.74, 0.80, 0.38);
uniform vec3 wood : source_color = vec3(0.38, 0.53, 0.26);
uniform vec3 soil_a : source_color = vec3(0.69, 0.50, 0.32);
uniform vec3 soil_b : source_color = vec3(0.80, 0.61, 0.42);
// The paths follow the main house: 0 trodden earth, 1 warm cobbles, 2 pale polished slabs.
uniform float paving = 0.0;
uniform vec3 beach : source_color = vec3(0.89, 0.80, 0.63);
varying vec3 spot;
void vertex() { spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
// The simple renderer wants display colours here; the other two want linear ones.
vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? mix(c * 12.92, 1.055 * pow(max(c, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, c)) : c;
}
// Colours set from the game arrive in display values there, so they are brought back first.
vec3 paint(vec3 c) {
	return OUTPUT_IS_SRGB ? pow((c + 0.055) / 1.055, vec3(2.4)) : c;
}
void fragment() {
	vec2 p = spot.xz;
	float big = texture(brush, p * 0.031).r;
	float mid = texture(brush, p * 0.13 + 0.3).r;
	float fine = texture(brush, p * 0.62).r;
	float blade = texture(brush, p * vec2(3.1, 1.15)).r;
	vec2 wobble = vec2(texture(brush, p * 0.21).r, texture(brush, p * 0.21 + 0.5).r) - 0.5;
	vec4 m = texture(mask, (p - area.xy + wobble * 0.9) / area.zw);
	// Laid stone has a straight edge; only trodden earth frays out into the grass.
	float laid = texture(mask, (p - area.xy + wobble * 0.12) / area.zw).r;
	vec3 grass = mix(paint(grass_a), paint(grass_b), smoothstep(0.32, 0.68, big));
	grass = mix(grass, paint(grass_c), smoothstep(0.52, 0.78, mid) * 0.55);
	grass *= 0.80 + 0.22 * fine + 0.24 * smoothstep(0.35, 0.75, blade);
	grass = mix(grass, paint(wood) * (0.75 + fine * 0.5), m.b * 0.75);
	vec3 soil = mix(paint(soil_a), paint(soil_b), smoothstep(0.3, 0.7, mid));
	soil *= 0.86 + 0.3 * fine;
	soil = mix(soil, paint(soil_b) * 1.25, smoothstep(0.68, 0.76, texture(brush, p * 1.1).r) * 0.5);
	vec3 floor_ = soil;
	if (paving > 0.5) {
		bool grand = paving > 1.5;
		// Stones in rows, every other row moved half a stone.
		vec2 size = grand ? vec2(0.62, 0.62) : vec2(0.46, 0.30);
		vec2 q = (p + (grand ? vec2(0.0) : (wobble * 0.10))) / size;
		float row = floor(q.y);
		if (!grand) q.x += mod(row, 2.0) * 0.5;
		vec2 id = floor(q);
		vec2 f = abs(fract(q) - 0.5);
		float own = fract(sin(dot(id, vec2(12.99, 78.23))) * 43758.5);
		float gap = smoothstep(grand ? 0.475 : 0.40, grand ? 0.50 : 0.49, max(f.x, f.y));
		vec3 stone = grand ? (mod(id.x + id.y, 2.0) < 0.5 ? vec3(0.87, 0.81, 0.70) : vec3(0.74, 0.64, 0.50)) : mix(vec3(0.44, 0.37, 0.30), vec3(0.62, 0.52, 0.41), own);
		stone = mix(stone, paint(soil_b), grand ? 0.12 : 0.30) * (0.90 + 0.14 * fine + 0.08 * own);
		floor_ = mix(stone, stone * (grand ? 0.72 : 0.55), gap);
	}
	vec3 worn = mix(grass, paint(soil_b) * vec3(0.90, 1.31, 1.17), 0.55 + 0.3 * mid);
	float near = texture(coast, (p - vec2(-60.0, -88.0)) / 120.0).r;
	float sand = 1.0 - smoothstep(0.52, 0.78, near + (mid - 0.5) * 0.35);
	vec3 c = mix(grass, worn, smoothstep(0.25, 0.7, m.g + (fine - 0.5) * 0.4));
	float road = smoothstep(0.40, 0.52, m.r + (fine - 0.5) * 0.22);
	float edge = smoothstep(0.24, 0.42, m.r + (fine - 0.5) * 0.3) - road;
	if (paving > 0.5) {
		road = smoothstep(0.415, 0.435, laid);
		edge = smoothstep(0.30, 0.41, laid) - road;
	}
	c = mix(c, c * vec3(0.66, 0.70, 0.55), clamp(edge, 0.0, 1.0) * 0.75);
	c = mix(c, floor_, road);
	if (paving > 0.5) {
		// A kerb all the way round: warm stone, and later pale stone with a thin brass line.
		bool grand = paving > 1.5;
		float kerb = road * (1.0 - smoothstep(0.545, 0.56, laid));
		vec3 rim = (grand ? vec3(0.86, 0.80, 0.68) : vec3(0.50, 0.42, 0.33)) * (0.92 + 0.14 * fine);
		c = mix(c, rim, kerb);
		c *= 1.0 - 0.32 * smoothstep(0.54, 0.56, laid) * (1.0 - smoothstep(0.57, 0.62, laid));
		if (grand) c = mix(c, vec3(0.72, 0.47, 0.12), smoothstep(0.58, 0.59, laid) * (1.0 - smoothstep(0.615, 0.625, laid)));
	}
	c = mix(c, paint(beach) * (0.86 + 0.25 * fine), smoothstep(0.42, 0.62, max(m.a, sand) + (fine - 0.5) * 0.3));
	// Soft shadows that were painted in advance: cool and never black.
	vec2 q = (p - area.xy) / area.zw;
	float dark = texture(shade, q).a * 0.28;
	for (int i = 0; i < 4; i++) {
		float a = float(i) * 1.571 + 0.6;
		dark += texture(shade, q + vec2(cos(a), sin(a)) * 0.0011).a * 0.18;
	}
	c *= mix(vec3(1.0), vec3(0.50, 0.60, 0.74), dark);
	ALBEDO = tone(c);
	ROUGHNESS = 1.0;
}
