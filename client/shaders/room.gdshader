shader_type spatial;
render_mode specular_disabled;
// Rooms: painted colours with baked shade, sun that falls in through the windows, and a soft shine on smooth things.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
// Windows in the back wall: left, right, sill, top. Unused ones are empty.
uniform vec4 window_a = vec4(0.0);
uniform vec4 window_b = vec4(0.0);
uniform float tier = 0.0;
uniform float wall = -2.2;
// How light the boards are before they are changed, so painted shade is kept.
uniform float base = 0.55;
uniform vec3 beam = vec3(-0.42, 0.62, -0.72);
uniform float sun = 0.55;
uniform float snow = 0.0;
varying vec3 spot;
varying vec3 side;
void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	side = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? mix(c * 12.92, 1.055 * pow(max(c, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, c)) : c;
}
float pane(vec2 p, vec4 w) {
	if (w.y - w.x < 0.1) return 0.0;
	vec2 u = (p - w.xz) / vec2(w.y - w.x, w.w - w.z);
	vec2 e = smoothstep(vec2(0.0), vec2(0.05), u) * smoothstep(vec2(0.0), vec2(0.05), 1.0 - u);
	float bars = smoothstep(0.012, 0.035, abs(u.x - 0.5)) * smoothstep(0.015, 0.04, abs(u.y - 0.7));
	return e.x * e.y * bars;
}
void fragment() {
	vec3 a = abs(side);
	vec2 uv = a.y > 0.6 ? spot.xz : (a.x > a.z ? spot.zy : spot.xy);
	float n = texture(brush, uv * vec2(0.5, 0.22)).r * 0.5 + texture(brush, uv * vec2(2.4, 0.6)).r * 0.5;
	vec3 c = COLOR.rgb * (0.93 + n * 0.14);
	// Finer for every stage of the building: waxed boards with a brass line, then laid tiles, then marble. Mats and rugs
	// lie a little higher and keep their colours.
	if (tier > 0.0 && side.y > 0.95 && spot.y < 0.012) {
		float shade = mix(1.0, clamp(dot(COLOR.rgb, vec3(0.3, 0.59, 0.11)) / base, 0.6, 1.15), 0.55);
		vec2 tile = spot.xz / 0.8;
		vec2 edge = abs(fract(tile) - 0.5);
		float joint = smoothstep(0.482, 0.492, max(edge.x, edge.y));
		if (tier < 2.5) {
			c = pow(c, vec3(1.12)) * vec3(1.06, 1.02, 0.96);
			float line = smoothstep(0.03, 0.022, abs(spot.z - wall - 0.62)) + (tier > 1.5 ? smoothstep(0.018, 0.012, abs(spot.z - wall - 0.72)) : 0.0);
			c = mix(c, vec3(0.90, 0.64, 0.27), clamp(line, 0.0, 1.0) * 0.85);
		} else if (tier < 4.5) {
			float odd = mod(floor(tile.x) + floor(tile.y), 2.0);
			float slat = abs(fract((odd > 0.5 ? spot.x : spot.z) * 5.0) - 0.5);
			vec3 wood = mix(vec3(0.80, 0.53, 0.32), vec3(0.90, 0.67, 0.43), odd * 0.75 + n * 0.3);
			c = wood * shade * (0.90 + n * 0.16) * (1.0 - 0.12 * smoothstep(0.44, 0.49, slat));
			c = mix(c, vec3(0.92, 0.68, 0.32), joint * (tier > 3.5 ? 0.9 : 0.35));
		} else {
			float cloud = texture(brush, spot.xz * 0.21).r;
			float vein = 1.0 - smoothstep(0.0, 0.05, abs(texture(brush, spot.xz * vec2(0.17, 0.23) + cloud * 0.35).r - 0.5));
			c = mix(vec3(0.91, 0.88, 0.83), vec3(0.82, 0.81, 0.79), cloud) * shade;
			c = mix(c, vec3(0.70, 0.71, 0.72), vein * 0.32);
			vec2 cross_ = abs(fract(tile + 0.5) - 0.5);
			float gem = 1.0 - smoothstep(0.085, 0.095, cross_.x + cross_.y);
			c = mix(c, vec3(0.90, 0.66, 0.30), joint * 0.85);
			c = mix(c, tier > 5.5 ? vec3(0.93, 0.69, 0.30) : vec3(0.24, 0.56, 0.55), gem);
		}
	}
	// The wall behind: a brass rail from the second stage, a small golden print from the fourth.
	if (tier > 1.5 && spot.z < wall + 0.14 && spot.z > wall - 0.2 && side.z > 0.7) {
		c = mix(c, vec3(0.93, 0.70, 0.33), 0.9 * (1.0 - smoothstep(0.022, 0.028, abs(spot.y - 1.10))));
		if (tier > 3.5 && spot.y > 1.2 && dot(COLOR.rgb, vec3(0.333)) > 0.62) {
			vec2 q = vec2(spot.x, spot.y) / 0.34;
			q.x += mod(floor(q.y), 2.0) * 0.5;
			vec2 h = fract(q) - 0.5;
			float paw = length(h * vec2(1.0, 1.25) + vec2(0.0, 0.05)) - 0.10;
			for (int i = 0; i < 3; i++) paw = min(paw, length(h - vec2(float(i - 1) * 0.12, 0.13 - abs(float(i - 1)) * 0.035)) - 0.045);
			c = mix(c, vec3(0.90, 0.69, 0.36), (tier > 5.5 ? 0.75 : 0.42) * (1.0 - smoothstep(0.0, 0.02, paw)));
		}
	}
	// Softer bounced light at the baseboard, with the sun picking up the grain.
	float contact = exp(-max(spot.y, 0.0) * 5.0) * exp(-abs(spot.z - wall) * 1.8);
	c *= mix(vec3(0.95, 0.95, 1.0), vec3(0.62, 0.70, 0.82), contact);
	c *= mix(vec3(0.88, 0.90, 1.05), vec3(1.07, 1.03, 0.94), side.y * 0.5 + 0.5);
	float t = (wall - spot.z) / beam.z;
	vec2 hit = (spot + beam * t).xy;
	float lit = max(pane(hit, window_a), pane(hit, window_b)) * step(0.05, t) * clamp(dot(side, normalize(beam)), 0.0, 1.0);
	c *= 1.0 + lit * vec3(1.05, 0.82, 0.48) * sun * 0.98;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	c += rim * c * 0.15;
	ALBEDO = tone(c);
	EMISSION = tone(COLOR.rgb) * step(0.93, COLOR.r) * step(0.78, COLOR.g) * step(COLOR.b, 0.82) * 0.10;
	ROUGHNESS = 0.6;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float soft = clamp((n + 0.30) / 1.30, 0.0, 1.0);
	DIFFUSE_LIGHT += soft * mix(0.42, 1.0, ATTENUATION) * LIGHT_COLOR / PI;
	float h = max(0.0, dot(NORMAL, normalize(LIGHT + VIEW)));
	SPECULAR_LIGHT += pow(h, 38.0) * 0.035 * LIGHT_COLOR * ATTENUATION;
}
