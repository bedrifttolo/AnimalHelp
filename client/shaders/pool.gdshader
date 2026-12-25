shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, shadows_disabled, specular_schlick_ggx;
// The water in the splash pool: clear, with small waves and rings that run out from whoever is playing in it.
uniform vec2 where = vec2(0.0);
uniform float power = 0.0;
uniform float pulse = 0.0;
varying vec2 spot;
float height(vec2 p) {
	float d = distance(p, where);
	float ring = sin(d * 24.0 - pulse * 9.0) * exp(-d * 1.7) * power;
	return ring * 0.5 + 0.16 * sin(p.x * 7.0 + TIME * 1.3) * sin(p.y * 6.0 - TIME * 1.1);
}
vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
}
void vertex() {
	spot = VERTEX.xz;
	VERTEX.y += height(spot) * 0.022;
}
void fragment() {
	float e = 0.02;
	float h = height(spot);
	vec2 slope = vec2(height(spot + vec2(e, 0.0)) - h, height(spot + vec2(0.0, e)) - h) / e;
	vec3 n = normalize(vec3(-slope.x * 0.05, 1.0, -slope.y * 0.05));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float crest = smoothstep(0.10, 0.34, h);
	float edge = smoothstep(0.80, 0.92, length(spot));
	vec3 c = mix(vec3(0.42, 0.80, 0.90), vec3(0.70, 0.93, 0.97), 0.5 + 0.5 * h);
	c = mix(c, vec3(1.0), max(crest * 0.55, edge * 0.45));
	ALBEDO = tone(c);
	ALPHA = clamp(0.52 + crest * 0.3 + edge * 0.25, 0.0, 0.92);
	ROUGHNESS = 0.08;
	SPECULAR = 0.6;
}
