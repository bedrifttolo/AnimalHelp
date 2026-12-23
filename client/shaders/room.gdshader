shader_type spatial;
render_mode specular_disabled;
// Rooms: painted colours with baked shade, sun that falls in through the windows, and a soft shine on smooth things.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
// Windows in the back wall: left, right, sill, top. Unused ones are empty.
uniform vec4 window_a = vec4(0.0);
uniform vec4 window_b = vec4(0.0);
uniform float wall = -2.2;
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
	vec3 c = COLOR.rgb * (0.91 + n * 0.18);
	c *= mix(vec3(0.88, 0.90, 1.05), vec3(1.07, 1.03, 0.94), side.y * 0.5 + 0.5);
	float t = (wall - spot.z) / beam.z;
	vec2 hit = (spot + beam * t).xy;
	float lit = max(pane(hit, window_a), pane(hit, window_b)) * step(0.05, t) * clamp(dot(side, normalize(beam)), 0.0, 1.0);
	c *= 1.0 + lit * vec3(1.05, 0.82, 0.48) * sun * 1.6;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	c += rim * c * 0.35;
	ALBEDO = tone(c);
	EMISSION = tone(COLOR.rgb) * step(0.93, COLOR.r) * step(0.78, COLOR.g) * step(COLOR.b, 0.82) * 0.10;
	ROUGHNESS = 0.6;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float soft = clamp((n + 0.30) / 1.30, 0.0, 1.0);
	DIFFUSE_LIGHT += soft * mix(0.42, 1.0, ATTENUATION) * LIGHT_COLOR / PI;
	float h = max(0.0, dot(NORMAL, normalize(LIGHT + VIEW)));
	SPECULAR_LIGHT += pow(h, 60.0) * 0.16 * LIGHT_COLOR * ATTENUATION;
}
